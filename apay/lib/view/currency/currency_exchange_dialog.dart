// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:developer' as developer;

// class CurrencyExchangeDialog extends StatefulWidget {
//   final String title;
//   final double walletBalance;
//   final Function(double, String, String) onBalanceUpdated;

//   const CurrencyExchangeDialog({
//     super.key,
//     this.title = "Currency Exchange",
//     required this.walletBalance,
//     required this.onBalanceUpdated,
//   });

//   @override
//   State<CurrencyExchangeDialog> createState() => _CurrencyExchangeDialogState();
// }

// class _CurrencyExchangeDialogState extends State<CurrencyExchangeDialog> {
//   String _selectedCurrency = "USD";
//   bool _isLoading = false;
//   String? _error;
//   bool _isClosing = false;

//   // Currency list for selector
//   final List<Currency> currencies = [
//     Currency(code: "USD", name: "US Dollar", symbol: "\$", flag: "🇺🇸"),
//     Currency(code: "EUR", name: "Euro", symbol: "€", flag: "🇪🇺"),
//     Currency(code: "GBP", name: "British Pound", symbol: "£", flag: "🇬🇧"),
//     Currency(code: "JPY", name: "Japanese Yen", symbol: "¥", flag: "🇯🇵"),
//     Currency(code: "INR", name: "Indian Rupee", symbol: "₹", flag: "🇮🇳"),
//     Currency(code: "NPR", name: "Nepalese Rupee", symbol: "Rs", flag: "🇳🇵"),
//     Currency(code: "CAD", name: "Canadian Dollar", symbol: "C\$", flag: "🇨🇦"),
//     Currency(
//       code: "AUD",
//       name: "Australian Dollar",
//       symbol: "A\$",
//       flag: "🇦🇺",
//     ),
//     Currency(code: "CHF", name: "Swiss Franc", symbol: "CHF", flag: "🇨🇭"),
//     Currency(code: "CNY", name: "Chinese Yuan", symbol: "¥", flag: "🇨🇳"),
//     Currency(code: "KRW", name: "South Korean Won", symbol: "₩", flag: "🇰🇷"),
//     Currency(
//       code: "SGD",
//       name: "Singapore Dollar",
//       symbol: "S\$",
//       flag: "🇸🇬",
//     ),
//     Currency(
//       code: "MYR",
//       name: "Malaysian Ringgit",
//       symbol: "RM",
//       flag: "🇲🇾",
//     ),
//     Currency(
//       code: "IDR",
//       name: "Indonesian Rupiah",
//       symbol: "Rp",
//       flag: "🇮🇩",
//     ),
//     Currency(code: "PHP", name: "Philippine Peso", symbol: "₱", flag: "🇵🇭"),
//     Currency(code: "VND", name: "Vietnamese Dong", symbol: "₫", flag: "🇻🇳"),
//     Currency(code: "THB", name: "Thai Baht", symbol: "฿", flag: "🇹🇭"),
//     Currency(code: "AED", name: "UAE Dirham", symbol: "د.إ", flag: "🇦🇪"),
//     Currency(code: "SAR", name: "Saudi Riyal", symbol: "﷼", flag: "🇸🇦"),
//     Currency(code: "TRY", name: "Turkish Lira", symbol: "₺", flag: "🇹🇷"),
//     Currency(code: "RUB", name: "Russian Ruble", symbol: "₽", flag: "🇷🇺"),
//     Currency(code: "BRL", name: "Brazilian Real", symbol: "R\$", flag: "🇧🇷"),
//     Currency(code: "MXN", name: "Mexican Peso", symbol: "\$", flag: "🇲🇽"),
//     Currency(
//       code: "ZAR",
//       name: "South African Rand",
//       symbol: "R",
//       flag: "🇿🇦",
//     ),
//     Currency(code: "NGN", name: "Nigerian Naira", symbol: "₦", flag: "🇳🇬"),
//     Currency(code: "PKR", name: "Pakistani Rupee", symbol: "₨", flag: "🇵🇰"),
//     Currency(code: "BDT", name: "Bangladeshi Taka", symbol: "৳", flag: "🇧🇩"),
//     Currency(code: "LKR", name: "Sri Lankan Rupee", symbol: "Rs", flag: "🇱🇰"),
//   ];

//   Future<String?> getToken() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       return prefs.getString('token');
//     } catch (e) {
//       print('Error getting token: $e');
//       return null;
//     }
//   }

//   Future<void> _convertAndClose(Currency currency) async {
//     // Prevent multiple calls
//     if (_isClosing) {
//       developer.log(
//         'Conversion aborted: Dialog is already closing.',
//         name: '_convertAndClose',
//       );
//       return;
//     }

//     // If USD is selected, reset to original balance and close
//     if (currency.code == "USD") {
//       developer.log(
//         'USD selected. Resetting to original balance and closing dialog.',
//         name: '_convertAndClose',
//       );
//       widget.onBalanceUpdated(widget.walletBalance, 'USD', '\$');
//       _closeDialog();
//       return;
//     }

//     if (widget.walletBalance <= 0) {
//       developer.log(
//         'Conversion failed: Wallet balance is zero (${widget.walletBalance}).',
//         name: '_convertAndClose',
//       );
//       setState(() {
//         _error = 'Wallet balance is zero. Please add funds first.';
//       });
//       return;
//     }

//     // Set loading state
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });

//     try {
//       developer.log('Fetching auth token...', name: '_convertAndClose');
//       final token = await getToken();
//       if (token == null) {
//         developer.log(
//           'Conversion failed: Authentication token is null.',
//           name: '_convertAndClose',
//         );
//         setState(() {
//           _error = 'Authentication failed. Please login again.';
//           _isLoading = false;
//         });
//         return;
//       }

//       final dio = Dio();
//       developer.log(
//         'Sending API request to convert USD to ${currency.code} for amount: ${widget.walletBalance}',
//         name: '_convertAndClose',
//       );

//       final response = await dio.post(
//         'https://api.amejpays.com/v1/currency/convert',
//         data: {
//           'from_currency': 'USD',
//           'to_currency': currency.code,
//           'amount': widget.walletBalance.toString(),
//         },
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Content-Type': 'application/json',
//           },
//           sendTimeout: const Duration(seconds: 15),
//           receiveTimeout: const Duration(seconds: 15),
//         ),
//       );

//       developer.log(
//         'API Response received. Status Code: ${response.statusCode}',
//         name: '_convertAndClose',
//       );

