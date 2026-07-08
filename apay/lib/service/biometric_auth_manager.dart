import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'biometric_service.dart';

class BiometricAuthManager {
  static final BiometricAuthManager _instance = BiometricAuthManager._internal();
  factory BiometricAuthManager() => _instance;
  BiometricAuthManager._internal();

  final BiometricService _biometricService = BiometricService();
  static const String baseUrl = 'https://api.amejpays.com/v1';
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';

  Dio? _dio;

  Dio get dio {
    _dio ??= Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));
    return _dio!;
  }

  Future<bool> tryBiometricLogin() async {
    try {
      final isEnabled = await _biometricService.isBiometricEnabled();
      final isSetup = await _biometricService.isBiometricSetupComplete();

      if (!isEnabled || !isSetup) {
        debugPrint('Biometric login not enabled or not setup');
        return false;
      }

      final authenticated = await _biometricService.authenticateForLogin();
      return authenticated;
    } catch (e) {
      debugPrint('Error during biometric login: $e');
      return false;
    }
  }

  Future<bool> verifyMpinForBiometric(String mpin) async {
    try {
      final storedHash = await _biometricService.getMpinHash();
      if (storedHash == null) {
        debugPrint('No MPIN hash found');
        return false;
      }

      final inputHash = _biometricService.hashMpin(mpin);
      return inputHash == storedHash;
    } catch (e) {
      debugPrint('Error verifying MPIN: $e');
      return false;
    }
  }

  Future<bool> setupBiometric({
    required String password,
    String? mpin,
  }) async {
    try {
      final apiResponse = await _verifyWithServer(mpin: password);

      if (!apiResponse['success']) {
        return false;
      }

      if (mpin != null && mpin.isNotEmpty) {
        final mpinHash = _biometricService.hashMpin(mpin);
        await _biometricService.saveMpinHash(mpinHash);
      }
      await _biometricService.setBiometricSetupComplete(true);
      await _biometricService.setBiometricEnabled(true);

      return true;
    } catch (e) {
      debugPrint('Error setting up biometric: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> _verifyWithServer({
    required String mpin,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString(accessTokenKey);

      if (accessToken == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('$baseUrl/mpin/verify'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: json.encode({
          'mpin': mpin,
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final data = json.decode(response.body);
        return {'success': false, 'message': data['message'] ?? 'Verification failed'};
      }
    } catch (e) {
      debugPrint('Error verifying MPIN with server: $e');
      return {'success': false, 'message': 'Network error'};
    }
  }

  Future<bool> authenticateForPayment(String amount) async {
    try {
      final authenticated = await _biometricService.authenticateForPayment(amount);
      return authenticated;
    } catch (e) {
      debugPrint('Error during payment authentication: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> refreshTokenIfNeeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString(refreshTokenKey);

      if (refreshToken == null) {
        return {'success': false, 'message': 'No refresh token available'};
      }

      final response = await dio.post(
        '/auth/token/refresh',
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200 && response.data['tokens'] != null) {
        final newAccessToken = response.data['tokens']['access'];
        final newRefreshToken = response.data['tokens']['refresh'];

        await prefs.setString(accessTokenKey, newAccessToken);
        await prefs.setString(refreshTokenKey, newRefreshToken);

        return {
          'success': true,
          'accessToken': newAccessToken,
          'refreshToken': newRefreshToken,
        };
      }

      return {'success': false, 'message': 'Token refresh failed'};
    } on DioException catch (e) {
      debugPrint('Token refresh error: $e');
      if (e.response?.statusCode == 401) {
        return {'success': false, 'message': 'Session expired', 'shouldLogout': true};
      }
      return {'success': false, 'message': 'Network error'};
    } catch (e) {
      debugPrint('Token refresh error: $e');
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  Future<void> disableBiometric() async {
    await _biometricService.setBiometricEnabled(false);
    await _biometricService.setBiometricSetupComplete(false);
    await _biometricService.clearAllBiometricData();
  }

  Future<bool> changeMpin({
    required String oldMpin,
    required String newMpin,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString(accessTokenKey);

      if (accessToken == null) {
        return false;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/mpin/change'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: json.encode({
          'old_mpin': oldMpin,
          'mpin': newMpin,
          'confirm_mpin': newMpin,
        }),
      );

      if (response.statusCode == 200) {
        final mpinHash = _biometricService.hashMpin(newMpin);
        await _biometricService.saveMpinHash(mpinHash);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error changing MPIN: $e');
      return false;
    }
  }
}