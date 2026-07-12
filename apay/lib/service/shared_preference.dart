// // lib/services/preferences_service.dart
// import 'package:shared_preferences/shared_preferences.dart';

// class PreferencesService {
//   static final PreferencesService _instance = PreferencesService._internal();
//   factory PreferencesService() => _instance;
//   PreferencesService._internal();

//   // ============ KEYS ============
//   static const String _tokenKey = 'auth_token';
//   static const String _refreshTokenKey = 'refresh_token';
//   static const String _userIdKey = 'user_id';
//   static const String _userEmailKey = 'user_email';
//   static const String _userFullNameKey = 'user_full_name';
//   static const String _userImageKey = 'user_image';
//   static const String _notificationsKey = 'notifications_enabled';
//   static const String _biometricKey = 'biometric_login_enabled';
//   static const String _themeKey = 'theme_mode';
//   static const String _languageKey = 'language_code';
//   static const String _pinKey = 'app_pin';
//   static const String _onboardingKey = 'onboarding_completed';

//   // ============ ONBOARDING ============

//   Future<void> setOnboardingCompleted() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setBool(_onboardingKey, true);
//       print('✅ Onboarding marked as completed');
//     } catch (e) {
//       print('❌ Error saving onboarding status: $e');
//     }
//   }

//   Future<bool> isOnboardingCompleted() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final bool? completed = prefs.getBool(_onboardingKey);
//       return completed ?? false;
//     } catch (e) {
//       print('❌ Error checking onboarding status: $e');
//       return false;
//     }
//   }

//   // ============ SESSION MANAGEMENT ============

//   Future<void> saveAuthToken(String token) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_tokenKey, token);
//   }

//   Future<String?> getAuthToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_tokenKey);
//   }

//   Future<void> saveRefreshToken(String token) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_refreshTokenKey, token);
//   }

//   Future<String?> getRefreshToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_refreshTokenKey);
//   }

//   Future<void> saveUserInfo({
//     required String userId,
//     required String email,
//     required String fullName,
//     String? image,
//   }) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_userIdKey, userId);
//     await prefs.setString(_userEmailKey, email);
//     await prefs.setString(_userFullNameKey, fullName);
//     if (image != null) {
//       await prefs.setString(_userImageKey, image);
//     }
//   }

//   Future<String?> getUserId() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_userIdKey);
//   }

//   Future<String?> getUserEmail() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_userEmailKey);
//   }

//   Future<String?> getUserFullName() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_userFullNameKey);
//   }

//   Future<String?> getUserImage() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_userImageKey);
//   }

//   Future<bool> isLoggedIn() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_tokenKey) != null;
//   }

//   /// Clear ONLY session data (keep preferences)
//   Future<void> clearSession() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();

//       // Clear session keys
//       await prefs.remove(_tokenKey);
//       await prefs.remove(_refreshTokenKey);
//       await prefs.remove(_userIdKey);
//       await prefs.remove(_userEmailKey);
//       await prefs.remove(_userFullNameKey);
//       await prefs.remove(_userImageKey);

//       // DO NOT clear preferences:
//       // - notifications_enabled
//       // - biometric_login_enabled
//       // - theme_mode
//       // - language_code
//       // - app_pin
//       // - onboarding_completed

//       print('✅ Session data cleared successfully');
//     } catch (e) {
//       print('❌ Error clearing session: $e');
//       rethrow;
//     }
//   }

//   /// Clear ALL data (including preferences) - Use with caution
//   Future<void> clearAll() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.clear();
//       print('✅ All data cleared');
//     } catch (e) {
//       print('❌ Error clearing all data: $e');
//       rethrow;
//     }
//   }

//   // ============ PREFERENCES ============

//   Future<void> saveNotificationsEnabled(bool enabled) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(_notificationsKey, enabled);
//   }

//   Future<bool> getNotificationsEnabled() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getBool(_notificationsKey) ?? true;
//   }