//       if (response.statusCode == 200) {
//         final result = response.data;
//         final convertedAmount = double.parse(result['final_amount'].toString());
//         final toCurrency = result['to_currency'];
//         final symbol = _getCurrencySymbol(toCurrency);

//         developer.log(
//           'Conversion SUCCESS. Converted Amount: $convertedAmount $toCurrency ($symbol)',
//           name: '_convertAndClose',
//         );

//         // Update the balance with converted amount
//         widget.onBalanceUpdated(convertedAmount, toCurrency, symbol);

//         // Close the dialog immediately after successful conversion
//         _closeDialog();
//       } else {
//         developer.log(
//           'Conversion failed: Server returned Status ${response.statusCode}. Response Data: ${response.data}',
//           name: '_convertAndClose',
//         );
//         setState(() {
//           _error = 'Failed to convert currency. Please try again.';
//           _isLoading = false;
//         });
//       }
//     } catch (e, stackTrace) {
//       developer.log(
//         'Unexpected error in _convertAndClose',
//         name: '_convertAndClose',
//         error: e,
//         stackTrace: stackTrace,
//       );
//       setState(() {
//         _error = 'An unexpected error occurred. Please try again.';
//         _isLoading = false;
//       });
//     }
//   }

//   void _closeDialog() {
//     if (!_isClosing && mounted) {
//       _isClosing = true;
//       // Use WidgetsBinding to ensure the dialog closes after the frame
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           Navigator.of(context, rootNavigator: true).pop();
//         }
//       });
//     }
//   }

//   String _getCurrencySymbol(String code) {
//     final currency = currencies.firstWhere(
//       (c) => c.code == code,
//       orElse: () => currencies.first,
//     );
//     return currency.symbol;
//   }

//   void _showCurrencySelector() {
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (BuildContext context) {
//         return CurrencySelectorDialog(
//           currencies: currencies,
//           selectedCurrency: _selectedCurrency,
//           title: "Select Currency test",
//           onCurrencySelected: (Currency currency) {
//             setState(() {
//               _selectedCurrency = currency.code;
//             });
//             // Close the currency selector dialog first
//             Navigator.pop(context);
//             // Then convert and close the main dialog
//             _convertAndClose(currency);
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//       child: Container(
//         width: MediaQuery.of(context).size.width * 0.9,
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Header
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   widget.title,
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xff1E293B),
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: _closeDialog,
//                   icon: const Icon(Icons.close),
//                   padding: EdgeInsets.zero,
//                   constraints: const BoxConstraints(),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // To Currency (Selectable)
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 GestureDetector(
//                   onTap: _showCurrencySelector,
//                   child: Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade50,
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
//                     ),
//                     child: Row(
//                       children: [
//                         Text(
//                           _getCurrencyFlag(_selectedCurrency),
//                           style: const TextStyle(fontSize: 28),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 _selectedCurrency,
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16,
//                                   color: Color(0xff1E293B),
//                                 ),
//                               ),
//                               Text(
//                                 _getCurrencyName(_selectedCurrency),
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   color: Colors.grey.shade600,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//  Icon(
//                           Icons.arrow_drop_down,
//                           size: 28,
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//  SizedBox(height: 20),

//             // Loading Indicator
//             if (_isLoading)
//  Center(
//                 child: Padding(
//                   padding: EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//                       CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
//                       SizedBox(height: 8),
//                       Text(
//                         'Converting...',
//                         style: TextStyle(
//                           color: Theme.of(context).colorScheme.primary,
//                           fontSize: 14,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//             // Error Message
//             if (_error != null && !_isLoading)
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.red.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.red.shade200),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.error_outline, color: Colors.red.shade700),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: Text(
//                         _error!,
//                         style: TextStyle(color: Colors.red.shade700),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _getCurrencyFlag(String code) {
//     final currency = currencies.firstWhere(
//       (c) => c.code == code,
//       orElse: () => currencies.first,
//     );
//     return currency.flag;
//   }

//   String _getCurrencyName(String code) {
//     final currency = currencies.firstWhere(
//       (c) => c.code == code,
//       orElse: () => currencies.first,
//     );
//     return currency.name;
//   }
// }

// class Currency {
//   final String code;
//   final String name;
//   final String symbol;
//   final String flag;

//   Currency({
//     required this.code,
//     required this.name,
//     required this.symbol,
//     required this.flag,
//   });
// }

// // Currency Selector Dialog
// class CurrencySelectorDialog extends StatefulWidget {
//   final List<Currency> currencies;
//   final String selectedCurrency;
//   final String title;
//   final Function(Currency) onCurrencySelected;

//   const CurrencySelectorDialog({
//     super.key,
//     required this.currencies,
//     required this.selectedCurrency,
//     required this.title,
//     required this.onCurrencySelected,
//   });

//   @override
//   State<CurrencySelectorDialog> createState() => _CurrencySelectorDialogState();
// }

// class _CurrencySelectorDialogState extends State<CurrencySelectorDialog> {
//   String searchQuery = "";
//   List<Currency> filteredCurrencies = [];

//   @override
//   void initState() {
//     super.initState();
//     filteredCurrencies = widget.currencies;
//   }

//   void _filterCurrencies(String query) {
//     setState(() {
//       searchQuery = query;
//       if (query.isEmpty) {
//         filteredCurrencies = widget.currencies;
//       } else {
//         filteredCurrencies = widget.currencies.where((currency) {
//           return currency.code.toLowerCase().contains(query.toLowerCase()) ||
//               currency.name.toLowerCase().contains(query.toLowerCase());
//         }).toList();
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//       child: Container(
//         width: MediaQuery.of(context).size.width * 0.9,
//         height: MediaQuery.of(context).size.height * 0.7,
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   widget.title,
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xff1E293B),
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () => Navigator.pop(context),
//  icon: Icon(Icons.close),
//                   padding: EdgeInsets.zero,
//  constraints: BoxConstraints(),
//                 ),
//               ],
//             ),
//  SizedBox(height: 16),
//             Container(
//               decoration: BoxDecoration(
//  color: Theme.of(context).colorScheme.surfaceVariant,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: TextField(
//                 onChanged: _filterCurrencies,
//                 decoration: const InputDecoration(
//                   hintText: "Search currency...",
//                   prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(vertical: 14),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Expanded(
//               child: filteredCurrencies.isEmpty
//                   ? Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.currency_exchange,
//                             size: 48,
//                             color: Colors.grey.shade400,
//                           ),
//                           const SizedBox(height: 12),
//                           Text(
//                             "No currencies found",
//                             style: TextStyle(color: Colors.grey.shade600),
//                           ),
//                         ],
//                       ),
//                     )
//                   : ListView.builder(
//                       itemCount: filteredCurrencies.length,
//                       itemBuilder: (context, index) {
//                         final currency = filteredCurrencies[index];
//                         final isSelected =
//                             currency.code == widget.selectedCurrency;

