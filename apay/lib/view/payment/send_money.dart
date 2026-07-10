
// // send_money.dart
// import 'package:apay/model/currency_conversion_model.dart';
// import 'package:apay/provider/balance_provider.dart';
// import 'package:apay/service/api_service.dart';
// import 'package:apay/view/home_screen.dart';
// import 'package:apay/view/payment/review_payment.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class SendMoneyScreen extends StatefulWidget {
//   final String? recipientEmail;

//  SendMoneyScreen({super.key, this.recipientEmail});

//   @override
//   State<SendMoneyScreen> createState() => _SendMoneyScreenState();
// }


// class _SendMoneyScreenState extends State<SendMoneyScreen> {
//   final TextEditingController _amountController = TextEditingController();
//   final TextEditingController _recipientController = TextEditingController();
//   final TextEditingController _noteController = TextEditingController();
//   final TextEditingController _currencySearchController =
//       TextEditingController();
//   final _formKey = GlobalKey<FormState>();

//   Currency _selectedCurrency = Currency(
//     code: 'USD',
//     symbol: '\$',
//     flag: '🇺🇸',
//     rate: 1.0,
//     name: 'US Dollar',
//   );

//   double _amount = 0.00;
//   bool _isLoading = false;
//   Map<String, dynamic>? _conversionResult;
//   String? _recipientError;
//   bool _isInitialized = false;

//   final List<Currency> _currencies = [
//     Currency(
//       code: 'USD',
//       symbol: '\$',
//       flag: '🇺🇸',
//       rate: 1.0,
//       name: 'US Dollar',
//     ),
//     Currency(
//       code: 'GBP',
//       symbol: '£',
//       flag: '🇬🇧',
//       rate: 0.79,
//       name: 'British Pound',
//     ),
//     Currency(code: 'EUR', symbol: '€', flag: '🇪🇺', rate: 0.92, name: 'Euro'),
//     Currency(
//       code: 'JPY',
//       symbol: '¥',
//       flag: '🇯🇵',
//       rate: 148.50,
//       name: 'Japanese Yen',
//     ),
//     Currency(
//       code: 'CAD',
//       symbol: 'C\$',
//       flag: '🇨🇦',
//       rate: 1.35,
//       name: 'Canadian Dollar',
//     ),
//     Currency(
//       code: 'AUD',
//       symbol: 'A\$',
//       flag: '🇦🇺',
//       rate: 1.52,
//       name: 'Australian Dollar',
//     ),
//     Currency(
//       code: 'CHF',
//       symbol: 'Fr',
//       flag: '🇨🇭',
//       rate: 0.89,
//       name: 'Swiss Franc',
//     ),
//     Currency(
//       code: 'CNY',
//       symbol: '¥',
//       flag: '🇨🇳',
//       rate: 7.12,
//       name: 'Chinese Yuan',
//     ),
//     Currency(
//       code: 'INR',
//       symbol: '₹',
//       flag: '🇮🇳',
//       rate: 83.50,
//       name: 'Indian Rupee',
//     ),
//     Currency(
//       code: 'NPR',
//       symbol: 'रू',
//       flag: '🇳🇵',
//       rate: 1.60,
//       name: 'Nepalese Rupee',
//     ),
//   ];

//   List<Currency> _filteredCurrencies = [];

//   @override
//   void initState() {
//     super.initState();
//     _amountController.text = _amount.toStringAsFixed(2);
//     _filteredCurrencies = _currencies;

//     // Listen to BalanceProvider so the "Available Balance" updates
//     // whenever Home refreshes the user's balance from the API.
//     BalanceProvider().addListener(_onBalanceChanged);

//     // Use WidgetsBinding to ensure the widget is fully built
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (widget.recipientEmail != null && widget.recipientEmail!.isNotEmpty) {
//         _recipientController.text = widget.recipientEmail!;
//         _validateAndShowRecipientInfo(widget.recipientEmail!);
//       }
//       setState(() {
//         _isInitialized = true;
//       });
//     });
//   }

//   void _onBalanceChanged() {
//     if (mounted) setState(() {});
//   }

//   @override
//   void dispose() {
//     BalanceProvider().removeListener(_onBalanceChanged);
//     _amountController.dispose();
//     _recipientController.dispose();
//     _noteController.dispose();
//     _currencySearchController.dispose();
//     super.dispose();
//   }

//   void _validateAndShowRecipientInfo(String recipient) {
//     bool isEmail = RegExp(
//       r'^[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//     ).hasMatch(recipient);

//     if (isEmail) {
//       String baseEmail = recipient.split('+').first;
//       String name = baseEmail.split('@').first;
//       name = name[0].toUpperCase() + name.substring(1);

//       // Show SnackBar only after widget is built
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Recipient set to: $name'),
//               backgroundColor: Colors.green,
//               duration: const Duration(seconds: 2),
//             ),
//           );
//         }
//       });
//     }
//   }

//   String _encodeEmailForApi(String email) {
//     return Uri.encodeComponent(email);
//   }

//   Future<void> _convertCurrency(
//     String fromCurrency,
//     String toCurrency,
//     String amount,
//   ) async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final apiService = ApiService();
//       final result = await apiService.convertCurrency(
//         fromCurrency: fromCurrency,
//         toCurrency: toCurrency,
//         amount: amount,
//       );

//       setState(() {
//         _conversionResult = {
//           'from_currency': result.fromCurrency,
//           'to_currency': result.toCurrency,
//           'amount': result.amount,
//           'base_rate': result.baseRate.toString(),
//           'converted_amount': result.convertedAmount.toString(),
//           'markup_percent': result.markupPercent.toString(),
//           'final_amount': result.finalAmount.toString(),
//         };
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });

//       // Fallback to local conversion
//       _conversionResult = {
//         'from_currency': 'USD',
//         'to_currency': toCurrency,
//         'amount': amount,
//         'base_rate': _selectedCurrency.rate.toString(),
//         'converted_amount': (_amount * _selectedCurrency.rate).toString(),
//         'markup_percent': '0.00',
//         'final_amount': (_amount * _selectedCurrency.rate).toString(),
//       };
//     }
//   }

//   Future<bool> _checkUserRegistered(String email) async {
//     try {
//       final apiService = ApiService();
//       final result = await apiService.getRecipient(email);
//       return result != null && result.isNotEmpty;
//     } catch (e) {
//       print('Error checking user: $e');
//       return false;
//     }
//   }

