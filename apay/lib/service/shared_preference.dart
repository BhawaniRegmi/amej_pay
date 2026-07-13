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















// lib/service/shared_preference.dart
import 'dart:convert';
import 'package:apay/model/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  
  // Login response and currency keys
  static const String _keyLoginResponse = 'login_response';
  static const String _keyCurrencyRates = 'currency_rates';
  
  // Currency preference keys
  static const String _prefSelectedCurrency = 'selected_currency';
  static const String _prefSelectedCurrencySymbol = 'selected_currency_symbol';
  static const String _prefDisplayCurrency = 'display_currency';
  static const String _prefDisplayCurrencySymbol = 'display_currency_symbol';
  static const String _prefDisplayBalance = 'display_balance';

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
      
      // Clear login response and currency data
      await prefs.remove(_keyLoginResponse);
      await prefs.remove(_keyCurrencyRates);
      
      // Clear currency preferences
      await prefs.remove(_prefSelectedCurrency);
      await prefs.remove(_prefSelectedCurrencySymbol);
      await prefs.remove(_prefDisplayCurrency);
      await prefs.remove(_prefDisplayCurrencySymbol);
      await prefs.remove(_prefDisplayBalance);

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

  // ============ LOGIN RESPONSE ============
  
  /// Save complete login response with user data, tokens, and currency rates
  Future<void> saveLoginResponse(LoginResponse response) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final jsonString = jsonEncode(response.toJson());
      await prefs.setString(_keyLoginResponse, jsonString);
      
      // Also save currency rates separately for easy access
      await saveCurrencyRates(response.currencyRates);
      
      // Save user default currency as selected currency
      if (response.user.defaultCurrency.isNotEmpty) {
        await setString(_prefSelectedCurrency, response.user.defaultCurrency);
        // Find and save the symbol for the default currency
        final rate = response.currencyRates.getRateByCode(response.user.defaultCurrency);
        if (rate != null) {
          await setString(_prefSelectedCurrencySymbol, rate.symbol);
        }
      }
      
      print('✅ Login response saved successfully');
    } catch (e) {
      print('❌ Error saving login response: $e');
      rethrow;
    }
  }

  /// Get complete login response
  Future<LoginResponse?> getLoginResponse() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyLoginResponse);
    if (jsonString == null || jsonString.isEmpty) {
      print('⚠️ No login response found');
      return null;
    }
    
    try {
      final json = jsonDecode(jsonString);
      final response = LoginResponse.fromJson(json);
      print('✅ Login response retrieved successfully with ${response.currencyRates.rates.length} currencies');
      return response;
    } catch (e) {
      print('❌ Error parsing login response: $e');
      return null;
    }
  }

  // ============ CURRENCY RATES ============

  /// Save currency rates separately for quick access
  Future<void> saveCurrencyRates(CurrencyRates rates) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      await prefs.setString(_keyCurrencyRates, jsonEncode(rates.toJson()));
      print('✅ Currency rates saved successfully');
    } catch (e) {
      print('❌ Error saving currency rates: $e');
    }
  }

  /// Get saved currency rates
  Future<CurrencyRates?> getCurrencyRates() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyCurrencyRates);
    if (jsonString == null) {
      print('⚠️ No currency rates found');
      return null;
    }
    
    try {
      final json = jsonDecode(jsonString);
      return CurrencyRates.fromJson(json);
    } catch (e) {
      print('❌ Error parsing currency rates: $e');
      return null;
    }
  }

  /// Get a specific currency rate by code
  Future<CurrencyRate?> getCurrencyRate(String code) async {
    try {
      final rates = await getCurrencyRates();
      if (rates != null) {
        return rates.getRateByCode(code);
      }
      return null;
    } catch (e) {
      print('❌ Error getting currency rate for $code: $e');
      return null;
    }
  }

  /// Get all supported currencies
  Future<List<CurrencyRate>> getSupportedCurrencies() async {
    try {
      final rates = await getCurrencyRates();
      if (rates != null) {
        return rates.getSupportedCurrencies();
      }
      return [];
    } catch (e) {
      print('❌ Error getting supported currencies: $e');
      return [];
    }
  }

  // ============ CURRENCY PREFERENCES ============

  /// Get selected currency (for display)
  Future<String> getSelectedCurrency() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefSelectedCurrency) ?? 'USD';
    } catch (e) {
      print('❌ Error getting selected currency: $e');
      return 'USD';
    }
  }

  /// Save selected currency
  Future<void> saveSelectedCurrency(String currencyCode, {String? symbol}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefSelectedCurrency, currencyCode);
      
      if (symbol != null) {
        await prefs.setString(_prefSelectedCurrencySymbol, symbol);
      } else {
        // Try to find symbol from currency rates
        final rate = await getCurrencyRate(currencyCode);
        if (rate != null) {
          await prefs.setString(_prefSelectedCurrencySymbol, rate.symbol);
        }
      }
      
      print('✅ Selected currency saved: $currencyCode');
    } catch (e) {
      print('❌ Error saving selected currency: $e');
    }
  }

  /// Get selected currency symbol
  Future<String> getSelectedCurrencySymbol() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefSelectedCurrencySymbol) ?? '\$';
    } catch (e) {
      print('❌ Error getting selected currency symbol: $e');
      return '\$';
    }
  }

  /// Save display currency (for converted balance)
  Future<void> saveDisplayCurrency(String currencyCode, String symbol) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefDisplayCurrency, currencyCode);
      await prefs.setString(_prefDisplayCurrencySymbol, symbol);
      print('✅ Display currency saved: $currencyCode');
    } catch (e) {
      print('❌ Error saving display currency: $e');
    }
  }

  /// Get display currency
  Future<String> getDisplayCurrency() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefDisplayCurrency) ?? 'USD';
    } catch (e) {
      print('❌ Error getting display currency: $e');
      return 'USD';
    }
  }

  /// Get display currency symbol
  Future<String> getDisplayCurrencySymbol() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefDisplayCurrencySymbol) ?? '\$';
    } catch (e) {
      print('❌ Error getting display currency symbol: $e');
      return '\$';
    }
  }

  /// Save display balance (converted amount)
  Future<void> saveDisplayBalance(double amount) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefDisplayBalance, amount);
      print('✅ Display balance saved: $amount');
    } catch (e) {
      print('❌ Error saving display balance: $e');
    }
  }

  /// Get display balance
  Future<double> getDisplayBalance() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble(_prefDisplayBalance) ?? 0.0;
    } catch (e) {
      print('❌ Error getting display balance: $e');
      return 0.0;
    }
  }

  /// Clear all currency preferences
  Future<void> clearCurrencyPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefSelectedCurrency);
      await prefs.remove(_prefSelectedCurrencySymbol);
      await prefs.remove(_prefDisplayCurrency);
      await prefs.remove(_prefDisplayCurrencySymbol);
      await prefs.remove(_prefDisplayBalance);
      print('✅ Currency preferences cleared');
    } catch (e) {
      print('❌ Error clearing currency preferences: $e');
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

  // ============ GENERIC METHODS ============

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

  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  /// Check if a key exists
  Future<bool> containsKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(key);
  }

  /// Get all keys
  Future<Set<String>> getKeys() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getKeys();
  }

  // ============ DEBUG ============

  /// Debug: Check if login response exists and print summary
  Future<void> debugCheckLoginResponse() async {
    final prefs = await SharedPreferences.getInstance();
    print('📊 ====== CHECKING LOGIN RESPONSE ======');
    
    // Check if the key exists
    final exists = prefs.containsKey(_keyLoginResponse);
    print('  Key exists: $exists');
    
    if (exists) {
      final value = prefs.getString(_keyLoginResponse);
      print('  Value length: ${value?.length ?? 0}');
      if (value != null && value.isNotEmpty) {
        print('  First 100 chars: ${value.substring(0, value.length > 100 ? 100 : value.length)}...');
        
        try {
          final json = jsonDecode(value);
          final response = LoginResponse.fromJson(json);
          print('  ✅ Parsed successfully!');
          print('  User: ${response.user.fullName}');
          print('  Currency rates: ${response.currencyRates.rates.length}');
          print('  Base currency: ${response.currencyRates.base}');
        } catch (e) {
          print('  ❌ Failed to parse: $e');
        }
      } else {
        print('  ⚠️ Value is null or empty');
      }
    } else {
      print('  ⚠️ Key does not exist');
    }
    
    print('📊 ====== END ======');
  }

  /// Debug: Print all stored data
  Future<void> printAllData() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    print('📊 ====== SHARED PREFERENCES DATA ======');
    for (final key in keys) {
      final value = prefs.get(key);
      print('  $key: $value');
    }
    print('📊 ====== END ======');
  }

  /// Debug: Print currency data only
  Future<void> printCurrencyData() async {
    print('📊 ====== CURRENCY DATA ======');
    
    final selectedCurrency = await getSelectedCurrency();
    final selectedSymbol = await getSelectedCurrencySymbol();
    final displayCurrency = await getDisplayCurrency();
    final displaySymbol = await getDisplayCurrencySymbol();
    final displayBalance = await getDisplayBalance();
    
    print('  Selected Currency: $selectedCurrency');
    print('  Selected Symbol: $selectedSymbol');
    print('  Display Currency: $displayCurrency');
    print('  Display Symbol: $displaySymbol');
    print('  Display Balance: $displayBalance');
    
    final rates = await getCurrencyRates();
    if (rates != null) {
      print('  Base Currency: ${rates.base}');
      print('  Date: ${rates.date}');
      print('  Total Rates: ${rates.rates.length}');
      print('  Rates:');
      for (final rate in rates.rates) {
        print('    - ${rate.currencyCode}: ${rate.rate} (${rate.symbol})');
      }
    } else {
      print('  No currency rates found');
    }
    print('📊 ====== END ======');
  }
}