//                         return GestureDetector(
//                           onTap: () => widget.onCurrencySelected(currency),
//                           child: Container(
//                             margin: const EdgeInsets.only(bottom: 8),
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 12,
//                             ),
//                             decoration: BoxDecoration(
//                               color: isSelected
//  ? Theme.of(context).colorScheme.primary.withOpacity(0.08)
//                                   : Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                 color: isSelected
//  ? Theme.of(context).colorScheme.primary
//                                     : Theme.of(context).colorScheme.outlineVariant,
//                                 width: 1.5,
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   width: 40,
//                                   child: Text(
//                                     currency.flag,
//                                     style: const TextStyle(fontSize: 24),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         currency.code,
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 16,
//                                           color: isSelected
//  ? Theme.of(context).colorScheme.primary
//                                               : const Color(0xff1E293B),
//                                         ),
//                                       ),
//                                       Text(
//                                         currency.name,
//                                         style: TextStyle(
//                                           fontSize: 12,
//                                           color: Colors.grey.shade600,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Text(
//                                   currency.symbol,
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 14,
//                                     color: isSelected
//  ? Theme.of(context).colorScheme.primary
//  : Color(0xff1E293B),
//                                   ),
//                                 ),
//                                 if (isSelected)
//  Padding(
//                                     padding: EdgeInsets.only(left: 8),
//                                     child: Icon(
//                                       Icons.check_circle,
//                                       color: Theme.of(context).colorScheme.primary,
//                                       size: 20,
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


















// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:developer' as developer;

// class CurrencyExchangeDialog extends StatefulWidget {
//   final String title;
//   final double walletBalance;
//   final Function(double, String, String) onBalanceUpdated;

//   const CurrencyExchangeDialog({
//     super.key,
//     this.title = "Currency Exchange",
//     required this.walletBalance,
//     required this.onBalanceUpdated,
//   });

//   @override
//   State<CurrencyExchangeDialog> createState() => _CurrencyExchangeDialogState();
// }

// class _CurrencyExchangeDialogState extends State<CurrencyExchangeDialog> {
//   String _selectedCurrency = "USD";
//   bool _isLoading = false;
//   String? _error;
//   bool _isClosing = false;

//   // Currency list for selector
//   final List<Currency> currencies = [
//     Currency(code: "USD", name: "US Dollar", symbol: "\$", flag: "🇺🇸"),
//     Currency(code: "EUR", name: "Euro", symbol: "€", flag: "🇪🇺"),
//     Currency(code: "GBP", name: "British Pound", symbol: "£", flag: "🇬🇧"),
//     Currency(code: "JPY", name: "Japanese Yen", symbol: "¥", flag: "🇯🇵"),
//     Currency(code: "INR", name: "Indian Rupee", symbol: "₹", flag: "🇮🇳"),
//     Currency(code: "NPR", name: "Nepalese Rupee", symbol: "Rs", flag: "🇳🇵"),
//     Currency(code: "CAD", name: "Canadian Dollar", symbol: "C\$", flag: "🇨🇦"),
//     Currency(code: "AUD", name: "Australian Dollar", symbol: "A\$", flag: "🇦🇺"),
//     Currency(code: "CHF", name: "Swiss Franc", symbol: "CHF", flag: "🇨🇭"),
//     Currency(code: "CNY", name: "Chinese Yuan", symbol: "¥", flag: "🇨🇳"),
//     Currency(code: "KRW", name: "South Korean Won", symbol: "₩", flag: "🇰🇷"),
//     Currency(code: "SGD", name: "Singapore Dollar", symbol: "S\$", flag: "🇸🇬"),
//     Currency(code: "MYR", name: "Malaysian Ringgit", symbol: "RM", flag: "🇲🇾"),
//     Currency(code: "IDR", name: "Indonesian Rupiah", symbol: "Rp", flag: "🇮🇩"),
//     Currency(code: "PHP", name: "Philippine Peso", symbol: "₱", flag: "🇵🇭"),
//     Currency(code: "VND", name: "Vietnamese Dong", symbol: "₫", flag: "🇻🇳"),
//     Currency(code: "THB", name: "Thai Baht", symbol: "฿", flag: "🇹🇭"),
//     Currency(code: "AED", name: "UAE Dirham", symbol: "د.إ", flag: "🇦🇪"),
//     Currency(code: "SAR", name: "Saudi Riyal", symbol: "﷼", flag: "🇸🇦"),
//     Currency(code: "TRY", name: "Turkish Lira", symbol: "₺", flag: "🇹🇷"),
//     Currency(code: "RUB", name: "Russian Ruble", symbol: "₽", flag: "🇷🇺"),
//     Currency(code: "BRL", name: "Brazilian Real", symbol: "R\$", flag: "🇧🇷"),
//     Currency(code: "MXN", name: "Mexican Peso", symbol: "\$", flag: "🇲🇽"),
//     Currency(code: "ZAR", name: "South African Rand", symbol: "R", flag: "🇿🇦"),
//     Currency(code: "NGN", name: "Nigerian Naira", symbol: "₦", flag: "🇳🇬"),
//     Currency(code: "PKR", name: "Pakistani Rupee", symbol: "₨", flag: "🇵🇰"),
//     Currency(code: "BDT", name: "Bangladeshi Taka", symbol: "৳", flag: "🇧🇩"),
//     Currency(code: "LKR", name: "Sri Lankan Rupee", symbol: "Rs", flag: "🇱🇰"),
//   ];

//   Future<Map<String, dynamic>?> getAuthData() async {
//     developer.log('🔑 Attempting to retrieve auth data from SharedPreferences', 
//         name: 'getAuthData');
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       developer.log('📱 SharedPreferences instance obtained', name: 'getAuthData');
      
//       // Debug all stored keys
//       final allKeys = prefs.getKeys();
//       developer.log('🔍 All stored keys: ${allKeys.join(', ')}', 
//           name: 'getAuthData');
      
//       // Try multiple possible token keys
//       final tokenKeys = ['auth_token', 'token', 'access_token', 'bearer_token', 'jwt_token'];
//       String? token;
//       String? usedKey;
      