//   double getConvertedAmount() {
//     if (_conversionResult != null) {
//       return double.parse(
//         _conversionResult!['final_amount']?.toString() ?? '0',
//       );
//     }
//     return _amount * _selectedCurrency.rate;
//   }

//   double getDisplayAmount() {
//     if (_conversionResult != null) {
//       return double.parse(
//         _conversionResult!['final_amount']?.toString() ?? '0',
//       );
//     }
//     return _amount * _selectedCurrency.rate;
//   }

//   String getCurrencySymbol() {
//     return _selectedCurrency.symbol;
//   }

//   String getCurrencyCode() {
//     return _selectedCurrency.code;
//   }

//   double getCurrentBalance() {
//     if (_selectedCurrency.code == 'USD') {
//       return BalanceProvider().balance;
//     }
//     return BalanceProvider().balance * _selectedCurrency.rate;
//   }

//   void selectCurrency(Currency currency) {
//     setState(() {
//       _selectedCurrency = currency;
//       _conversionResult = null;
//       _amountController.text = _amount.toStringAsFixed(2);
//       _currencySearchController.clear();

//       if (_amount > 0) {
//         _performConversion();
//       }
//     });
//     Navigator.pop(context);
//   }

//   void _performConversion() {
//     if (_amount > 0) {
//       _convertCurrency(
//         'USD',
//         _selectedCurrency.code,
//         _amount.toStringAsFixed(2),
//       );
//     }
//   }

//   void updateAmount(String value) {
//     String formattedValue = _formatAmount(value);
//     if (formattedValue != value) {
//       _amountController.value = TextEditingValue(
//         text: formattedValue,
//         selection: TextSelection.collapsed(offset: formattedValue.length),
//       );
//     }

//     if (formattedValue.isEmpty) {
//       _amount = 0;
//       _conversionResult = null;
//     } else {
//       double? newAmount = double.tryParse(formattedValue);
//       if (newAmount != null && newAmount >= 0) {
//         _amount = newAmount;
//         _performConversion();
//       } else if (newAmount == null) {
//         _amount = 0;
//         _conversionResult = null;
//       }
//     }
//     setState(() {});
//   }

//   String _formatAmount(String value) {
//     String cleanValue = value.replaceAll(RegExp(r'[^0-9.]'), '');

//     final parts = cleanValue.split('.');
//     if (parts.length > 2) {
//       cleanValue = '${parts[0]}.${parts.sublist(1).join()}';
//     }

//     final splitParts = cleanValue.split('.');
//     var integerPart = splitParts[0];
//     var decimalPart = splitParts.length > 1 ? splitParts[1] : null;

//     if (integerPart.length > 6) {
//       integerPart = integerPart.substring(0, 6);
//     }

//     if (decimalPart != null && decimalPart.length > 2) {
//       decimalPart = decimalPart.substring(0, 2);
//     }

//     if (integerPart.length > 1 && integerPart.startsWith('0')) {
//       integerPart = integerPart.replaceFirst(RegExp(r'^0+'), '');
//       if (integerPart.isEmpty) integerPart = '0';
//     }

//     if (decimalPart != null) {
//       cleanValue = '$integerPart.$decimalPart';
//     } else {
//       cleanValue = integerPart;
//     }

//     return cleanValue;
//   }