//   Future<void> saveBiometricEnabled(bool enabled) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(_biometricKey, enabled);
//   }

//   Future<bool> getBiometricEnabled() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getBool(_biometricKey) ?? false;
//   }

//   Future<void> saveThemeMode(String themeMode) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_themeKey, themeMode);
//   }

//   Future<String> getThemeMode() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_themeKey) ?? 'light';
//   }

//   Future<void> saveLanguage(String languageCode) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_languageKey, languageCode);
//   }

//   Future<String> getLanguage() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_languageKey) ?? 'en';
//   }

//   Future<void> savePin(String pin) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_pinKey, pin);
//   }

//   Future<String?> getPin() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_pinKey);
//   }

//   Future<bool> hasPin() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_pinKey) != null;
//   }

//   // ============ UTILITY ============

//   /// Debug: Print all stored data
//   Future<void> printAllData() async {
//     final prefs = await SharedPreferences.getInstance();
//     final keys = prefs.getKeys();
//     print('📊 ====== SHARED PREFERENCES DATA ======');
//     for (final key in keys) {
//       final value = prefs.get(key);
//       print('  $key: $value');
//     }
//     print('📊 ====== END ======');
//   }

//   Future<void> setString(String key, String value) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(key, value);
//   }

//   Future<String?> getString(String key) async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(key);
//   }

//   Future<void> setDouble(String key, double value) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setDouble(key, value);
//   }

//   Future<double?> getDouble(String key) async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getDouble(key);
//   }

//   Future<void> remove(String key) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(key);
//   }
// }