//       for (final key in tokenKeys) {
//         final value = prefs.getString(key);
//         if (value != null && value.isNotEmpty) {
//           token = value;
//           usedKey = key;
//           developer.log('✅ Token found under key: $usedKey', name: 'getAuthData');
//           developer.log('🔑 Token preview: ${token.substring(0, token.length > 10 ? 10 : token.length)}...', 
//               name: 'getAuthData');
//           break;
//         }
//       }
      
//       // Check login status from various keys
//       bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      
//       // If isLoggedIn is false but we have a token, consider user as logged in
//       if (token != null && !isLoggedIn) {
//         developer.log('⚠️ Token found but isLoggedIn is false. Setting isLoggedIn to true.', 
//             name: 'getAuthData');
//         isLoggedIn = true;
//         await prefs.setBool('isLoggedIn', true);
//       }
      
//       // Get user data
//       final userId = prefs.getString('user_id') ?? prefs.getString('userId');
//       final userEmail = prefs.getString('user_email') ?? prefs.getString('userEmail');
//       final userFullName = prefs.getString('user_full_name') ?? prefs.getString('userFullName');
      
//       developer.log('👤 User Authentication Status:', name: 'getAuthData');
//       developer.log('  - Token: ${token != null ? '✅ Present' : '❌ Missing'}', 
//           name: 'getAuthData');
//       developer.log('  - Token Key: ${usedKey ?? 'Not found'}', name: 'getAuthData');
//       developer.log('  - isLoggedIn: $isLoggedIn', name: 'getAuthData');
//       developer.log('  - userId: $userId', name: 'getAuthData');
//       developer.log('  - userEmail: $userEmail', name: 'getAuthData');
//       developer.log('  - userFullName: $userFullName', name: 'getAuthData');
      
//       if (token == null) {
//         developer.log('❌ No token found in SharedPreferences', name: 'getAuthData');
//         return null;
//       }
      
//       return {
//         'token': token,
//         'isLoggedIn': isLoggedIn,
//         'userId': userId,
//         'userEmail': userEmail,
//         'userFullName': userFullName,
//         'tokenKey': usedKey,
//       };
      
//     } catch (e, stackTrace) {
//       developer.log('❌ Error retrieving auth data: $e', 
//           name: 'getAuthData', error: e, stackTrace: stackTrace);
//       return null;
//     }
//   }

//   // Legacy getToken method for backward compatibility
//   Future<String?> getToken() async {
//     final authData = await getAuthData();
//     return authData?['token'];
//   }

//   Future<void> _convertAndClose(Currency currency) async {
//     developer.log('🚀 _convertAndClose called with currency: ${currency.code}', 
//         name: '_convertAndClose');
//     developer.log('📊 Current wallet balance: ${widget.walletBalance}', 
//         name: '_convertAndClose');
    
//     // Prevent multiple calls
//     if (_isClosing) {
//       developer.log('⚠️ Conversion aborted: Dialog is already closing.', 
//           name: '_convertAndClose');
//       return;
//     }

//     // If USD is selected, reset to original balance and close
//     if (currency.code == "USD") {
//       developer.log('💵 USD selected. Resetting to original balance and closing dialog.', 
//           name: '_convertAndClose');
//       widget.onBalanceUpdated(widget.walletBalance, 'USD', '\$');
//       _closeDialog();
//       return;
//     }

//     if (widget.walletBalance <= 0) {
//       developer.log('❌ Conversion failed: Wallet balance is zero (${widget.walletBalance}).', 
//           name: '_convertAndClose');
//       setState(() {
//         _error = 'Wallet balance is zero. Please add funds first.';
//       });
//       return;
//     }

//     developer.log('🔄 Starting conversion process for ${widget.walletBalance} USD → ${currency.code}', 
//         name: '_convertAndClose');

//     // Set loading state
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//     developer.log('⏳ Loading state set to true', name: '_convertAndClose');

//     try {
//       developer.log('🔑 Step 1: Fetching auth data...', name: '_convertAndClose');
//       final authData = await getAuthData();
      
//       if (authData == null || authData['token'] == null) {
//         developer.log('❌ Conversion failed: Authentication token is null.', 
//             name: '_convertAndClose');
//         setState(() {
//           _error = 'Authentication failed. Please login again.';
//           _isLoading = false;
//         });
//         return;
//       }
      
//       final token = authData['token'] as String;
//       final isLoggedIn = authData['isLoggedIn'] as bool? ?? false;
      
//       if (!isLoggedIn) {
//         developer.log('❌ Conversion failed: User is not logged in.', 
//             name: '_convertAndClose');
//         setState(() {
//           _error = 'Please login to convert currency.';
//           _isLoading = false;
//         });
//         return;
//       }

//       developer.log('✅ Auth data retrieved successfully', name: '_convertAndClose');
//       developer.log('🔑 Token found under key: ${authData['tokenKey']}', 
//           name: '_convertAndClose');

//       final dio = Dio();
//       final apiUrl = 'https://api.amejpays.com/v1/currency/convert';
      
//       developer.log('🌐 Step 2: Preparing API request to: $apiUrl', 
//           name: '_convertAndClose');
//       developer.log('📤 Request payload:', name: '_convertAndClose');
//       developer.log('  - from_currency: USD', name: '_convertAndClose');
//       developer.log('  - to_currency: ${currency.code}', name: '_convertAndClose');
//       developer.log('  - amount: ${widget.walletBalance}', name: '_convertAndClose');

//       final response = await dio.post(
//         apiUrl,
//         data: {
//           'from_currency': 'USD',
//           'to_currency': currency.code,
//           'amount': widget.walletBalance.toString(),
//         },
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Content-Type': 'application/json',
//           },
//           sendTimeout: const Duration(seconds: 15),
//           receiveTimeout: const Duration(seconds: 15),
//         ),
//       );

//       developer.log('📥 Step 3: API Response received.', name: '_convertAndClose');
//       developer.log('  - Status Code: ${response.statusCode}', name: '_convertAndClose');
//       developer.log('  - Response Data: ${response.data}', name: '_convertAndClose');

//       if (response.statusCode == 200) {
//         final result = response.data;
//         final convertedAmount = double.parse(result['final_amount'].toString());
//         final toCurrency = result['to_currency'];
//         final symbol = _getCurrencySymbol(toCurrency);