//   void _showCurrencySearchDialog() {
//     setState(() {
//       _filteredCurrencies = _currencies;
//     });

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//  shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             return Container(
//               height: MediaQuery.of(context).size.height * 0.7,
//  padding: EdgeInsets.only(top: 16),
//               child: Column(
//                 children: [
//                   Container(
//                     width: 40,
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: Colors.grey[300],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//  SizedBox(height: 16),
//  Text(
//                     'Select Currency',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//                   ),
//  SizedBox(height: 16),
//                   Padding(
//  padding: EdgeInsets.symmetric(horizontal: 16),
//                     child: TextField(
//                       controller: _currencySearchController,
//                       decoration: InputDecoration(
//                         hintText: 'Search currency...',
//  prefixIcon: Icon(
//                           Icons.search,
//                           color: Theme.of(context).textTheme.bodySmall?.color,
//                         ),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide.none,
//                         ),
//                         filled: true,
//                         fillColor: const Color(0xffF3F4F6),
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 12,
//                         ),
//                       ),
//                       onChanged: (value) {
//                         setModalState(() {
//                           _filteredCurrencies = _currencies
//                               .where(
//                                 (currency) =>
//                                     currency.code.toLowerCase().contains(
//                                       value.toLowerCase(),
//                                     ) ||
//                                     currency.name.toLowerCase().contains(
//                                       value.toLowerCase(),
//                                     ),
//                               )
//                               .toList();
//                         });
//                       },
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Expanded(
//                     child: ListView.builder(
//                       itemCount: _filteredCurrencies.length,
//                       itemBuilder: (context, index) {
//                         final currency = _filteredCurrencies[index];
//                         return ListTile(
//                           leading: Text(
//                             currency.flag,
//                             style: const TextStyle(fontSize: 28),
//                           ),
//                           title: Text(
//                             currency.code,
//                             style: const TextStyle(fontWeight: FontWeight.w600),
//                           ),
//                           subtitle: Text(currency.name),
//                           trailing: Text(
//                             currency.symbol,
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           onTap: () {
//                             selectCurrency(currency);
//                           },
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   String? validateRecipient(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'Please enter recipient information';
//     }

//     String trimmedValue = value.trim();

//     // Validate email with + support
//     bool isEmail = RegExp(
//       r'^[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//     ).hasMatch(trimmedValue);
//     bool isPhoneNumber = RegExp(
//       r'^[\+]?[(]?[0-9]{1,4}[)]?[-\s\.]?[(]?[0-9]{1,4}[)]?[-\s\.]?[0-9]{1,5}[-\s\.]?[0-9]{1,5}$',
//     ).hasMatch(trimmedValue);
//     bool isUsername = RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(trimmedValue);

//     if (!isEmail && !isPhoneNumber && !isUsername) {
//       return 'Please enter a valid email, phone number, or username (3-20 characters)';
//     }

//     if (isPhoneNumber) {
//       String digitsOnly = trimmedValue.replaceAll(RegExp(r'[^\d]'), '');
//       if (digitsOnly.length < 8 || digitsOnly.length > 15) {
//         return 'Please enter a valid phone number (8-15 digits)';
//       }
//     }

//     return null;
//   }

//   void _showSnackBar(String message, {Color backgroundColor = Colors.green}) {
//     if (!mounted) return;
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(message),
//             backgroundColor: backgroundColor,
//             duration: const Duration(seconds: 2),
//           ),
//         );
//       }
//     });
//   }

//   void validateAndSend() async {
//     if (_recipientController.text.trim().isEmpty) {
//       _showSnackBar(
//         'Please enter recipient information',
//         backgroundColor: Colors.orange,
//       );
//       return;
//     }

//     String? recipientError = validateRecipient(_recipientController.text);
//     if (recipientError != null) {
//       _showSnackBar(recipientError, backgroundColor: Colors.orange);
//       return;
//     }

//     if (_amountController.text.trim().isEmpty || _amount <= 0) {
//       _showSnackBar(
//         'Please enter an amount greater than 0',
//         backgroundColor: Colors.orange,
//       );
//       return;
//     }

//     double amountToSend = getDisplayAmount();
//     double currentBalance = getCurrentBalance();

//     if (amountToSend > currentBalance) {
//       _showSnackBar(
//         'Insufficient balance! Your ${getCurrencyCode()} balance is ${getCurrencySymbol()}${currentBalance.toStringAsFixed(2)}',
//         backgroundColor: Colors.red,
//       );
//       return;
//     }

//     String recipient = _recipientController.text.trim();
//     bool isEmail = recipient.contains('@');

//     if (isEmail) {
//       setState(() {
//         _isLoading = true;
//       });

//       try {
//         final apiService = ApiService();
//         final result = await apiService.getRecipient(recipient);

//         setState(() {
//           _isLoading = false;
//         });

//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => ReviewPaymentScreen(
//               amount: amountToSend,
//               currencySymbol: getCurrencySymbol(),
//               recipientEmail: recipient,
//               recipientName: result['full_name'] ?? _getRecipientName(),
//               note: _noteController.text.trim(),
//             ),
//           ),
//         );
//       } catch (e) {
//         setState(() {
//           _isLoading = false;
//         });

//         print('❌ Error: $e');
//         _showUserNotFoundDialog(recipient);
//       }
//     } else {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => ReviewPaymentScreen(
//             amount: amountToSend,
//             currencySymbol: getCurrencySymbol(),
//             recipientEmail: recipient,
//             recipientName: _getRecipientName(),
//             note: _noteController.text.trim(),
//           ),
//         ),
//       );
//     }
//   }

//   void _showUserNotFoundDialog(String email) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//  title: Text('User Not Found'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('The user "$email" was not found on Amejpay.'),
//             const SizedBox(height: 8),
//             const Text(
//               'Would you like to send money anyway?',
//               style: TextStyle(fontWeight: FontWeight.w500),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => ReviewPaymentScreen(
//                     amount: getDisplayAmount(),
//                     currencySymbol: getCurrencySymbol(),
//                     recipientEmail: email,
//                     recipientName: _getRecipientName(),
//                     note: _noteController.text.trim(),
//                   ),
//                 ),
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             child: const Text('Send Anyway'),
//           ),
//         ],
//       ),
//     );
//   }

//   String _getRecipientName() {
//     String recipient = _recipientController.text.trim();

//     if (recipient.contains('@')) {
//       String baseEmail = recipient.split('+').first;
//       String name = baseEmail.split('@').first;
//       name = name.replaceAll(RegExp(r'[._]'), ' ');
//       return name
//           .split(' ')
//           .map(
//             (part) => part.isNotEmpty
//                 ? part[0].toUpperCase() + part.substring(1).toLowerCase()
//                 : '',
//           )
//           .join(' ');
//     }

//     return recipient;
//   }

//   double _calculateFontSize(String amountText) {
//     int digitCount = amountText.replaceAll('.', '').length;
//     if (digitCount <= 4) return 48;
//     if (digitCount == 5) return 42;
//     if (digitCount == 6) return 36;
//     if (digitCount == 7) return 32;
//     if (digitCount == 8) return 28;
//     return 24;
//   }

//   @override
//   Widget build(BuildContext context) {
//     double displayAmount = getDisplayAmount();
//     double currentBalance = getCurrentBalance();
//     String currencySymbol = getCurrencySymbol();
//     String currencyCode = getCurrencyCode();
//     bool hasAmount = displayAmount > 0;
//     bool hasRecipient = _recipientController.text.trim().isNotEmpty;

//     String? recipientValidation = hasRecipient
//         ? validateRecipient(_recipientController.text)
//         : null;
//     bool isValidRecipient = hasRecipient && recipientValidation == null;
//     bool isValidAmount = hasAmount && displayAmount <= currentBalance;
//     bool isSendButtonEnabled = isValidRecipient && isValidAmount && !_isLoading;

//     double amountFontSize = _calculateFontSize(_amountController.text);

//     return Scaffold(
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               Container(
//                 color: Colors.white,
//  padding: EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 12,
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     IconButton(
//  icon: Icon(
//                         Icons.arrow_back,
//                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                         size: 22,
//                       ),
//                       onPressed: () {
//                         Navigator.pop(context);
//                       },
//                     ),
//                     Text(
//                       "Send Money",
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.w700,
//                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                       ),
//                     ),
//                     const SizedBox(width: 48),
//                   ],
//                 ),
//               ),
//  Divider(height: 1),

//               Expanded(
//                 child: SingleChildScrollView(
//  padding: EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'TO',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                           color: Theme.of(context).textTheme.bodySmall?.color,
//                           letterSpacing: 1,
//                         ),
//                       ),
//  SizedBox(height: 10),
//                       Container(
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(18),
//                         ),
//                         child: Padding(
//  padding: EdgeInsets.all(16),
//                           child: Row(
//                             children: [
//                               Container(
//                                 width: 56,
//                                 height: 56,
//                                 decoration: BoxDecoration(
//                                   color: hasRecipient
//  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
//  : Theme.of(context).colorScheme.surfaceVariant,
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Center(
//                                   child: hasRecipient
//                                       ? Text(
//                                           _getRecipientName()
//                                               .substring(0, 1)
//                                               .toUpperCase(),
//  style: TextStyle(
//                                             fontSize: 24,
//                                             fontWeight: FontWeight.bold,
//                                             color: Theme.of(context).colorScheme.primary,
//                                           ),
//                                         )
//  : Icon(
//                                           Icons.person_outline,
//                                           color: Theme.of(context).textTheme.bodySmall?.color,
//                                           size: 28,
//                                         ),
//                                 ),
//                               ),
//  SizedBox(width: 14),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       hasRecipient
//                                           ? _getRecipientName()
//                                           : 'Select Recipient',
//  style: TextStyle(
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.w600,
//                                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     TextFormField(
//                                       controller: _recipientController,
//                                       decoration: InputDecoration(
//                                         hintText:
//                                             'Enter email, phone number, or username',
//                                         hintStyle: const TextStyle(
//                                           color: Color(0xff94A3B8),
//                                           fontSize: 12,
//                                         ),
//                                         border: const OutlineInputBorder(
//                                           borderRadius: BorderRadius.all(
//                                             Radius.circular(8),
//                                           ),
//                                         ),
//                                         contentPadding:
//                                             const EdgeInsets.symmetric(
//                                               horizontal: 12,
//                                               vertical: 8,
//                                             ),
//                                         isDense: true,
//                                         helperText:
//                                             'Supports email+alias@domain.com for Amejpay users',
//                                         helperStyle: const TextStyle(
//                                           fontSize: 10,
//                                           color: Color(0xff94A3B8),
//                                         ),
//                                         errorText: _recipientError,
//                                       ),
//                                       style: const TextStyle(fontSize: 14),
//                                       validator: (value) {
//                                         final error = validateRecipient(value);
//                                         setState(() {
//                                           _recipientError = error;
//                                         });
//                                         return error;
//                                       },
//                                       onChanged: (value) {
//                                         setState(() {
//                                           _recipientError = null;
//                                         });
//                                       },
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),

//  SizedBox(height: 22),

//  Center(
//                         child: Text(
//                           'Enter Amount',
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w700,
//                             color: Theme.of(context).textTheme.bodySmall?.color,
//                             letterSpacing: 1,
//                           ),
//                         ),
//                       ),
//  SizedBox(height: 16),

//                       Center(
//                         child: GestureDetector(
//                           onTap: _showCurrencySearchDialog,
//                           child: Container(
//  padding: EdgeInsets.symmetric(
//                               horizontal: 16,
//                               vertical: 10,
//                             ),
//                             decoration: BoxDecoration(
//  color: Theme.of(context).colorScheme.surfaceVariant,
//                               borderRadius: BorderRadius.circular(30),
//                               border: Border.all(
//  color: Theme.of(context).colorScheme.outlineVariant,
//                                 width: 1,
//                               ),
//                             ),
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Text(
//                                   _selectedCurrency.flag,
//  style: TextStyle(fontSize: 20),
//                                 ),
//  SizedBox(width: 8),
//                                 Text(
//                                   _selectedCurrency.code,
//  style: TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     color: Theme.of(context).textTheme.bodyMedium?.color,
//                                     fontSize: 16,
//                                   ),
//                                 ),
//  SizedBox(width: 8),
//                                 Icon(
//                                   Icons.arrow_drop_down,
//                                   color: Theme.of(context).textTheme.bodySmall?.color,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),

//  SizedBox(height: 16),

//                       Center(
//                         child: SizedBox(
//                           width: 300,
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             crossAxisAlignment: CrossAxisAlignment.baseline,
//                             textBaseline: TextBaseline.alphabetic,
//                             children: [
//                               Text(
//                                 currencySymbol,
//                                 style: TextStyle(
//                                   fontSize: amountFontSize * 0.75,
//                                   fontWeight: FontWeight.bold,
//                                   color: Theme.of(context).textTheme.bodyMedium?.color,
//                                 ),
//                               ),
//  SizedBox(width: 4),
//                               Expanded(
//                                 child: TextFormField(
//                                   controller: _amountController,
//                                   textAlign: TextAlign.center,
//                                   keyboardType:
//  TextInputType.numberWithOptions(
//                                         decimal: true,
//                                       ),
//                                   style: TextStyle(
//                                     fontSize: amountFontSize,
//                                     fontWeight: FontWeight.bold,
//                                     color: Theme.of(context).textTheme.bodyMedium?.color,
//                                   ),
//  decoration: InputDecoration(
//                                     border: InputBorder.none,
//                                     hintText: '0.00',
//                                     hintStyle: TextStyle(
//                                       fontSize: 48,
//                                       fontWeight: FontWeight.bold,
//                                       color: Theme.of(context).colorScheme.outline,
//                                     ),
//                                   ),
//                                   onChanged: (value) {
//                                     updateAmount(value);
//                                   },
//                                   validator: (value) {
//                                     if (value == null || value.isEmpty) {
//                                       return 'Please enter an amount';
//                                     }
//                                     double? amount = double.tryParse(value);
//                                     if (amount == null) {
//                                       return 'Please enter a valid number';
//                                     }
//                                     if (amount <= 0) {
//                                       return 'Amount must be greater than 0';
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),

//  SizedBox(height: 16),

//                       Center(
//                         child: Text(
//                           'Available Balance: ${getCurrencySymbol()}${currentBalance.toStringAsFixed(2)} $currencyCode',
//  style: TextStyle(
//                             color: Theme.of(context).textTheme.bodySmall?.color,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ),

//                       if (_isLoading)
//  Padding(
//                           padding: EdgeInsets.only(top: 8),
//                           child: Center(
//                             child: SizedBox(
//                               width: 20,
//                               height: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Theme.of(context).colorScheme.primary,
//                               ),
//                             ),
//                           ),
//                         ),

//                       if (displayAmount > currentBalance &&
//                           displayAmount > 0 &&
//                           !_isLoading)
//                         Padding(
//                           padding: const EdgeInsets.only(top: 8),
//                           child: Center(
//                             child: Text(
//                               '⚠️ Amount exceeds available balance',
//                               style: const TextStyle(
//                                 color: Color(0xffEF4444),
//                                 fontSize: 12,
//                               ),
//                             ),
//                           ),
//                         ),

//  SizedBox(height: 22),

//                       Container(
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(18),
//                         ),
//                         child: Padding(
//  padding: EdgeInsets.all(16),
//                           child: Row(
//                             children: [
//                               Container(
//  padding: EdgeInsets.all(8),
//  decoration: BoxDecoration(
//                                   color: Theme.of(context).colorScheme.surfaceVariant,
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(
//                                   Icons.chat_bubble_outline,
//                                   color: Theme.of(context).textTheme.bodySmall?.color,
//                                   size: 20,
//                                 ),
//                               ),
//  SizedBox(width: 12),
//                               Expanded(
//                                 child: TextField(
//                                   controller: _noteController,
//  decoration: InputDecoration(
//                                     hintText: 'Add a note (optional)',
//                                     border: InputBorder.none,
//                                     hintStyle: TextStyle(
//                                       color: Color(0xff94A3B8),
//                                       fontSize: 15,
//                                     ),
//                                   ),
//  style: TextStyle(
//                                     fontSize: 15,
//                                     color: Theme.of(context).textTheme.bodyMedium?.color,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),

//  SizedBox(height: 22),

//                       if (hasAmount) ...[
//                         _sectionTitle('TRANSFER SUMMARY'),
//  SizedBox(height: 10),
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(18),
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: Column(
//                               children: [
//                                 _summaryRow(
//                                   'Amount to send',
//                                   '${getCurrencySymbol()}${displayAmount.toStringAsFixed(2)} $currencyCode',
//                                 ),
//                                 const SizedBox(height: 7),
//                                 _summaryRow(
//                                   'Transfer fee',
//                                   'Free',
//                                   isFree: true,
//                                 ),
//                                 if (_conversionResult != null &&
//                                     _conversionResult!['base_rate'] !=
//                                         null) ...[
//  SizedBox(height: 7),
//                                   _summaryRow(
//                                     'Exchange Rate',
//                                     '1 USD = ${double.parse(_conversionResult!['base_rate'].toString()).toStringAsFixed(4)} $currencyCode',
//                                   ),
//                                 ],
//  Divider(
//                                   height: 24,
//                                   color: Theme.of(context).colorScheme.outlineVariant,
//                                 ),
//                                 _summaryRow(
//                                   'Total Deducted',
//                                   '${getCurrencySymbol()}${displayAmount.toStringAsFixed(2)} $currencyCode',
//                                   isBold: true,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//  SizedBox(height: 32),
//                       ] else ...[
//  SizedBox(height: 32),
//                       ],

//                       Padding(
//  padding: EdgeInsets.symmetric(horizontal: 0),
//                         child: SizedBox(
//                           width: double.infinity,
//                           height: 52,
//                           child: ElevatedButton(
//                             onPressed: isSendButtonEnabled
//                                 ? validateAndSend
//                                 : null,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Theme.of(context).colorScheme.primary,
//                               elevation: 0,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(16),
//                               ),
//  disabledBackgroundColor: Theme.of(context).colorScheme.outline,
//                             ),
//                             child: _isLoading
//                                 ? const SizedBox(
//                                     width: 24,
//                                     height: 24,
//                                     child: CircularProgressIndicator(
//                                       strokeWidth: 2,
//                                       valueColor: AlwaysStoppedAnimation<Color>(
//                                         Colors.white,
//                                       ),
//                                     ),
//                                   )
//                                 : Text(
//                                     hasAmount
//                                         ? 'Send ${getCurrencySymbol()}${displayAmount.toStringAsFixed(2)} →'
//                                         : 'Send Money ',
//                                     style: const TextStyle(
//                                       fontSize: 17,
//                                       fontWeight: FontWeight.w600,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                           ),
//                         ),
//                       ),

//                       const SizedBox(height: 20),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _summaryRow(
//     String title,
//     String value, {
//     bool isFree = false,
//     bool isBold = false,
//   }) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//  style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 15),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 15,
//             fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
//             color: isFree ? const Color(0xff10B981) : const Color(0xff1F2937),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _sectionTitle(String title) {
//     return Padding(
//  padding: EdgeInsets.only(left: 4, bottom: 10),
//       child: Align(
//         alignment: Alignment.centerLeft,
//         child: Text(
//           title,
//  style: TextStyle(
//             color: Theme.of(context).textTheme.bodySmall?.color,
//             fontSize: 14,
//             fontWeight: FontWeight.w700,
//             letterSpacing: 1,
//           ),
//         ),
//       ),
//     );
//   }
// }








// send_money.dart
import 'package:apay/model/currency_conversion_model.dart';
import 'package:apay/provider/balance_provider.dart';
import 'package:apay/service/api_service.dart';
import 'package:apay/view/home_screen.dart';
import 'package:apay/view/payment/review_payment.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SendMoneyScreen extends StatefulWidget {
  final String? recipientEmail;

  SendMoneyScreen({super.key, this.recipientEmail});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _currencySearchController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Currency _selectedCurrency = Currency(
    code: 'USD',
    symbol: '\$',
    flag: '🇺🇸',
    rate: 1.0,
    name: 'US Dollar',
  );

  double _amount = 0.00;
  bool _isLoading = false;
  Map<String, dynamic>? _conversionResult;
  String? _recipientError;
  bool _isInitialized = false;

  final List<Currency> _currencies = [
    Currency(
      code: 'USD',
      symbol: '\$',
      flag: '🇺🇸',
      rate: 1.0,
      name: 'US Dollar',
    ),
    Currency(
      code: 'GBP',
      symbol: '£',
      flag: '🇬🇧',
      rate: 0.79,
      name: 'British Pound',
    ),
    Currency(code: 'EUR', symbol: '€', flag: '🇪🇺', rate: 0.92, name: 'Euro'),
    Currency(
      code: 'JPY',
      symbol: '¥',
      flag: '🇯🇵',
      rate: 148.50,
      name: 'Japanese Yen',
    ),
    Currency(
      code: 'CAD',
      symbol: 'C\$',
      flag: '🇨🇦',
      rate: 1.35,
      name: 'Canadian Dollar',
    ),
    Currency(
      code: 'AUD',
      symbol: 'A\$',
      flag: '🇦🇺',
      rate: 1.52,
      name: 'Australian Dollar',
    ),
    Currency(
      code: 'CHF',
      symbol: 'Fr',
      flag: '🇨🇭',
      rate: 0.89,
      name: 'Swiss Franc',
    ),
    Currency(
      code: 'CNY',
      symbol: '¥',
      flag: '🇨🇳',
      rate: 7.12,
      name: 'Chinese Yuan',
    ),
    Currency(
      code: 'INR',
      symbol: '₹',
      flag: '🇮🇳',
      rate: 83.50,
      name: 'Indian Rupee',
    ),
    Currency(
      code: 'NPR',
      symbol: 'रू',
      flag: '🇳🇵',
      rate: 1.60,
      name: 'Nepalese Rupee',
    ),
  ];

  List<Currency> _filteredCurrencies = [];

  @override
  void initState() {
    super.initState();
    _amountController.text = _amount.toStringAsFixed(2);
    _filteredCurrencies = _currencies;

    // Listen to BalanceProvider so the "Available Balance" updates
    // whenever Home refreshes the user's balance from the API.
    BalanceProvider().addListener(_onBalanceChanged);

    // Use WidgetsBinding to ensure the widget is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.recipientEmail != null && widget.recipientEmail!.isNotEmpty) {
        _recipientController.text = widget.recipientEmail!;
        _validateAndShowRecipientInfo(widget.recipientEmail!);
      }
      setState(() {
        _isInitialized = true;
      });
    });
  }

  void _onBalanceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    BalanceProvider().removeListener(_onBalanceChanged);
    _amountController.dispose();
    _recipientController.dispose();
    _noteController.dispose();
    _currencySearchController.dispose();
    super.dispose();
  }

  void _validateAndShowRecipientInfo(String recipient) {
    bool isEmail = RegExp(
      r'^[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(recipient);

    if (isEmail) {
      String baseEmail = recipient.split('+').first;
      String name = baseEmail.split('@').first;
      name = name[0].toUpperCase() + name.substring(1);

      // Show SnackBar only after widget is built
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Recipient set to: $name'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      });
    }
  }

  String _encodeEmailForApi(String email) {
    return Uri.encodeComponent(email);
  }

  Future<void> _convertCurrency(
    String fromCurrency,
    String toCurrency,
    String amount,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = ApiService();
      final result = await apiService.convertCurrency(
        fromCurrency: fromCurrency,
        toCurrency: toCurrency,
        amount: amount,
      );

      setState(() {
        _conversionResult = {
          'from_currency': result.fromCurrency,
          'to_currency': result.toCurrency,
          'amount': result.amount,
          'base_rate': result.baseRate.toString(),
          'converted_amount': result.convertedAmount.toString(),
          'markup_percent': result.markupPercent.toString(),
          'final_amount': result.finalAmount.toString(),
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      // Fallback to local conversion
      _conversionResult = {
        'from_currency': 'USD',
        'to_currency': toCurrency,
        'amount': amount,
        'base_rate': _selectedCurrency.rate.toString(),
        'converted_amount': (_amount * _selectedCurrency.rate).toString(),
        'markup_percent': '0.00',
        'final_amount': (_amount * _selectedCurrency.rate).toString(),
      };
    }
  }

  Future<bool> _checkUserRegistered(String email) async {
    try {
      final apiService = ApiService();
      final result = await apiService.getRecipient(email);
      return result != null && result.isNotEmpty;
    } catch (e) {
      print('Error checking user: $e');
      return false;
    }
  }

  double getConvertedAmount() {
    if (_conversionResult != null) {
      return double.parse(
        _conversionResult!['final_amount']?.toString() ?? '0',
      );
    }
    return _amount * _selectedCurrency.rate;
  }

  double getDisplayAmount() {
    if (_conversionResult != null) {
      return double.parse(
        _conversionResult!['final_amount']?.toString() ?? '0',
      );
    }
    return _amount * _selectedCurrency.rate;
  }

  String getCurrencySymbol() {
    return _selectedCurrency.symbol;
  }

  String getCurrencyCode() {
    return _selectedCurrency.code;
  }

  double getCurrentBalance() {
    if (_selectedCurrency.code == 'USD') {
      return BalanceProvider().balance;
    }
    return BalanceProvider().balance * _selectedCurrency.rate;
  }

  void selectCurrency(Currency currency) {
    setState(() {
      _selectedCurrency = currency;
      _conversionResult = null;
      _amountController.text = _amount.toStringAsFixed(2);
      _currencySearchController.clear();

      if (_amount > 0) {
        _performConversion();
      }
    });
    Navigator.pop(context);
  }

  void _performConversion() {
    if (_amount > 0) {
      _convertCurrency(
        'USD',
        _selectedCurrency.code,
        _amount.toStringAsFixed(2),
      );
    }
  }

  void updateAmount(String value) {
    String formattedValue = _formatAmount(value);
    if (formattedValue != value) {
      _amountController.value = TextEditingValue(
        text: formattedValue,
        selection: TextSelection.collapsed(offset: formattedValue.length),
      );
    }

    if (formattedValue.isEmpty) {
      _amount = 0;
      _conversionResult = null;
    } else {
      double? newAmount = double.tryParse(formattedValue);
      if (newAmount != null && newAmount >= 0) {
        _amount = newAmount;
        _performConversion();
      } else if (newAmount == null) {
        _amount = 0;
        _conversionResult = null;
      }
    }
    setState(() {});
  }

  String _formatAmount(String value) {
    String cleanValue = value.replaceAll(RegExp(r'[^0-9.]'), '');

    final parts = cleanValue.split('.');
    if (parts.length > 2) {
      cleanValue = '${parts[0]}.${parts.sublist(1).join()}';
    }

    final splitParts = cleanValue.split('.');
    var integerPart = splitParts[0];
    var decimalPart = splitParts.length > 1 ? splitParts[1] : null;

    if (integerPart.length > 6) {
      integerPart = integerPart.substring(0, 6);
    }

    if (decimalPart != null && decimalPart.length > 2) {
      decimalPart = decimalPart.substring(0, 2);
    }

    if (integerPart.length > 1 && integerPart.startsWith('0')) {
      integerPart = integerPart.replaceFirst(RegExp(r'^0+'), '');
      if (integerPart.isEmpty) integerPart = '0';
    }

    if (decimalPart != null) {
      cleanValue = '$integerPart.$decimalPart';
    } else {
      cleanValue = integerPart;
    }

    return cleanValue;
  }

  void _showCurrencySearchDialog() {
    setState(() {
      _filteredCurrencies = _currencies;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: EdgeInsets.only(top: 16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Select Currency',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 16),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _currencySearchController,
                      decoration: InputDecoration(
                        hintText: 'Search currency...',
                        prefixIcon: Icon(
                          Icons.search,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: const Color(0xffF3F4F6),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                      onChanged: (value) {
                        setModalState(() {
                          _filteredCurrencies = _currencies
                              .where(
                                (currency) =>
                                    currency.code.toLowerCase().contains(
                                      value.toLowerCase(),
                                    ) ||
                                    currency.name.toLowerCase().contains(
                                      value.toLowerCase(),
                                    ),
                              )
                              .toList();
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _filteredCurrencies.length,
                      itemBuilder: (context, index) {
                        final currency = _filteredCurrencies[index];
                        return ListTile(
                          leading: Text(
                            currency.flag,
                            style: const TextStyle(fontSize: 28),
                          ),
                          title: Text(
                            currency.code,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(currency.name),
                          trailing: Text(
                            currency.symbol,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          onTap: () {
                            selectCurrency(currency);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String? validateRecipient(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter recipient information';
    }

    String trimmedValue = value.trim();

    // Validate email with + support
    bool isEmail = RegExp(
      r'^[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(trimmedValue);
    bool isPhoneNumber = RegExp(
      r'^[\+]?[(]?[0-9]{1,4}[)]?[-\s\.]?[(]?[0-9]{1,4}[)]?[-\s\.]?[0-9]{1,5}[-\s\.]?[0-9]{1,5}$',
    ).hasMatch(trimmedValue);
    bool isUsername = RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(trimmedValue);

    if (!isEmail && !isPhoneNumber && !isUsername) {
      return 'Please enter a valid email, phone number, or username (3-20 characters)';
    }

    if (isPhoneNumber) {
      String digitsOnly = trimmedValue.replaceAll(RegExp(r'[^\d]'), '');
      if (digitsOnly.length < 8 || digitsOnly.length > 15) {
        return 'Please enter a valid phone number (8-15 digits)';
      }
    }

    return null;
  }

  String? validateNote(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Note is required';
    }
    if (value.trim().length < 3) {
      return 'Note must be at least 3 characters';
    }
    return null;
  }

  void _showSnackBar(String message, {Color backgroundColor = Colors.green}) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void validateAndSend() async {
    // Check recipient
    if (_recipientController.text.trim().isEmpty) {
      _showSnackBar(
        'Please enter recipient information',
        backgroundColor: Colors.orange,
      );
      return;
    }

    String? recipientError = validateRecipient(_recipientController.text);
    if (recipientError != null) {
      _showSnackBar(recipientError, backgroundColor: Colors.orange);
      return;
    }

    // Check amount
    if (_amountController.text.trim().isEmpty || _amount <= 0) {
      _showSnackBar(
        'Please enter an amount greater than 0',
        backgroundColor: Colors.orange,
      );
      return;
    }

    // Check note - MANDATORY VALIDATION
    if (_noteController.text.trim().isEmpty) {
      _showSnackBar(
        'Please add a note before sending',
        backgroundColor: Colors.orange,
      );
      return;
    }

    if (_noteController.text.trim().length < 3) {
      _showSnackBar(
        'Note must be at least 3 characters',
        backgroundColor: Colors.orange,
      );
      return;
    }

    double amountToSend = getDisplayAmount();
    double currentBalance = getCurrentBalance();

    if (amountToSend > currentBalance) {
      _showSnackBar(
        'Insufficient balance! Your ${getCurrencyCode()} balance is ${getCurrencySymbol()}${currentBalance.toStringAsFixed(2)}',
        backgroundColor: Colors.red,
      );
      return;
    }

    String recipient = _recipientController.text.trim();
    bool isEmail = recipient.contains('@');

    if (isEmail) {
      setState(() {
        _isLoading = true;
      });

      try {
        final apiService = ApiService();
        final result = await apiService.getRecipient(recipient);

        setState(() {
          _isLoading = false;
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReviewPaymentScreen(
              amount: amountToSend,
              currencySymbol: getCurrencySymbol(),
              recipientEmail: recipient,
              recipientName: result['full_name'] ?? _getRecipientName(),
              note: _noteController.text.trim(),
            ),
          ),
        );
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        print('❌ Error: $e');
        _showUserNotFoundDialog(recipient);
      }
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReviewPaymentScreen(
            amount: amountToSend,
            currencySymbol: getCurrencySymbol(),
            recipientEmail: recipient,
            recipientName: _getRecipientName(),
            note: _noteController.text.trim(),
          ),
        ),
      );
    }
  }

  void _showUserNotFoundDialog(String email) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('User Not Found'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('The user "$email" was not found on Amejpay.'),
            const SizedBox(height: 8),
            const Text(
              'Would you like to send money anyway?',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReviewPaymentScreen(
                    amount: getDisplayAmount(),
                    currencySymbol: getCurrencySymbol(),
                    recipientEmail: email,
                    recipientName: _getRecipientName(),
                    note: _noteController.text.trim(),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: const Text('Send Anyway'),
          ),
        ],
      ),
    );
  }

  String _getRecipientName() {
    String recipient = _recipientController.text.trim();

    if (recipient.contains('@')) {
      String baseEmail = recipient.split('+').first;
      String name = baseEmail.split('@').first;
      name = name.replaceAll(RegExp(r'[._]'), ' ');
      return name
          .split(' ')
          .map(
            (part) => part.isNotEmpty
                ? part[0].toUpperCase() + part.substring(1).toLowerCase()
                : '',
          )
          .join(' ');
    }

    return recipient;
  }

  double _calculateFontSize(String amountText) {
    int digitCount = amountText.replaceAll('.', '').length;
    if (digitCount <= 4) return 48;
    if (digitCount == 5) return 42;
    if (digitCount == 6) return 36;
    if (digitCount == 7) return 32;
    if (digitCount == 8) return 28;
    return 24;
  }

  @override
  Widget build(BuildContext context) {
    double displayAmount = getDisplayAmount();
    double currentBalance = getCurrentBalance();
    String currencySymbol = getCurrencySymbol();
    String currencyCode = getCurrencyCode();
    bool hasAmount = displayAmount > 0;
    bool hasRecipient = _recipientController.text.trim().isNotEmpty;

    String? recipientValidation = hasRecipient
        ? validateRecipient(_recipientController.text)
        : null;
    bool isValidRecipient = hasRecipient && recipientValidation == null;
    bool isValidAmount = hasAmount && displayAmount <= currentBalance;
    
    // Note validation
    String noteText = _noteController.text.trim();
    bool isNoteValid = noteText.isNotEmpty && noteText.length >= 3;
    
    bool isSendButtonEnabled = isValidRecipient && isValidAmount && isNoteValid && !_isLoading;

    double amountFontSize = _calculateFontSize(_amountController.text);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                color: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                        size: 22,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    Text(
                      "Send Money",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Divider(height: 1),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TO',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: hasRecipient
                                      ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                                      : Theme.of(context).colorScheme.surfaceVariant,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: hasRecipient
                                      ? Text(
                                          _getRecipientName()
                                              .substring(0, 1)
                                              .toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context).colorScheme.primary,
                                          ),
                                        )
                                      : Icon(
                                          Icons.person_outline,
                                          color: Theme.of(context).textTheme.bodySmall?.color,
                                          size: 28,
                                        ),
                                ),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hasRecipient
                                          ? _getRecipientName()
                                          : 'Select Recipient',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context).textTheme.bodyMedium?.color,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    TextFormField(
                                      controller: _recipientController,
                                      decoration: InputDecoration(
                                        hintText:
                                            'Enter email, phone number, or username',
                                        hintStyle: const TextStyle(
                                          color: Color(0xff94A3B8),
                                          fontSize: 12,
                                        ),
                                        border: const OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                        isDense: true,
                                        helperText:
                                            'Supports email+alias@domain.com for Amejpay users',
                                        helperStyle: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xff94A3B8),
                                        ),
                                        errorText: _recipientError,
                                      ),
                                      style: const TextStyle(fontSize: 14),
                                      validator: (value) {
                                        final error = validateRecipient(value);
                                        setState(() {
                                          _recipientError = error;
                                        });
                                        return error;
                                      },
                                      onChanged: (value) {
                                        setState(() {
                                          _recipientError = null;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 22),

                      Center(
                        child: Text(
                          'Enter Amount',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      SizedBox(height: 16),

                      Center(
                        child: GestureDetector(
                          onTap: _showCurrencySearchDialog,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceVariant,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outlineVariant,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _selectedCurrency.flag,
                                  style: TextStyle(fontSize: 20),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  _selectedCurrency.code,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).textTheme.bodyMedium?.color,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_drop_down,
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 16),

                      Center(
                        child: SizedBox(
                          width: 300,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                currencySymbol,
                                style: TextStyle(
                                  fontSize: amountFontSize * 0.75,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).textTheme.bodyMedium?.color,
                                ),
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                child: TextFormField(
                                  controller: _amountController,
                                  textAlign: TextAlign.center,
                                  keyboardType:
                                      TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: TextStyle(
                                    fontSize: amountFontSize,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).textTheme.bodyMedium?.color,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: '0.00',
                                    hintStyle: TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.outline,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    updateAmount(value);
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter an amount';
                                    }
                                    double? amount = double.tryParse(value);
                                    if (amount == null) {
                                      return 'Please enter a valid number';
                                    }
                                    if (amount <= 0) {
                                      return 'Amount must be greater than 0';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 16),

                      Center(
                        child: Text(
                          'Available Balance: ${getCurrencySymbol()}${currentBalance.toStringAsFixed(2)} $currencyCode',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodySmall?.color,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      if (_isLoading)
                        Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ),

                      if (displayAmount > currentBalance &&
                          displayAmount > 0 &&
                          !_isLoading)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Center(
                            child: Text(
                              '⚠️ Amount exceeds available balance',
                              style: const TextStyle(
                                color: Color(0xffEF4444),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),

                      SizedBox(height: 22),

                      // NOTE FIELD - MANDATORY with validation
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: _noteController.text.trim().isEmpty && 
                                   _noteController.text.isNotEmpty
                                ? Colors.red
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surfaceVariant,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.chat_bubble_outline,
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                  size: 20,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextFormField(
                                      controller: _noteController,
                                      decoration: InputDecoration(
                                        hintText: 'Add a note (required)*',
                                        border: InputBorder.none,
                                        hintStyle: TextStyle(
                                          color: Color(0xff94A3B8),
                                          fontSize: 15,
                                        ),
                                        errorText: _noteController.text.trim().isEmpty && 
                                                 _noteController.text.isNotEmpty
                                            ? 'Note is required'
                                            : null,
                                      ),
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Theme.of(context).textTheme.bodyMedium?.color,
                                      ),
                                      maxLength: 100,
                                      onChanged: (value) {
                                        setState(() {});
                                      },
                                      validator: (value) {
                                        return validateNote(value);
                                      },
                                    ),
                                    if (_noteController.text.trim().isNotEmpty &&
                                        _noteController.text.trim().length < 3)
                                      Padding(
                                        padding: EdgeInsets.only(top: 4),
                                        child: Text(
                                          '⚠️ Note must be at least 3 characters',
                                          style: TextStyle(
                                            color: Colors.orange,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              // Required field indicator
                              Text(
                                '*',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 22),

                      if (hasAmount) ...[
                        _sectionTitle('TRANSFER SUMMARY'),
                        SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _summaryRow(
                                  'Amount to send',
                                  '${getCurrencySymbol()}${displayAmount.toStringAsFixed(2)} $currencyCode',
                                ),
                                const SizedBox(height: 7),
                                _summaryRow(
                                  'Transfer fee',
                                  'Free',
                                  isFree: true,
                                ),
                                if (_conversionResult != null &&
                                    _conversionResult!['base_rate'] !=
                                        null) ...[
                                  SizedBox(height: 7),
                                  _summaryRow(
                                    'Exchange Rate',
                                    '1 USD = ${double.parse(_conversionResult!['base_rate'].toString()).toStringAsFixed(4)} $currencyCode',
                                  ),
                                ],
                                Divider(
                                  height: 24,
                                  color: Theme.of(context).colorScheme.outlineVariant,
                                ),
                                _summaryRow(
                                  'Total Deducted',
                                  '${getCurrencySymbol()}${displayAmount.toStringAsFixed(2)} $currencyCode',
                                  isBold: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 32),
                      ] else ...[
                        SizedBox(height: 32),
                      ],

                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 0),
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isSendButtonEnabled
                                ? validateAndSend
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              disabledBackgroundColor: Theme.of(context).colorScheme.outline,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    hasAmount
                                        ? 'Send ${getCurrencySymbol()}${displayAmount.toStringAsFixed(2)} →'
                                        : 'Send Money ',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value, {
    bool isFree = false,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 15),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            color: isFree ? const Color(0xff10B981) : const Color(0xff1F2937),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodySmall?.color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}