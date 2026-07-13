

// // lib/models/login_response.dart

// class LoginResponse {
//   final bool success;
//   final String message;
//   final User user;
//   final Tokens tokens;
//   final CurrencyRates currencyRates;

//   LoginResponse({
//     required this.success,
//     required this.message,
//     required this.user,
//     required this.tokens,
//     required this.currencyRates,
//   });

//   factory LoginResponse.fromJson(Map<String, dynamic> json) {
//     return LoginResponse(
//       success: json['success'] ?? false,
//       message: json['message'] ?? '',
//       user: User.fromJson(json['user'] ?? {}),
//       tokens: Tokens.fromJson(json['tokens'] ?? {}),
//       currencyRates: CurrencyRates.fromJson(json['currency_rates'] ?? {}),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'success': success,
//       'message': message,
//       'user': user.toJson(),
//       'tokens': tokens.toJson(),
//       'currency_rates': currencyRates.toJson(),
//     };
//   }
// }

// class User {
//   final int id;
//   final String email;
//   final String firstName;
//   final String lastName;
//   final String fullName;
//   final String? role;
//   final bool mustChangePassword;
//   final bool hasMpin;
//   final bool passwordExpired;
//   final bool mpinExpired;
//   final String defaultCurrency;

//   User({
//     required this.id,
//     required this.email,
//     required this.firstName,
//     required this.lastName,
//     required this.fullName,
//     this.role,
//     required this.mustChangePassword,
//     required this.hasMpin,
//     required this.passwordExpired,
//     required this.mpinExpired,
//     required this.defaultCurrency,
//   });

//   factory User.fromJson(Map<String, dynamic> json) {
//     return User(
//       id: json['id'] ?? 0,
//       email: json['email'] ?? '',
//       firstName: json['first_name'] ?? '',
//       lastName: json['last_name'] ?? '',
//       fullName: json['full_name'] ?? '',
//       role: json['role'],
//       mustChangePassword: json['must_change_password'] ?? false,
//       hasMpin: json['has_mpin'] ?? false,
//       passwordExpired: json['password_expired'] ?? false,
//       mpinExpired: json['mpin_expired'] ?? false,
//       defaultCurrency: json['default_currency'] ?? 'USD',
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'email': email,
//       'first_name': firstName,
//       'last_name': lastName,
//       'full_name': fullName,
//       'role': role,
//       'must_change_password': mustChangePassword,
//       'has_mpin': hasMpin,
//       'password_expired': passwordExpired,
//       'mpin_expired': mpinExpired,
//       'default_currency': defaultCurrency,
//     };
//   }
// }

// class Tokens {
//   final String refresh;
//   final String access;

//   Tokens({
//     required this.refresh,
//     required this.access,
//   });

//   factory Tokens.fromJson(Map<String, dynamic> json) {
//     return Tokens(
//       refresh: json['refresh'] ?? '',
//       access: json['access'] ?? '',
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'refresh': refresh,
//       'access': access,
//     };
//   }
// }

// class CurrencyRates {
//   final String base;
//   final String date;
//   final List<CurrencyRate> rates;

//   CurrencyRates({
//     required this.base,
//     required this.date,
//     required this.rates,
//   });

//   factory CurrencyRates.fromJson(Map<String, dynamic> json) {
//     final ratesList = json['rates'] as List? ?? [];
//     return CurrencyRates(
//       base: json['base'] ?? 'USD',
//       date: json['date'] ?? '',
//       rates: ratesList.map((e) => CurrencyRate.fromJson(e)).toList(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'base': base,
//       'date': date,
//       'rates': rates.map((e) => e.toJson()).toList(),
//     };
//   }

//   CurrencyRate? getRateByCode(String code) {
//     try {
//       return rates.firstWhere((rate) => rate.currencyCode == code);
//     } catch (e) {
//       return null;
//     }
//   }

//   List<CurrencyRate> getSupportedCurrencies() {
//     return rates;
//   }
// }

// class CurrencyRate {
//   final String countryName;
//   final String currencyCode;
//   final String currencyName;
//   final String symbol;
//   final double rate;

//   CurrencyRate({
//     required this.countryName,
//     required this.currencyCode,
//     required this.currencyName,
//     required this.symbol,
//     required this.rate,
//   });

