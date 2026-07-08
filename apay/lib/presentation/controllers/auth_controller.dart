import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../data/datasources/api_client.dart';
import '../../data/datasources/cache_service.dart';
import '../../service/shared_preference.dart';
import '../../service/biometric_service.dart';
import '../../service/biometric_auth_manager.dart';

class AuthController extends GetxController {
  final ApiClient _apiClient = ApiClient();
  final CacheService _cacheService = CacheService();
  final PreferencesService _prefsService = PreferencesService();
  final BiometricService _biometricService = BiometricService();
  final BiometricAuthManager _biometricAuthManager = BiometricAuthManager();

  final RxBool isLoggedIn = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isBiometricAvailable = false.obs;
  final RxBool isBiometricEnabled = false.obs;
  final RxString biometricType = 'Biometric'.obs;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
    _checkBiometricStatus();
  }

  Future<void> checkLoginStatus() async {
    isLoggedIn.value = await _prefsService.isLoggedIn();
  }

  Future<void> _checkBiometricStatus() async {
    final status = await _biometricService.getBiometricStatus();
    isBiometricAvailable.value = status['isSupported'] == true &&
                                status['canCheckBiometrics'] == true;
    isBiometricEnabled.value = status['isBiometricEnabled'] == true;

    final type = status['biometricType'];
    if (type == AppBiometricType.face) {
      biometricType.value = 'Face ID';
    } else if (type == AppBiometricType.fingerprint) {
      biometricType.value = 'Fingerprint';
    } else if (type == AppBiometricType.iris) {
      biometricType.value = 'Iris';
    }
  }

  Future<bool> tryBiometricLogin() async {
    try {
      final authenticated = await _biometricAuthManager.tryBiometricLogin();
      if (authenticated) {
        await _refreshTokenIfNeeded();
        await checkLoginStatus();
        return true;
      }
      return false;
    } catch (e) {
      print('Biometric login error: $e');
      return false;
    }
  }

  Future<bool> verifyMpinForLogin(String mpin) async {
    return await _biometricAuthManager.verifyMpinForBiometric(mpin);
  }

  Future<bool> setupBiometric({
    required String password,
    String? mpin,
  }) async {
    return await _biometricAuthManager.setupBiometric(
      password: password,
      mpin: mpin,
    );
  }

  Future<Map<String, dynamic>> _refreshTokenIfNeeded() async {
    try {
      final result = await _biometricAuthManager.refreshTokenIfNeeded();
      return result;
    } catch (e) {
      return {'success': false, 'message': 'Token refresh failed'};
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      await _apiClient.clearTokens();
      await _cacheService.clearAllCache();
      await _prefsService.clearSession();
      isLoggedIn.value = false;
      isBiometricEnabled.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> disableBiometric() async {
    await _biometricAuthManager.disableBiometric();
    isBiometricEnabled.value = false;
  }

  Future<bool> authenticateForPayment(String amount) async {
    return await _biometricAuthManager.authenticateForPayment(amount);
  }

  Future<Map<String, dynamic>> loginWithEmailPassword(
    String email,
    String password,
  ) async {
    isLoading.value = true;
    try {
      final response = await _apiClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200 && response.data['tokens'] != null) {
        final accessToken = response.data['tokens']['access'];
        final refreshToken = response.data['tokens']['refresh'];

        await _prefsService.saveAuthToken(accessToken);
        await _prefsService.saveRefreshToken(refreshToken);

        if (response.data['user'] != null) {
          final user = response.data['user'];
          await _prefsService.saveUserInfo(
            userId: user['id'].toString(),
            email: user['email'],
            fullName: user['full_name'] ?? '',
            image: user['image'] ?? '',
          );
        }

        await checkLoginStatus();
        await _checkBiometricStatus();

        return {
          'success': true,
          'message': response.data['message'] ?? 'Login successful',
          'user': response.data['user'],
          'has_mpin': response.data['user']?['has_mpin'] ?? false,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Login failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data?['message'] ??
            e.message ??
            'Network error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred',
      };
    } finally {
      isLoading.value = false;
    }
  }
}