// lib/services/preferences_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PreferencesService {
  static final PreferencesService _instance = PreferencesService._internal();
  factory PreferencesService() => _instance;
  PreferencesService._internal();

  // ============ KEYS ============
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';
  static const String _userFullNameKey = 'user_full_name';
  static const String _userImageKey = 'user_image';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _biometricKey = 'biometric_login_enabled';
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language_code';
  static const String _pinKey = 'app_pin';
  static const String _onboardingKey = 'onboarding_completed';
  
  // New currency keys
  static const String _defaultCurrencyKey = 'default_currency';
  static const String _currencyRatesKey = 'currency_rates';
  static const String _currencyRatesDateKey = 'currency_rates_date';

  // ============ ONBOARDING ============

  Future<void> setOnboardingCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingKey, true);
      print('✅ Onboarding marked as completed');
    } catch (e) {
      print('❌ Error saving onboarding status: $e');
    }
  }

  Future<bool> isOnboardingCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bool? completed = prefs.getBool(_onboardingKey);
      return completed ?? false;
    } catch (e) {
      print('❌ Error checking onboarding status: $e');
      return false;
    }
  }

  // ============ SESSION MANAGEMENT ============

  Future<void> saveAuthToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshTokenKey, token);
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  Future<void> saveUserInfo({
    required String userId,
    required String email,
    required String fullName,
    String? image,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
    await prefs.setString(_userEmailKey, email);
    await prefs.setString(_userFullNameKey, fullName);
    if (image != null) {
      await prefs.setString(_userImageKey, image);
    }
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  Future<String?> getUserFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userFullNameKey);
  }

  Future<String?> getUserImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userImageKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey) != null;
  }

  /// Clear ONLY session data (keep preferences)
  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Clear session keys
      await prefs.remove(_tokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_userIdKey);
      await prefs.remove(_userEmailKey);
      await prefs.remove(_userFullNameKey);
      await prefs.remove(_userImageKey);

      // DO NOT clear preferences:
      // - notifications_enabled
      // - biometric_login_enabled
      // - theme_mode
      // - language_code
      // - app_pin
      // - onboarding_completed
      // - default_currency
      // - currency_rates
      // - currency_rates_date

      print('✅ Session data cleared successfully');
    } catch (e) {
      print('❌ Error clearing session: $e');
      rethrow;
    }
  }

  /// Clear ALL data (including preferences) - Use with caution
  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('✅ All data cleared');
    } catch (e) {
      print('❌ Error clearing all data: $e');
      rethrow;
    }
  }

  // ============ PREFERENCES ============

  Future<void> saveNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? true;
  }

  Future<void> saveBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricKey, enabled);
  }

  Future<bool> getBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_biometricKey) ?? false;
  }

  Future<void> saveThemeMode(String themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, themeMode);
  }

  Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeKey) ?? 'light';
  }

  Future<void> saveLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? 'en';
  }

  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey);
  }

  Future<bool> hasPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey) != null;
  }

  // ============ CURRENCY METHODS ============

  /// Save the user's default currency
  Future<void> saveDefaultCurrency(String currencyCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_defaultCurrencyKey, currencyCode);
      print('✅ Default currency saved: $currencyCode');
    } catch (e) {
      print('❌ Error saving default currency: $e');
      rethrow;
    }
  }

  /// Get the user's default currency
  Future<String> getDefaultCurrency() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_defaultCurrencyKey) ?? 'USD';
    } catch (e) {
      print('❌ Error getting default currency: $e');
      return 'USD';
    }
  }

  /// Save all currency rates
  Future<void> saveCurrencyRates(List<Map<String, dynamic>> rates, String date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String ratesJson = jsonEncode(rates);
      await prefs.setString(_currencyRatesKey, ratesJson);
      await prefs.setString(_currencyRatesDateKey, date);
      print('✅ Currency rates saved: ${rates.length} rates, date: $date');
    } catch (e) {
      print('❌ Error saving currency rates: $e');
      rethrow;
    }
  }

  /// Get all currency rates
  Future<List<Map<String, dynamic>>> getCurrencyRates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? ratesJson = prefs.getString(_currencyRatesKey);
      if (ratesJson != null && ratesJson.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(ratesJson);
        return decoded.map((item) => Map<String, dynamic>.from(item)).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error getting currency rates: $e');
      return [];
    }
  }

  /// Get currency rates date
  Future<String?> getCurrencyRatesDate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_currencyRatesDateKey);
    } catch (e) {
      print('❌ Error getting currency rates date: $e');
      return null;
    }
  }

  /// Get a specific currency rate by currency code
  Future<Map<String, dynamic>?> getCurrencyRate(String currencyCode) async {
    try {
      final rates = await getCurrencyRates();
      return rates.firstWhere(
        (rate) => rate['currency_code'] == currencyCode,
        orElse: () => {},
      );
    } catch (e) {
      print('❌ Error getting currency rate for $currencyCode: $e');
      return null;
    }
  }

  /// Get the symbol for a currency code
  Future<String> getCurrencySymbol(String currencyCode) async {
    try {
      final rate = await getCurrencyRate(currencyCode);
      return rate?['symbol'] ?? '\$';
    } catch (e) {
      print('❌ Error getting currency symbol for $currencyCode: $e');
      return '\$';
    }
  }

  /// Check if currency rates are cached
  Future<bool> hasCurrencyRates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_currencyRatesKey);
    } catch (e) {
      print('❌ Error checking currency rates: $e');
      return false;
    }
  }

  /// Clear currency data
  Future<void> clearCurrencyData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currencyRatesKey);
      await prefs.remove(_currencyRatesDateKey);
      print('✅ Currency data cleared');
    } catch (e) {
      print('❌ Error clearing currency data: $e');
      rethrow;
    }
  }

  // ============ UTILITY ============

  /// Debug: Print all stored data
  Future<void> printAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      print('📊 ====== SHARED PREFERENCES DATA ======');
      for (final key in keys) {
        final value = prefs.get(key);
        print('  $key: $value');
      }
      print('📊 ====== END ======');
    } catch (e) {
      print('❌ Error printing data: $e');
    }
  }

  Future<void> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> setDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, value);
  }

  Future<double?> getDouble(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key);
  }

  Future<void> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  Future<void> setInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  Future<int?> getInt(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key);
  }

  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}