//   factory CurrencyRate.fromJson(Map<String, dynamic> json) {
//     return CurrencyRate(
//       countryName: json['country_name'] ?? '',
//       currencyCode: json['currency_code'] ?? '',
//       currencyName: json['currency_name'] ?? '',
//       symbol: json['symbol'] ?? '',
//       rate: (json['rate'] ?? 0.0).toDouble(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'country_name': countryName,
//       'currency_code': currencyCode,
//       'currency_name': currencyName,
//       'symbol': symbol,
//       'rate': rate,
//     };
//   }
// }







// // lib/model/login_response.dart

// class LoginResponse {
//   final bool success;
//   final String message;
//   final User user;
//   final Tokens tokens;
//   final CurrencyRates currencyRates;

//   LoginResponse({
//     required this.success,
//     required this.message,
//     required this.user,
//     required this.tokens,
//     required this.currencyRates,
//   });

//   factory LoginResponse.fromJson(Map<String, dynamic> json) {
//     return LoginResponse(
//       success: json['success'] ?? false,
//       message: json['message'] ?? '',
//       user: User.fromJson(json['user'] ?? {}),
//       tokens: Tokens.fromJson(json['tokens'] ?? {}),
//       currencyRates: CurrencyRates.fromJson(json['currency_rates'] ?? {}),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'success': success,
//       'message': message,
//       'user': user.toJson(),
//       'tokens': tokens.toJson(),
//       'currency_rates': currencyRates.toJson(),
//     };
//   }
// }

// class User {
//   final int id;
//   final String email;
//   final String firstName;
//   final String lastName;
//   final String fullName;
//   final String? role;
//   final bool mustChangePassword;
//   final bool hasMpin;
//   final bool passwordExpired;
//   final bool mpinExpired;
//   final String defaultCurrency;

//   User({
//     required this.id,
//     required this.email,
//     required this.firstName,
//     required this.lastName,
//     required this.fullName,
//     this.role,
//     required this.mustChangePassword,
//     required this.hasMpin,
//     required this.passwordExpired,
//     required this.mpinExpired,
//     required this.defaultCurrency,
//   });

//   factory User.fromJson(Map<String, dynamic> json) {
//     return User(
//       id: json['id'] ?? 0,
//       email: json['email'] ?? '',
//       firstName: json['first_name'] ?? '',
//       lastName: json['last_name'] ?? '',
//       fullName: json['full_name'] ?? '',
//       role: json['role'],
//       mustChangePassword: json['must_change_password'] ?? false,
//       hasMpin: json['has_mpin'] ?? false,
//       passwordExpired: json['password_expired'] ?? false,
//       mpinExpired: json['mpin_expired'] ?? false,
//       defaultCurrency: json['default_currency'] ?? 'USD',
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'email': email,
//       'first_name': firstName,
//       'last_name': lastName,
//       'full_name': fullName,
//       'role': role,
//       'must_change_password': mustChangePassword,
//       'has_mpin': hasMpin,
//       'password_expired': passwordExpired,
//       'mpin_expired': mpinExpired,
//       'default_currency': defaultCurrency,
//     };
//   }
// }

// class Tokens {
//   final String refresh;
//   final String access;

//   Tokens({
//     required this.refresh,
//     required this.access,
//   });

//   factory Tokens.fromJson(Map<String, dynamic> json) {
//     return Tokens(
//       refresh: json['refresh'] ?? '',
//       access: json['access'] ?? '',
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'refresh': refresh,
//       'access': access,
//     };
//   }
// }

// class CurrencyRates {
//   final String base;
//   final String date;
//   final List<CurrencyRate> rates;

//   CurrencyRates({
//     required this.base,
//     required this.date,
//     required this.rates,
//   });

//   factory CurrencyRates.fromJson(Map<String, dynamic> json) {
//     final ratesList = json['rates'] as List? ?? [];
//     return CurrencyRates(
//       base: json['base'] ?? 'USD',
//       date: json['date'] ?? '',
//       rates: ratesList.map((e) => CurrencyRate.fromJson(e)).toList(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'base': base,
//       'date': date,
//       'rates': rates.map((e) => e.toJson()).toList(),
//     };
//   }

//   CurrencyRate? getRateByCode(String code) {
//     try {
//       return rates.firstWhere((rate) => rate.currencyCode == code);
//     } catch (e) {
//       return null;
//     }
//   }

//   List<CurrencyRate> getSupportedCurrencies() {
//     return rates;
//   }
// }