//         developer.log('✅ Step 4: Conversion SUCCESS!', name: '_convertAndClose');
//         developer.log('  - Original Amount: ${widget.walletBalance} USD', 
//             name: '_convertAndClose');
//         developer.log('  - Converted Amount: $convertedAmount $toCurrency', 
//             name: '_convertAndClose');
//         developer.log('  - Symbol: $symbol', name: '_convertAndClose');

//         // Update the balance with converted amount
//         widget.onBalanceUpdated(convertedAmount, toCurrency, symbol);
//         developer.log('✅ Balance updated successfully', name: '_convertAndClose');

//         // Close the dialog
//         _closeDialog();
//       } else {
//         developer.log('❌ Conversion failed: Server returned Status ${response.statusCode}.', 
//             name: '_convertAndClose');
//         developer.log('  - Response Data: ${response.data}', name: '_convertAndClose');
//         setState(() {
//           _error = 'Failed to convert currency. Please try again.';
//           _isLoading = false;
//         });
//       }
//     } catch (e, stackTrace) {
//       developer.log('💥 Unexpected error in _convertAndClose', 
//           name: '_convertAndClose');
//       developer.log('  - Error: $e', name: '_convertAndClose');
//       developer.log('  - Stack Trace: $stackTrace', name: '_convertAndClose');
//       setState(() {
//         _error = 'An unexpected error occurred. Please try again.';
//         _isLoading = false;
//       });
//     }
//   }

//   void _closeDialog() {
//     developer.log('🚪 _closeDialog called. IsClosing: $_isClosing, Mounted: $mounted', 
//         name: '_closeDialog');
    
//     if (!_isClosing && mounted) {
//       developer.log('✅ Dialog will be closed', name: '_closeDialog');
//       _isClosing = true;
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           developer.log('✅ Closing dialog via Navigator.pop()', name: '_closeDialog');
//           Navigator.of(context, rootNavigator: true).pop();
//         } else {
//           developer.log('⚠️ Widget not mounted when trying to close dialog', 
//               name: '_closeDialog');
//         }
//       });
//     }
//   }

//   String _getCurrencySymbol(String code) {
//     final currency = currencies.firstWhere(
//       (c) => c.code == code,
//       orElse: () => currencies.first,
//     );
//     return currency.symbol;
//   }

