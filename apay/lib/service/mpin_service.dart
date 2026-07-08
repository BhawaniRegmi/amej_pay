// lib/services/mpin_service.dart
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:apay/model/mpin_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MpinService {
  static const String baseUrl = 'https://api.amejpays.com/v1';
  static const String tokenKey = 'token';

  // Helper method to get token from SharedPreferences
  Future<String?> _getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(tokenKey);
      developer.log(
        '🔑 Token retrieved: ${token != null ? 'Present (hidden)' : 'Not found'}',
      );
      return token;
    } catch (e) {
      developer.log('❌ Error retrieving token: $e');
      return null;
    }
  }

  // Helper method to get headers with token
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    final headers = {'Content-Type': 'application/json'};

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
      developer.log('🔐 Authorization header added');
    } else {
      developer.log('⚠️ No token found - Authorization header not added');
    }

    return headers;
  }

  Future<MpinStatusResponse> checkMpinStatus() async {
    try {
      final url = Uri.parse('$baseUrl/mpin');
      final headers = await _getHeaders();

      developer.log('🚀 GET Request to: $url');
      developer.log(
        '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
      );

      final response = await http.get(url, headers: headers);

      developer.log('📩 Response Code [GET /mpin]: ${response.statusCode}');
      developer.log('📦 Response Body [GET /mpin]: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MpinStatusResponse.fromJson(data);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid or expired token');
      } else {
        throw Exception('Failed to check MPIN status: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('❌ Error in checkMpinStatus: $e');
      throw Exception('Error: $e');
    }
  }

  Future<MpinSetResponse> setMpin({
    required String password,
    required String mpin,
    required String confirmMpin,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/mpin/set');
      final headers = await _getHeaders();
      final body = {
        'password': password,
        'mpin': mpin,
        'confirm_mpin': confirmMpin,
      };

      developer.log('🚀 POST Request to: $url');
      developer.log(
        '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
      );
      developer.log('📝 Request Body [setMpin]: ${json.encode(body)}');

      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      developer.log(
        '📩 Response Code [POST /mpin/set]: ${response.statusCode}',
      );
      developer.log('📦 Response Body [POST /mpin/set]: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MpinSetResponse.fromJson(data);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid or expired token');
      } else {
        throw Exception('Failed to set MPIN: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('❌ Error in setMpin: $e');
      throw Exception('Error: $e');
    }
  }

  Future<MpinChangeResponse> changeMpin({
    required String oldMpin,
    required String newMpin,
    required String confirmMpin,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/mpin/change');
      final headers = await _getHeaders();
      final body = {
        'old_mpin': oldMpin,
        'mpin': newMpin,
        'confirm_mpin': confirmMpin,
      };

      developer.log('🚀 POST Request to: $url');
      developer.log(
        '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
      );
      developer.log('📝 Request Body [changeMpin]: ${json.encode(body)}');

      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      developer.log(
        '📩 Response Code [POST /mpin/change]: ${response.statusCode}',
      );
      developer.log('📦 Response Body [POST /mpin/change]: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MpinChangeResponse.fromJson(data);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid or expired token');
      } else {
        throw Exception('Failed to change MPIN: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('❌ Error in changeMpin: $e');
      throw Exception('Error: $e');
    }
  }

  Future<MpinVerifyResponse> verifyMpin(String mpin) async {
    try {
      final url = Uri.parse('$baseUrl/mpin/verify');
      final headers = await _getHeaders();
      final body = {'mpin': mpin};

      developer.log('🚀 POST Request to: $url');
      developer.log(
        '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
      );
      developer.log('📝 Request Body [verifyMpin]: ${json.encode(body)}');

      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      developer.log(
        '📩 Response Code [POST /mpin/verify]: ${response.statusCode}',
      );
      developer.log('📦 Response Body [POST /mpin/verify]: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MpinVerifyResponse.fromJson(data);
      } else {
        throw Exception('Failed to verify MPIN: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('❌ Error in verifyMpin: $e');
      throw Exception('Error: $e');
    }
  }

  // Optional: Method to check if token exists
  Future<bool> hasToken() async {
    final token = await _getToken();
    return token != null && token.isNotEmpty;
  }

  // Optional: Method to clear token if needed
  Future<void> clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(tokenKey);
      developer.log('🗑️ Token cleared from SharedPreferences');
    } catch (e) {
      developer.log('❌ Error clearing token: $e');
    }
  }
}