// class CurrencyRate {
//   final String countryName;
//   final String currencyCode;
//   final String currencyName;
//   final String symbol;
//   final double rate;

//   CurrencyRate({
//     required this.countryName,
//     required this.currencyCode,
//     required this.currencyName,
//     required this.symbol,
//     required this.rate,
//   });

//   factory CurrencyRate.fromJson(Map<String, dynamic> json) {
//     return CurrencyRate(
//       countryName: json['country_name'] ?? '',
//       currencyCode: json['currency_code'] ?? '',
//       currencyName: json['currency_name'] ?? '',
//       symbol: json['symbol'] ?? '',
//       rate: (json['rate'] ?? 0.0).toDouble(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'country_name': countryName,
//       'currency_code': currencyCode,
//       'currency_name': currencyName,
//       'symbol': symbol,
//       'rate': rate,
//     };
//   }
// }





// lib/model/login_response.dart

class LoginResponse {
  final bool success;
  final String message;
  final User user;
  final Tokens tokens;
  final CurrencyRates currencyRates;

  LoginResponse({
    required this.success,
    required this.message,
    required this.user,
    required this.tokens,
    required this.currencyRates,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
      tokens: Tokens.fromJson(json['tokens'] ?? {}),
      currencyRates: CurrencyRates.fromJson(json['currency_rates'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'user': user.toJson(),
      'tokens': tokens.toJson(),
      'currency_rates': currencyRates.toJson(),
    };
  }
}

class User {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String fullName;
  final String? role;
  final bool mustChangePassword;
  final bool hasMpin;
  final bool passwordExpired;
  final bool mpinExpired;
  final String defaultCurrency;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    this.role,
    required this.mustChangePassword,
    required this.hasMpin,
    required this.passwordExpired,
    required this.mpinExpired,
    required this.defaultCurrency,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      fullName: json['full_name'] ?? '',
      role: json['role'],
      mustChangePassword: json['must_change_password'] ?? false,
      hasMpin: json['has_mpin'] ?? false,
      passwordExpired: json['password_expired'] ?? false,
      mpinExpired: json['mpin_expired'] ?? false,
      defaultCurrency: json['default_currency'] ?? 'USD',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'full_name': fullName,
      'role': role,
      'must_change_password': mustChangePassword,
      'has_mpin': hasMpin,
      'password_expired': passwordExpired,
      'mpin_expired': mpinExpired,
      'default_currency': defaultCurrency,
    };
  }
}

class Tokens {
  final String refresh;
  final String access;

  Tokens({
    required this.refresh,
    required this.access,
  });

  factory Tokens.fromJson(Map<String, dynamic> json) {
    return Tokens(
      refresh: json['refresh'] ?? '',
      access: json['access'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'refresh': refresh,
      'access': access,
    };
  }
}

class CurrencyRates {
  final String base;
  final String date;
  final List<CurrencyRate> rates;

  CurrencyRates({
    required this.base,
    required this.date,
    required this.rates,
  });

  factory CurrencyRates.fromJson(Map<String, dynamic> json) {
    final ratesList = json['rates'] as List? ?? [];
    return CurrencyRates(
      base: json['base'] ?? 'USD',
      date: json['date'] ?? '',
      rates: ratesList.map((e) => CurrencyRate.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'base': base,
      'date': date,
      'rates': rates.map((e) => e.toJson()).toList(),
    };
  }

  CurrencyRate? getRateByCode(String code) {
    try {
      return rates.firstWhere((rate) => rate.currencyCode == code);
    } catch (e) {
      return null;
    }
  }

  List<CurrencyRate> getSupportedCurrencies() {
    return rates;
  }
}

class CurrencyRate {
  final String countryName;
  final String currencyCode;
  final String currencyName;
  final String symbol;
  final double rate;

  CurrencyRate({
    required this.countryName,
    required this.currencyCode,
    required this.currencyName,
    required this.symbol,
    required this.rate,
  });

  factory CurrencyRate.fromJson(Map<String, dynamic> json) {
    return CurrencyRate(
      countryName: json['country_name'] ?? '',
      currencyCode: json['currency_code'] ?? '',
      currencyName: json['currency_name'] ?? '',
      symbol: json['symbol'] ?? '',
      rate: (json['rate'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'country_name': countryName,
      'currency_code': currencyCode,
      'currency_name': currencyName,
      'symbol': symbol,
      'rate': rate,
    };
  }
}