//   void _showCurrencySelector() {
//     developer.log('🔄 Opening currency selector dialog', name: '_showCurrencySelector');
//     developer.log('  - Current selected: $_selectedCurrency', name: '_showCurrencySelector');
    
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (BuildContext context) {
//         return CurrencySelectorDialog(
//           currencies: currencies,
//           selectedCurrency: _selectedCurrency,
//           title: "Select Currency",
//           onCurrencySelected: (Currency currency) {
//             developer.log('📱 Currency selected: ${currency.code}', 
//                 name: '_showCurrencySelector.onCurrencySelected');
//             setState(() {
//               _selectedCurrency = currency.code;
//             });
//             Navigator.pop(context);
//             _convertAndClose(currency);
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     developer.log('🏗️ Building CurrencyExchangeDialog UI', name: 'build');
//     developer.log('  - Selected Currency: $_selectedCurrency', name: 'build');
//     developer.log('  - Wallet Balance: ${widget.walletBalance}', name: 'build');
//     developer.log('  - Is Loading: $_isLoading', name: 'build');
//     developer.log('  - Error: ${_error ?? 'None'}', name: 'build');
    
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//       child: Container(
//         width: MediaQuery.of(context).size.width * 0.9,
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Header
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   widget.title,
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xff1E293B),
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: _closeDialog,
//                   icon: const Icon(Icons.close),
//                   padding: EdgeInsets.zero,
//                   constraints: const BoxConstraints(),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // To Currency (Selectable)
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 GestureDetector(
//                   onTap: _showCurrencySelector,
//                   child: Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade50,
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
//                     ),
//                     child: Row(
//                       children: [
//                         Text(
//                           _getCurrencyFlag(_selectedCurrency),
//                           style: const TextStyle(fontSize: 28),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 _selectedCurrency,
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16,
//                                   color: Color(0xff1E293B),
//                                 ),
//                               ),
//                               Text(
//                                 _getCurrencyName(_selectedCurrency),
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   color: Colors.grey.shade600,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         Icon(
//                           Icons.arrow_drop_down,
//                           size: 28,
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // Loading Indicator
//             if (_isLoading)
//               Center(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//                       CircularProgressIndicator(
//                         color: Theme.of(context).colorScheme.primary,
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Converting...',
//                         style: TextStyle(
//                           color: Theme.of(context).colorScheme.primary,
//                           fontSize: 14,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//             // Error Message
//             if (_error != null && !_isLoading)
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.red.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.red.shade200),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.error_outline, color: Colors.red.shade700),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: Text(
//                         _error!,
//                         style: TextStyle(color: Colors.red.shade700),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
            
//             // Add a debug note in the UI (only in debug mode)
//             if (_error != null && _error!.contains('Authentication'))
//               Padding(
//                 padding: const EdgeInsets.only(top: 12.0),
//                 child: Text(
//                   '💡 Please ensure you are logged in',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey.shade600,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _getCurrencyFlag(String code) {
//     final currency = currencies.firstWhere(
//       (c) => c.code == code,
//       orElse: () => currencies.first,
//     );
//     return currency.flag;
//   }

//   String _getCurrencyName(String code) {
//     final currency = currencies.firstWhere(
//       (c) => c.code == code,
//       orElse: () => currencies.first,
//     );
//     return currency.name;
//   }
// }

// class Currency {
//   final String code;
//   final String name;
//   final String symbol;
//   final String flag;

//   Currency({
//     required this.code,
//     required this.name,
//     required this.symbol,
//     required this.flag,
//   });
// }

// // Currency Selector Dialog
// class CurrencySelectorDialog extends StatefulWidget {
//   final List<Currency> currencies;
//   final String selectedCurrency;
//   final String title;
//   final Function(Currency) onCurrencySelected;

//   const CurrencySelectorDialog({
//     super.key,
//     required this.currencies,
//     required this.selectedCurrency,
//     required this.title,
//     required this.onCurrencySelected,
//   });

//   @override
//   State<CurrencySelectorDialog> createState() => _CurrencySelectorDialogState();
// }

// class _CurrencySelectorDialogState extends State<CurrencySelectorDialog> {
//   String searchQuery = "";
//   List<Currency> filteredCurrencies = [];

//   @override
//   void initState() {
//     super.initState();
//     developer.log('🔍 CurrencySelectorDialog initialized', name: 'CurrencySelectorDialog.initState');
//     developer.log('  - Selected currency: ${widget.selectedCurrency}', 
//         name: 'CurrencySelectorDialog.initState');
//     filteredCurrencies = widget.currencies;
//     developer.log('  - Total currencies: ${filteredCurrencies.length}', 
//         name: 'CurrencySelectorDialog.initState');
//   }

//   void _filterCurrencies(String query) {
//     developer.log('🔍 Filtering currencies with query: "$query"', 
//         name: '_filterCurrencies');
//     setState(() {
//       searchQuery = query;
//       if (query.isEmpty) {
//         filteredCurrencies = widget.currencies;
//         developer.log('  - Query empty, showing all ${filteredCurrencies.length} currencies', 
//             name: '_filterCurrencies');
//       } else {
//         filteredCurrencies = widget.currencies.where((currency) {
//           final matches = currency.code.toLowerCase().contains(query.toLowerCase()) ||
//               currency.name.toLowerCase().contains(query.toLowerCase());
//           if (matches) {
//             developer.log('  - ✅ Match found: ${currency.code} - ${currency.name}', 
//                 name: '_filterCurrencies');
//           }
//           return matches;
//         }).toList();
//         developer.log('  - Found ${filteredCurrencies.length} matching currencies', 
//             name: '_filterCurrencies');
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     developer.log('🏗️ Building CurrencySelectorDialog UI', name: 'CurrencySelectorDialog.build');
//     developer.log('  - Selected: ${widget.selectedCurrency}', name: 'CurrencySelectorDialog.build');
//     developer.log('  - Filtered count: ${filteredCurrencies.length}', 
//         name: 'CurrencySelectorDialog.build');
    
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//       child: Container(
//         width: MediaQuery.of(context).size.width * 0.9,
//         height: MediaQuery.of(context).size.height * 0.7,
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   widget.title,
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xff1E293B),
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () {
//                     developer.log('🔙 Closing currency selector dialog', 
//                         name: 'CurrencySelectorDialog.close');
//                     Navigator.pop(context);
//                   },
//                   icon: const Icon(Icons.close),
//                   padding: EdgeInsets.zero,
//                   constraints: const BoxConstraints(),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Container(
//               decoration: BoxDecoration(
//                 color: Theme.of(context).colorScheme.surfaceVariant,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: TextField(
//                 onChanged: _filterCurrencies,
//                 decoration: const InputDecoration(
//                   hintText: "Search currency...",
//                   prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(vertical: 14),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Expanded(
//               child: filteredCurrencies.isEmpty
//                   ? Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.currency_exchange,
//                             size: 48,
//                             color: Colors.grey.shade400,
//                           ),
//                           const SizedBox(height: 12),
//                           Text(
//                             "No currencies found",
//                             style: TextStyle(color: Colors.grey.shade600),
//                           ),
//                         ],
//                       ),
//                     )
//                   : ListView.builder(
//                       itemCount: filteredCurrencies.length,
//                       itemBuilder: (context, index) {
//                         final currency = filteredCurrencies[index];
//                         final isSelected =
//                             currency.code == widget.selectedCurrency;

//                         return GestureDetector(
//                           onTap: () {
//                             developer.log('👆 Currency tapped: ${currency.code}', 
//                                 name: 'CurrencySelectorDialog.onTap');
//                             developer.log('  - Is selected: $isSelected', 
//                                 name: 'CurrencySelectorDialog.onTap');
//                             widget.onCurrencySelected(currency);
//                           },
//                           child: Container(
//                             margin: const EdgeInsets.only(bottom: 8),
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 12,
//                             ),
//                             decoration: BoxDecoration(
//                               color: isSelected
//                                   ? Theme.of(context).colorScheme.primary.withOpacity(0.08)
//                                   : Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                 color: isSelected
//                                     ? Theme.of(context).colorScheme.primary
//                                     : Theme.of(context).colorScheme.outlineVariant,
//                                 width: 1.5,
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   width: 40,
//                                   child: Text(
//                                     currency.flag,
//                                     style: const TextStyle(fontSize: 24),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         currency.code,
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 16,
//                                           color: isSelected
//                                               ? Theme.of(context).colorScheme.primary
//                                               : const Color(0xff1E293B),
//                                         ),
//                                       ),
//                                       Text(
//                                         currency.name,
//                                         style: TextStyle(
//                                           fontSize: 12,
//                                           color: Colors.grey.shade600,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Text(
//                                   currency.symbol,
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 14,
//                                     color: isSelected
//                                         ? Theme.of(context).colorScheme.primary
//                                         : const Color(0xff1E293B),
//                                   ),
//                                 ),
//                                 if (isSelected)
//                                   Padding(
//                                     padding: const EdgeInsets.only(left: 8),
//                                     child: Icon(
//                                       Icons.check_circle,
//                                       color: Theme.of(context).colorScheme.primary,
//                                       size: 20,
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }







// lib/view/currency/currency_exchange_dialog.dart
import 'package:apay/model/auth.dart';
import 'package:flutter/material.dart';
import 'package:apay/service/shared_preference.dart';
import 'dart:developer' as developer;

class CurrencyExchangeDialog extends StatefulWidget {
  final String title;
  final double walletBalance;
  final Function(double, String, String) onBalanceUpdated;

  const CurrencyExchangeDialog({
    super.key,
    this.title = "Currency Exchange",
    required this.walletBalance,
    required this.onBalanceUpdated,
  });

  @override
  State<CurrencyExchangeDialog> createState() => _CurrencyExchangeDialogState();
}

class _CurrencyExchangeDialogState extends State<CurrencyExchangeDialog> {
  String _selectedCurrency = "USD";
  bool _isLoading = false;
  String? _error;
  bool _isClosing = false;
  
  // This will hold the server currencies
  List<CurrencyRate> _serverCurrencies = [];
  bool _isLoadingCurrencies = true;
  
  // Store the base currency and rates for conversion
  String _baseCurrency = "USD";
  Map<String, double> _exchangeRates = {};

  final PreferencesService _prefs = PreferencesService();

  @override
  void initState() {
    super.initState();
    _loadCurrenciesFromServer();
  }

