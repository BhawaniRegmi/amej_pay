import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart' as local_auth;

enum AppBiometricType { none, fingerprint, face, iris }

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final local_auth.LocalAuthentication _localAuth =
      local_auth.LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _biometricSetupKey = 'biometric_setup_complete';
  static const String _mpinHashKey = 'mpin_hash';

  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } catch (e) {
      debugPrint('Error checking device biometric support: $e');
      return false;
    }
  }

  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      debugPrint('Error checking biometrics capability: $e');
      return false;
    }
  }

  Future<AppBiometricType> getAvailableBiometricType() async {
    try {
      final availableBiometrics = await _localAuth.getAvailableBiometrics();

      if (availableBiometrics.contains(local_auth.BiometricType.face)) {
        return AppBiometricType.face;
      } else if (availableBiometrics.contains(
        local_auth.BiometricType.fingerprint,
      )) {
        return AppBiometricType.fingerprint;
      } else if (availableBiometrics.contains(local_auth.BiometricType.iris)) {
        return AppBiometricType.iris;
      }
      return AppBiometricType.none;
    } catch (e) {
      debugPrint('Error getting available biometric type: $e');
      return AppBiometricType.none;
    }
  }

  Future<bool> authenticateWithBiometric({
    required String localizedReason,
    bool biometricOnly = true,
  }) async {
    try {
      final isSupported = await isDeviceSupported();
      if (!isSupported) {
        debugPrint('Device does not support biometric authentication');
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: local_auth.AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: biometricOnly,
          //  falseErrors: false,
        ),
      );
    } on Exception catch (e) {
      debugPrint('Biometric authentication error: $e');
      return false;
    }
  }

  Future<bool> authenticateForLogin() async {
    final biometricType = await getAvailableBiometricType();
    String reason;
    switch (biometricType) {
      case AppBiometricType.face:
        reason = 'Authenticate with Face ID to login';
        break;
      case AppBiometricType.fingerprint:
        reason = 'Authenticate with Fingerprint to login';
        break;
      case AppBiometricType.iris:
        reason = 'Authenticate with Iris to login';
        break;
      case AppBiometricType.none:
        return false;
    }

    return authenticateWithBiometric(localizedReason: reason);
  }

  Future<bool> authenticateForPayment(String amount) async {
    final biometricType = await getAvailableBiometricType();
    String reason;
    switch (biometricType) {
      case AppBiometricType.face:
        reason = 'Confirm payment of $amount using Face ID';
        break;
      case AppBiometricType.fingerprint:
        reason = 'Confirm payment of $amount using Fingerprint';
        break;
      case AppBiometricType.iris:
        reason = 'Confirm payment of $amount using Iris';
        break;
      case AppBiometricType.none:
        return false;
    }

    return authenticateWithBiometric(localizedReason: reason);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _secureStorage.write(
      key: _biometricEnabledKey,
      value: enabled.toString(),
    );
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _secureStorage.read(key: _biometricEnabledKey);
    return value == 'true';
  }

  Future<void> setBiometricSetupComplete(bool complete) async {
    await _secureStorage.write(
      key: _biometricSetupKey,
      value: complete.toString(),
    );
  }

  Future<bool> isBiometricSetupComplete() async {
    final value = await _secureStorage.read(key: _biometricSetupKey);
    return value == 'true';
  }

  Future<void> saveMpinHash(String mpinHash) async {
    await _secureStorage.write(key: _mpinHashKey, value: mpinHash);
  }

  Future<String?> getMpinHash() async {
    return await _secureStorage.read(key: _mpinHashKey);
  }

  bool verifyMpin(String inputMpin, String storedHash) {
    return inputMpin.hashCode.toString() == storedHash;
  }

  String hashMpin(String mpin) {
    return mpin.hashCode.toString();
  }

  Future<void> clearAllBiometricData() async {
    await _secureStorage.delete(key: _biometricEnabledKey);
    await _secureStorage.delete(key: _biometricSetupKey);
    await _secureStorage.delete(key: _mpinHashKey);
  }

  Future<Map<String, dynamic>> getBiometricStatus() async {
    final isSupported = await isDeviceSupported();
    final canCheck = await canCheckBiometrics();
    final biometricType = await getAvailableBiometricType();
    final isEnabled = await isBiometricEnabled();
    final isSetup = await isBiometricSetupComplete();

    return {
      'isSupported': isSupported,
      'canCheckBiometrics': canCheck,
      'biometricType': biometricType,
      'isBiometricEnabled': isEnabled,
      'isBiometricSetupComplete': isSetup,
    };
  }
}
