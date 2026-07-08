class CurrencyConversionModel {
  final String fromCurrency;
  final String toCurrency;
  final String amount;
  final String baseRate;
  final String convertedAmount;
  final String markupPercent;
  final String finalAmount;

  CurrencyConversionModel({
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.baseRate,
    required this.convertedAmount,
    required this.markupPercent,
    required this.finalAmount,
  });

  factory CurrencyConversionModel.fromJson(Map<String, dynamic> json) {
    return CurrencyConversionModel(
      fromCurrency: json['from_currency'],
      toCurrency: json['to_currency'],
      amount: json['amount'],
      baseRate: json['base_rate'],
      convertedAmount: json['converted_amount'],
      markupPercent: json['markup_percent'],
      finalAmount: json['final_amount'],
    );
  }

  double get convertedAmountDouble => double.parse(convertedAmount);
  double get finalAmountDouble => double.parse(finalAmount);
  double get baseRateDouble => double.parse(baseRate);
}



class Currency {
  final String code;
  final String name;
  final String symbol;
  final double rate;
  final String flag;

  Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.rate,
    required this.flag,
  });

  // Default currency list
  static List<Currency> get currencies => [
    Currency(code: "USD", name: "US Dollar", symbol: "\$", rate: 1.00, flag: "🇺🇸"),
    Currency(code: "EUR", name: "Euro", symbol: "€", rate: 0.92, flag: "🇪🇺"),
    Currency(code: "GBP", name: "British Pound", symbol: "£", rate: 0.79, flag: "🇬🇧"),
    Currency(code: "JPY", name: "Japanese Yen", symbol: "¥", rate: 149.50, flag: "🇯🇵"),
    Currency(code: "INR", name: "Indian Rupee", symbol: "₹", rate: 83.25, flag: "🇮🇳"),
    Currency(code: "NPR", name: "Nepalese Rupee", symbol: "Rs", rate: 133.20, flag: "🇳🇵"),
    Currency(code: "CAD", name: "Canadian Dollar", symbol: "C\$", rate: 1.36, flag: "🇨🇦"),
    Currency(code: "AUD", name: "Australian Dollar", symbol: "A\$", rate: 1.52, flag: "🇦🇺"),
    Currency(code: "CHF", name: "Swiss Franc", symbol: "CHF", rate: 0.89, flag: "🇨🇭"),
    Currency(code: "CNY", name: "Chinese Yuan", symbol: "¥", rate: 7.19, flag: "🇨🇳"),
    Currency(code: "KRW", name: "South Korean Won", symbol: "₩", rate: 1335.00, flag: "🇰🇷"),
    Currency(code: "SGD", name: "Singapore Dollar", symbol: "S\$", rate: 1.34, flag: "🇸🇬"),
    Currency(code: "MYR", name: "Malaysian Ringgit", symbol: "RM", rate: 4.72, flag: "🇲🇾"),
    Currency(code: "IDR", name: "Indonesian Rupiah", symbol: "Rp", rate: 15650.00, flag: "🇮🇩"),
    Currency(code: "PHP", name: "Philippine Peso", symbol: "₱", rate: 56.20, flag: "🇵🇭"),
    Currency(code: "VND", name: "Vietnamese Dong", symbol: "₫", rate: 24600.00, flag: "🇻🇳"),
    Currency(code: "THB", name: "Thai Baht", symbol: "฿", rate: 35.80, flag: "🇹🇭"),
    Currency(code: "AED", name: "UAE Dirham", symbol: "د.إ", rate: 3.67, flag: "🇦🇪"),
    Currency(code: "SAR", name: "Saudi Riyal", symbol: "﷼", rate: 3.75, flag: "🇸🇦"),
    Currency(code: "TRY", name: "Turkish Lira", symbol: "₺", rate: 30.20, flag: "🇹🇷"),
    Currency(code: "RUB", name: "Russian Ruble", symbol: "₽", rate: 91.50, flag: "🇷🇺"),
    Currency(code: "BRL", name: "Brazilian Real", symbol: "R\$", rate: 5.05, flag: "🇧🇷"),
    Currency(code: "MXN", name: "Mexican Peso", symbol: "\$", rate: 17.15, flag: "🇲🇽"),
    Currency(code: "ZAR", name: "South African Rand", symbol: "R", rate: 18.80, flag: "🇿🇦"),
    Currency(code: "NGN", name: "Nigerian Naira", symbol: "₦", rate: 1510.00, flag: "🇳🇬"),
    Currency(code: "PKR", name: "Pakistani Rupee", symbol: "₨", rate: 279.50, flag: "🇵🇰"),
    Currency(code: "BDT", name: "Bangladeshi Taka", symbol: "৳", rate: 109.80, flag: "🇧🇩"),
    Currency(code: "LKR", name: "Sri Lankan Rupee", symbol: "Rs", rate: 322.00, flag: "🇱🇰"),
  ];

  // Get currency by code
  static Currency? getByCode(String code) {
    try {
      return currencies.firstWhere((c) => c.code == code);
    } catch (_) {
      return null;
    }
  }

  // Get currency flag
  static String getFlag(String code) {
    final currency = getByCode(code);
    return currency?.flag ?? "🌍";
  }
}



class ConversionResponse {
  final String fromCurrency;
  final String toCurrency;
  final String amount;
  final String baseRate;
  final String convertedAmount;
  final String markupPercent;
  final String finalAmount;

  ConversionResponse({
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.baseRate,
    required this.convertedAmount,
    required this.markupPercent,
    required this.finalAmount,
  });

  factory ConversionResponse.fromJson(Map<String, dynamic> json) {
    return ConversionResponse(
      fromCurrency: json['from_currency'] ?? '',
      toCurrency: json['to_currency'] ?? '',
      amount: json['amount'] ?? '0',
      baseRate: json['base_rate'] ?? '0',
      convertedAmount: json['converted_amount'] ?? '0',
      markupPercent: json['markup_percent'] ?? '0',
      finalAmount: json['final_amount'] ?? '0',
    );
  }

  double get convertedAmountDouble => double.tryParse(convertedAmount) ?? 0;
  double get finalAmountDouble => double.tryParse(finalAmount) ?? 0;
  double get baseRateDouble => double.tryParse(baseRate) ?? 0;
}