  Future<void> _loadCurrenciesFromServer() async {
    developer.log('🌐 Loading currencies from server response...', name: '_loadCurrenciesFromServer');
    try {
      final loginResponse = await _prefs.getLoginResponse();
      if (loginResponse != null && loginResponse.currencyRates.rates.isNotEmpty) {
        _serverCurrencies = loginResponse.currencyRates.rates;
        _baseCurrency = loginResponse.currencyRates.base;
        
        // Build exchange rates map for quick lookup
        _exchangeRates = {};
        for (final rate in _serverCurrencies) {
          _exchangeRates[rate.currencyCode] = rate.rate;
        }
        
        // Set default selected currency to user's default currency
        _selectedCurrency = loginResponse.user.defaultCurrency;
        
        developer.log('✅ Loaded ${_serverCurrencies.length} currencies from server', 
            name: '_loadCurrenciesFromServer');
        developer.log('📍 Base currency: $_baseCurrency', 
            name: '_loadCurrenciesFromServer');
        developer.log('📍 Default currency: $_selectedCurrency', 
            name: '_loadCurrenciesFromServer');
      } else {
        developer.log('⚠️ No currencies found in server response', 
            name: '_loadCurrenciesFromServer');
        _showError('No currencies available. Please login again.');
      }
    } catch (e) {
      developer.log('❌ Error loading currencies: $e', name: '_loadCurrenciesFromServer');
      _showError('Failed to load currencies. Please try again.');
    } finally {
      setState(() {
        _isLoadingCurrencies = false;
      });
    }
  }

  void _showError(String message) {
    setState(() {
      _error = message;
    });
  }

  /// Convert amount from USD to target currency using the exchange rate from login response
  double _convertCurrency(double amountInUSD, String targetCurrency) {
    if (targetCurrency == "USD") {
      return amountInUSD;
    }
    
    final rate = _exchangeRates[targetCurrency];
    if (rate == null) {
      developer.log('❌ No exchange rate found for $targetCurrency', 
          name: '_convertCurrency');
      return amountInUSD;
    }
    
    // Convert USD to target currency: amount * rate
    final convertedAmount = amountInUSD * rate;
    developer.log('🔄 Conversion: $amountInUSD USD → $convertedAmount $targetCurrency (rate: $rate)', 
        name: '_convertCurrency');
    return convertedAmount;
  }

 // lib/view/currency/currency_exchange_dialog.dart
// Update the _convertAndClose method

Future<void> _convertAndClose(CurrencyRate currency) async {
  developer.log('🚀 _convertAndClose called with currency: ${currency.currencyCode}', 
      name: '_convertAndClose');
  developer.log('📊 Current wallet balance (USD): ${widget.walletBalance}', 
      name: '_convertAndClose');
  
  if (_isClosing) {
    developer.log('⚠️ Conversion aborted: Dialog is already closing.', 
        name: '_convertAndClose');
    return;
  }

  if (currency.currencyCode == "USD") {
    developer.log('💵 USD selected. Resetting to original balance and closing dialog.', 
        name: '_convertAndClose');
    // Pass the original USD balance back
    widget.onBalanceUpdated(widget.walletBalance, 'USD', '\$');
    _closeDialog();
    return;
  }

  if (widget.walletBalance <= 0) {
    developer.log('❌ Conversion failed: Wallet balance is zero (${widget.walletBalance}).', 
        name: '_convertAndClose');
    setState(() {
      _error = 'Wallet balance is zero. Please add funds first.';
    });
    return;
  }

  developer.log('🔄 Starting conversion process for ${widget.walletBalance} USD → ${currency.currencyCode}', 
      name: '_convertAndClose');

  setState(() {
    _isLoading = true;
    _error = null;
  });

  try {
    // Perform conversion using local exchange rates
    final convertedAmount = _convertCurrency(widget.walletBalance, currency.currencyCode);
    
    developer.log('✅ Conversion SUCCESS!', name: '_convertAndClose');
    developer.log('  - Original USD Amount: ${widget.walletBalance}', 
        name: '_convertAndClose');
    developer.log('  - Converted Amount: $convertedAmount ${currency.currencyCode}', 
        name: '_convertAndClose');
    developer.log('  - Symbol: ${currency.symbol}', name: '_convertAndClose');

    // Update the balance with converted amount
    // This will set displayBalance to converted amount but keep currentBalance as USD
    widget.onBalanceUpdated(convertedAmount, currency.currencyCode, currency.symbol);
    developer.log('✅ Balance updated successfully', name: '_convertAndClose');

    // Close the dialog
    _closeDialog();
  } catch (e, stackTrace) {
    developer.log('💥 Unexpected error in _convertAndClose', 
        name: '_convertAndClose');
    developer.log('  - Error: $e', name: '_convertAndClose');
    setState(() {
      _error = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
    });
  }
}

