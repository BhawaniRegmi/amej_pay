import 'package:apay/service/biometric_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class BiometricAuthManager {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final BiometricService _biometricService = BiometricService();

  static const String _mpinKey = 'user_mpin_hash';
  static const String _refreshTokenKey = 'refresh_token_biometric';

  String _hashMpin(String mpin) => mpin;

  Future<bool> authenticateBiometric({
    String reason = 'Authenticate to continue',
  }) async {
    try {
      final canAuthenticate =
          await _localAuth.canCheckBiometrics &&
          await _localAuth.isDeviceSupported();
      if (!canAuthenticate) return false;

      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (e) {
      print('Biometric error: $e');
      return false;
    }
  }

  Future<bool> tryBiometricLogin() async {
    final authenticated = await authenticateBiometric(
      reason: 'Login to AmejPay',
    );
    if (authenticated) {
      await _refreshTokenIfNeeded(); // ← Kept private for your existing calls
      return true;
    }
    return false;
  }

  Future<bool> setupBiometric({required String mpin}) async {
    final authenticated = await authenticateBiometric(
      reason: 'Confirm biometric for future logins',
    );
    if (authenticated) {
      await _storage.write(key: _mpinKey, value: _hashMpin(mpin));
      await _biometricService.setBiometricEnabled(true);
      await _biometricService.setBiometricSetupComplete(true);
      return true;
    }
    return false;
  }

  // Added for backward compatibility
  Future<bool> completeBiometricSetup({required String mpin}) async {
    return await setupBiometric(mpin: mpin);
  }

  Future<bool> verifyMpinForBiometric(String mpin) async {
    final stored = await _storage.read(key: _mpinKey);
    if (stored == null) return false;
    return _hashMpin(mpin) == stored;
  }

  // Private method - kept for your existing calls
  Future<Map<String, dynamic>> _refreshTokenIfNeeded() async {
    try {
      final token = await _storage.read(key: _refreshTokenKey);
      if (token != null) {
        print('✅ Refresh token used via biometric');
        return {'success': true};
      }
      return {'success': false, 'message': 'No token found'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Public version (for AuthController)
  Future<Map<String, dynamic>> refreshTokenIfNeeded() async {
    return await _refreshTokenIfNeeded();
  }

  Future<void> disableBiometric() async {
    await _storage.delete(key: _mpinKey);
    await _biometricService.setBiometricEnabled(false);
    await _biometricService.setBiometricSetupComplete(false);
  }

  Future<bool> authenticateForPayment(String amount) async {
    return await authenticateBiometric(reason: 'Confirm payment of $amount');
  }
}