  void _closeDialog() {
    developer.log('🚪 _closeDialog called. IsClosing: $_isClosing, Mounted: $mounted', 
        name: '_closeDialog');
    
    if (!_isClosing && mounted) {
      developer.log('✅ Dialog will be closed', name: '_closeDialog');
      _isClosing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          developer.log('✅ Closing dialog via Navigator.pop()', name: '_closeDialog');
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          developer.log('⚠️ Widget not mounted when trying to close dialog', 
              name: '_closeDialog');
        }
      });
    }
  }

  String _getCurrencySymbol(String code) {
    final currency = _serverCurrencies.firstWhere(
      (c) => c.currencyCode == code,
      orElse: () => CurrencyRate(
        countryName: 'United States',
        currencyCode: 'USD',
        currencyName: 'US Dollar',
        symbol: '\$',
        rate: 1.0,
      ),
    );
    return currency.symbol;
  }

  String _getCurrencyFlag(String code) {
    final flagMap = {
      'USD': '🇺🇸',
      'EUR': '🇪🇺',
      'GBP': '🇬🇧',
      'JPY': '🇯🇵',
      'INR': '🇮🇳',
      'NPR': '🇳🇵',
      'CAD': '🇨🇦',
      'AUD': '🇦🇺',
      'CHF': '🇨🇭',
      'CNY': '🇨🇳',
      'KRW': '🇰🇷',
      'SGD': '🇸🇬',
      'MYR': '🇲🇾',
      'IDR': '🇮🇩',
      'AED': '🇦🇪',
      'SAR': '🇸🇦',
      'BRL': '🇧🇷',
      'MXN': '🇲🇽',
      'ZAR': '🇿🇦',
      'PKR': '🇵🇰',
      'BDT': '🇧🇩',
      'THB': '🇹🇭',
    };
    return flagMap[code] ?? '🌍';
  }

  void _showCurrencySelector() {
    developer.log('🔄 Opening currency selector dialog', name: '_showCurrencySelector');
    developer.log('  - Current selected: $_selectedCurrency', name: '_showCurrencySelector');
    developer.log('  - Available currencies: ${_serverCurrencies.length}', 
        name: '_showCurrencySelector');
    
    if (_serverCurrencies.isEmpty) {
      _showError('No currencies available. Please login again.');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return CurrencySelectorDialog(
          currencies: _serverCurrencies,
          selectedCurrency: _selectedCurrency,
          title: "Select Currency",
          onCurrencySelected: (CurrencyRate currency) {
            developer.log('📱 Currency selected: ${currency.currencyCode}', 
                name: '_showCurrencySelector.onCurrencySelected');
            setState(() {
              _selectedCurrency = currency.currencyCode;
            });
            Navigator.pop(context);
            _convertAndClose(currency);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    developer.log('🏗️ Building CurrencyExchangeDialog UI', name: 'build');
    developer.log('  - Selected Currency: $_selectedCurrency', name: 'build');
    developer.log('  - Wallet Balance: ${widget.walletBalance}', name: 'build');
    developer.log('  - Is Loading: $_isLoading', name: 'build');
    developer.log('  - Is Loading Currencies: $_isLoadingCurrencies', name: 'build');
    developer.log('  - Error: ${_error ?? 'None'}', name: 'build');
    developer.log('  - Available currencies: ${_serverCurrencies.length}', name: 'build');
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff1E293B),
                  ),
                ),
                IconButton(
                  onPressed: _closeDialog,
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Loading indicator for currencies
            if (_isLoadingCurrencies)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_serverCurrencies.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  children: [
                    Icon(Icons.warning_amber_rounded, 
                        color: Colors.orange.shade700, size: 40),
                    const SizedBox(height: 8),
                    Text(
                      'No currencies available',
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Please login again to load currencies',
                      style: TextStyle(
                        color: Colors.orange.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Show current conversion rate info
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '1 USD = ${_exchangeRates[_selectedCurrency]?.toStringAsFixed(4) ?? 'N/A'} $_selectedCurrency',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  GestureDetector(
                    onTap: _showCurrencySelector,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Text(
                            _getCurrencyFlag(_selectedCurrency),
                            style: const TextStyle(fontSize: 28),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedCurrency,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xff1E293B),
                                  ),
                                ),
                                Text(
                                  _getCurrencyName(_selectedCurrency),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            size: 28,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 20),

            // Show converted amount preview
            if (!_isLoadingCurrencies && _serverCurrencies.isNotEmpty && !_isLoading)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Converted Amount',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_getCurrencySymbol(_selectedCurrency)} ${_convertCurrency(widget.walletBalance, _selectedCurrency).toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Rate: ${_exchangeRates[_selectedCurrency]?.toStringAsFixed(4) ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Loading Indicator for conversion
            if (_isLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Converting...',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Error Message
            if (_error != null && !_isLoading)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getCurrencyName(String code) {
    final currency = _serverCurrencies.firstWhere(
      (c) => c.currencyCode == code,
      orElse: () => CurrencyRate(
        countryName: 'United States',
        currencyCode: 'USD',
        currencyName: 'US Dollar',
        symbol: '\$',
        rate: 1.0,
      ),
    );
    return currency.currencyName;
  }
}

// Currency Selector Dialog with Server Currencies
class CurrencySelectorDialog extends StatefulWidget {
  final List<CurrencyRate> currencies;
  final String selectedCurrency;
  final String title;
  final Function(CurrencyRate) onCurrencySelected;

  const CurrencySelectorDialog({
    super.key,
    required this.currencies,
    required this.selectedCurrency,
    required this.title,
    required this.onCurrencySelected,
  });

  @override
  State<CurrencySelectorDialog> createState() => _CurrencySelectorDialogState();
}

class _CurrencySelectorDialogState extends State<CurrencySelectorDialog> {
  String searchQuery = "";
  List<CurrencyRate> filteredCurrencies = [];

  @override
  void initState() {
    super.initState();
    filteredCurrencies = widget.currencies;
  }

  void _filterCurrencies(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredCurrencies = widget.currencies;
      } else {
        filteredCurrencies = widget.currencies.where((currency) {
          return currency.currencyCode.toLowerCase().contains(query.toLowerCase()) ||
              currency.currencyName.toLowerCase().contains(query.toLowerCase()) ||
              currency.countryName.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  String _getCurrencyFlag(String code) {
    final flagMap = {
      'USD': '🇺🇸',
      'EUR': '🇪🇺',
      'GBP': '🇬🇧',
      'JPY': '🇯🇵',
      'INR': '🇮🇳',
      'NPR': '🇳🇵',
      'CAD': '🇨🇦',
      'AUD': '🇦🇺',
      'CHF': '🇨🇭',
      'CNY': '🇨🇳',
      'KRW': '🇰🇷',
      'SGD': '🇸🇬',
      'MYR': '🇲🇾',
      'IDR': '🇮🇩',
      'AED': '🇦🇪',
      'SAR': '🇸🇦',
      'BRL': '🇧🇷',
      'MXN': '🇲🇽',
      'ZAR': '🇿🇦',
      'PKR': '🇵🇰',
      'BDT': '🇧🇩',
      'THB': '🇹🇭',
    };
    return flagMap[code] ?? '🌍';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff1E293B),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                onChanged: _filterCurrencies,
                decoration: const InputDecoration(
                  hintText: "Search currency...",
                  prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: filteredCurrencies.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.currency_exchange,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "No currencies found",
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredCurrencies.length,
                      itemBuilder: (context, index) {
                        final currency = filteredCurrencies[index];
                        final isSelected =
                            currency.currencyCode == widget.selectedCurrency;

                        return GestureDetector(
                          onTap: () {
                            widget.onCurrencySelected(currency);
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary.withOpacity(0.08)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.outlineVariant,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  child: Text(
                                    _getCurrencyFlag(currency.currencyCode),
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        currency.currencyCode,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: isSelected
                                              ? Theme.of(context).colorScheme.primary
                                              : const Color(0xff1E293B),
                                        ),
                                      ),
                                      Text(
                                        currency.currencyName,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      Text(
                                        currency.countryName,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey.shade400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      currency.symbol,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: isSelected
                                            ? Theme.of(context).colorScheme.primary
                                            : const Color(0xff1E293B),
                                      ),
                                    ),
                                    Text(
                                      'Rate: ${currency.rate.toStringAsFixed(4)}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                                if (isSelected)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: Icon(
                                      Icons.check_circle,
                                      color: Theme.of(context).colorScheme.primary,
                                      size: 20,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}