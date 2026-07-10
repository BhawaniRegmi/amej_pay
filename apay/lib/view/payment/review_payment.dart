// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:apay/service/api_service.dart';

// class ReviewPaymentScreen extends StatefulWidget {
//   final double amount;
//   final String currencySymbol;
//   final String recipientEmail;
//   final String recipientName;
//   final String? note;

//   const ReviewPaymentScreen({
//     super.key,
//     required this.amount,
//     required this.currencySymbol,
//     required this.recipientEmail,
//     required this.recipientName,
//     this.note,
//   });

//   @override
//   State<ReviewPaymentScreen> createState() => _ReviewPaymentScreenState();
// }

// class _ReviewPaymentScreenState extends State<ReviewPaymentScreen> {
//   final ApiService _apiService = ApiService();
//   bool _isProcessing = false;
//   String? _transactionId;
//   String? _errorMessage;
//   String _userEmail = '';

//   @override
//   void initState() {
//     super.initState();
//     _loadUserEmail();
//   }

//   Future<void> _loadUserEmail() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _userEmail = prefs.getString('user_email') ?? '';
//     });
//   }

//   String _getInitials(String name) {
//     List<String> nameParts = name.split(' ');
//     if (nameParts.isEmpty) return '?';
//     if (nameParts.length == 1) return nameParts[0][0].toUpperCase();
//     return (nameParts[0][0] + nameParts[1][0]).toUpperCase();
//   }

//   Future<void> _showPasswordDialog() async {
//     final passwordController = TextEditingController();

//     return showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
// title: Row(
//           children: [
//             Icon(Icons.lock_outline, color: Theme.of(context).colorScheme.primary),
//             SizedBox(width: 10),
//             Text('Confirm Payment'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Enter your password to confirm payment of ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} to ${widget.recipientName}',
//               style: const TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: passwordController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: 'Password',
//                 hintText: 'Enter your password',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.lock),
//               ),
//               autofocus: true,
//             ),
//             if (_errorMessage != null) ...[
//               const SizedBox(height: 12),
//               Text(
//                 _errorMessage!,
//                 style: const TextStyle(color: Colors.red, fontSize: 12),
//               ),
//             ],
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               setState(() {
//                 _errorMessage = null;
//               });
//             },
// child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () async {
//               if (passwordController.text.isEmpty) {
//                 setState(() {
//                   _errorMessage = 'Please enter your password';
//                 });
//                 return;
//               }

//               Navigator.pop(context);
//               await _initiatePayment(passwordController.text);
//             },
//             child: const Text('Confirm'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _initiatePayment(String password) async {
//     setState(() {
//       _isProcessing = true;
//       _errorMessage = null;
//     });

//     try {
//       final result = await _apiService.sendMoney(
//         email: _userEmail,
//         password: password,
//         amount: widget.amount,
//         to: widget.recipientEmail,
//         remarks: widget.note ?? '',
//       );

//       setState(() {
//         _transactionId = result['transaction_id']?.toString();
//         _isProcessing = false;
//       });

//       if (_transactionId != null) {
//         await _showOtpDialog();
//       } else {
//         throw Exception('No transaction ID received');
//       }
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//         _errorMessage = e.toString().replaceAll('Exception: ', '');
//       });
//       _showPaymentError(_errorMessage!);
//     }
//   }

//   Future<void> _showOtpDialog() async {
//     final otpController = TextEditingController();

//     return showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
// title: Row(
//           children: [
//             Icon(Icons.sms_outlined, color: Theme.of(context).colorScheme.primary),
//             SizedBox(width: 10),
//             Text('Enter OTP'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'An OTP has been sent to your registered phone/email. Enter it below to confirm the transaction.',
//               style: TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: otpController,
//               keyboardType: TextInputType.number,
//               maxLength: 6,
//               decoration: const InputDecoration(
//                 labelText: 'OTP',
//                 hintText: 'Enter 6-digit OTP',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.sms),
//                 counterText: '',
//               ),
//               autofocus: true,
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'For testing, use OTP: 369049',
//               style: TextStyle(fontSize: 12, color: Colors.grey),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
// child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () async {
//               if (otpController.text.length != 6) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Please enter a 6-digit OTP'),
//                     backgroundColor: Colors.orange,
//                   ),
//                 );
//                 return;
//               }

//               Navigator.pop(context);
//               await _confirmPayment(otpController.text);
//             },
//             child: const Text('Verify'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _confirmPayment(String otp) async {
//     if (_transactionId == null) {
//       _showPaymentError('No transaction ID found');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final result = await _apiService.confirmPayment(
//         transactionId: _transactionId!,
//         otp: otp,
//       );

//       setState(() {
//         _isProcessing = false;
//       });

//       await _showPaymentSuccess(result['message'] ?? 'Payment successful');
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//       });
//       _showPaymentError(e.toString().replaceAll('Exception: ', ''));
//     }
//   }

//   void _showPaymentError(String message) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         title: const Row(
//           children: [
//             Icon(Icons.error_outline, color: Colors.red),
//             SizedBox(width: 10),
//             Text('Payment Failed'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(message),
//             const SizedBox(height: 8),
//             const Text(
//               'Please try again.',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//             },
// child: Text('Close'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () {
//               Navigator.pop(context);
//               _showPasswordDialog();
//             },
//             child: const Text('Try Again'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _showPaymentSuccess(String message) async {
//     final prefs = await SharedPreferences.getInstance();
//     final transactions = prefs.getStringList('transactions') ?? [];

//     final transaction = {
//       'id': _transactionId ?? DateTime.now().millisecondsSinceEpoch.toString(),
//       'amount': widget.amount,
//       'currency': widget.currencySymbol,
//       'recipient_email': widget.recipientEmail,
//       'recipient_name': widget.recipientName,
//       'note': widget.note ?? '',
//       'date': DateTime.now().toIso8601String(),
//       'status': 'success',
//       'type': 'sent',
//     };

//     transactions.add(transaction.toString());
//     await prefs.setStringList('transactions', transactions);

//     if (!mounted) return;

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         title: const Row(
//           children: [
//             Icon(Icons.check_circle, color: Colors.green, size: 28),
//             SizedBox(width: 10),
//             Text('Payment Successful'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'You sent ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} to ${widget.recipientName}',
// style: TextStyle(fontSize: 14),
//             ),
// SizedBox(height: 8),
//             Text(
//               'Transaction ID: ${_transactionId ?? "N/A"}',
// style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
//             ),
//             if (widget.note != null && widget.note!.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(top: 8),
//                 child: Text(
//                   'Note: ${widget.note}',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Theme.of(context).textTheme.bodySmall?.color,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: const Text('Done'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xffF5F5F5),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         GestureDetector(
//                           onTap: () => Navigator.pop(context),
//                           child: Container(
//                             width: 42,
//                             height: 42,
// decoration: BoxDecoration(
//                               color: Color(0xffEEEEEE),
//                               shape: BoxShape.circle,
//                             ),
//                             child: Icon(Icons.arrow_back, color: Theme.of(context).textTheme.titleMedium?.color),
//                           ),
//                         ),
// Expanded(
//                           child: Center(
//                             child: Text(
//                               'Review Payment',
//                               style: TextStyle(
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.w700,
//                                 color: Theme.of(context).textTheme.titleMedium?.color,
//                               ),
//                             ),
//                           ),
//                         ),
// SizedBox(width: 42),
//                       ],
//                     ),
// SizedBox(height: 40),
//                     Container(
//                       width: 68,
//                       height: 68,
//                       decoration: BoxDecoration(
//                         color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Center(
//                         child: Text(
//                           _getInitials(widget.recipientName),
//                           style: TextStyle(
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Theme.of(context).colorScheme.primary,
//                           ),
//                         ),
//                       ),
//                     ),
// SizedBox(height: 18),
//                     Text(
//                       'Sending to ${widget.recipientName}',
// style: TextStyle(fontSize: 18, color: Theme.of(context).textTheme.bodySmall?.color),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       widget.recipientEmail,
//                       style: const TextStyle(fontSize: 14, color: Color(0xff9CA3AF)),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                       style: const TextStyle(
//                         fontSize: 52,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xff0F172A),
//                       ),
//                     ),
//                     const SizedBox(height: 34),
//                     Divider(color: Colors.grey.shade300),
//                     const SizedBox(height: 28),
//                     _sectionTitle('PAYMENT METHOD'),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: const Color(0xffF1F5F9),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: 52,
//                             height: 36,
//                             decoration: BoxDecoration(
//                               color: const Color(0xff0057B8),
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 'USD',
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                             ),
//                           ),
// SizedBox(width: 12),
// Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'AmejPay Balance',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: Theme.of(context).textTheme.titleMedium?.color,
//                                   ),
//                                 ),
//                                 Text(
//                                   'Available',
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: Theme.of(context).textTheme.bodySmall?.color,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Icon(Icons.check_circle, color: Colors.green),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     _sectionTitle('TRANSACTION DETAILS'),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Column(
//                         children: [
//                           _transactionRow('Amount', '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}'),
//                           const SizedBox(height: 12),
//                           _transactionRow('Transfer Fee', 'Free', isSmall: true),
//                           const Divider(height: 24),
//                           _transactionRow('Total', '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}', isBold: true),
//                         ],
//                       ),
//                     ),
//                     if (widget.note != null && widget.note!.isNotEmpty) ...[
//                       const SizedBox(height: 16),
//                       _sectionTitle('NOTE'),
//                       const SizedBox(height: 12),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           widget.note!,
//                           style: const TextStyle(
//                             fontSize: 14,
//                             color: Color(0xff374151),
//                           ),
//                         ),
//                       ),
//                     ],
//                     const SizedBox(height: 32),
//                   ],
//                 ),
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.all(24),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 52,
//                 child: ElevatedButton(
//                   onPressed: _isProcessing ? null : _showPasswordDialog,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Theme.of(context).colorScheme.primary,
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     disabledBackgroundColor: const Color(0xffCBD5E1),
//                   ),
//                   child: _isProcessing
//                       ? const SizedBox(
//                           width: 24,
//                           height: 24,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                           ),
//                         )
//                       : Text(
//                           'Send ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} →',
//                           style: const TextStyle(
//                             fontSize: 17,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   static Widget _sectionTitle(String title) {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Text(
//         title,
//         style: TextStyle(
//           fontSize: 13,
//           letterSpacing: 1,
//           fontWeight: FontWeight.w700,
//           color: Theme.of(context).textTheme.bodySmall?.color,
//         ),
//       ),
//     );
//   }

//   static Widget _transactionRow(
//     String title,
//     String value, {
//     bool isBold = false,
//     bool isSmall = false,
//     Color valueColor = const Color(0xff111827),
//   }) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: isSmall ? 13 : (isBold ? 18 : 16),
//             fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
//             color: isSmall ? const Color(0xff6B7280) : const Color(0xff374151),
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: isSmall ? 13 : (isBold ? 18 : 16),
//             fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
//             color: valueColor,
//           ),
//         ),
//       ],
//     );
//   }
// }

// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:apay/service/api_service.dart';

// class ReviewPaymentScreen extends StatefulWidget {
//   final double amount;
//   final String currencySymbol;
//   final String recipientEmail;
//   final String recipientName;
//   final String? note;

//   const ReviewPaymentScreen({
//     super.key,
//     required this.amount,
//     required this.currencySymbol,
//     required this.recipientEmail,
//     required this.recipientName,
//     this.note,
//   });

//   @override
//   State<ReviewPaymentScreen> createState() => _ReviewPaymentScreenState();
// }

// class _ReviewPaymentScreenState extends State<ReviewPaymentScreen> {
//   final ApiService _apiService = ApiService();
//   bool _isProcessing = false;
//   String? _transactionId;
//   String? _errorMessage;
//   String _userEmail = '';
//   String? _userPassword;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   Future<void> _loadUserData() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _userEmail = prefs.getString('user_email') ?? '';
//     });
//   }

//   String _getInitials(String name) {
//     List<String> nameParts = name.split(' ');
//     if (nameParts.isEmpty) return '?';
//     if (nameParts.length == 1) return nameParts[0][0].toUpperCase();
//     return (nameParts[0][0] + nameParts[1][0]).toUpperCase();
//   }

//   Future<void> _showPasswordDialog() async {
//     final passwordController = TextEditingController();

//     return showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
// title: Row(
//           children: [
//             Icon(Icons.lock_outline, color: Theme.of(context).colorScheme.primary),
//             SizedBox(width: 10),
//             Text('Confirm Payment'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Enter your password to confirm payment of ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} to ${widget.recipientName}',
//               style: const TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: passwordController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: 'Password',
//                 hintText: 'Enter your password',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.lock),
//               ),
//               autofocus: true,
//               onSubmitted: (_) async {
//                 if (passwordController.text.isNotEmpty) {
//                   Navigator.pop(context);
//                   await _initiatePayment(passwordController.text);
//                 }
//               },
//             ),
//             if (_errorMessage != null) ...[
//               const SizedBox(height: 12),
//               Text(
//                 _errorMessage!,
//                 style: const TextStyle(color: Colors.red, fontSize: 12),
//               ),
//             ],
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               setState(() {
//                 _errorMessage = null;
//               });
//             },
// child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () async {
//               if (passwordController.text.isEmpty) {
//                 setState(() {
//                   _errorMessage = 'Please enter your password';
//                 });
//                 return;
//               }

//               Navigator.pop(context);
//               await _initiatePayment(passwordController.text);
//             },
//             child: const Text('Confirm'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _initiatePayment(String password) async {
//     setState(() {
//       _isProcessing = true;
//       _errorMessage = null;
//     });

//     try {
//       final result = await _apiService.sendMoney(
//         email: _userEmail,
//         password: password,
//         amount: widget.amount,
//         to: widget.recipientEmail,
//         remarks: widget.note ?? '',
//       );

//       print('📦 Send Money Result: $result');

//       // Extract transaction ID from response
//       // The API might return transaction_id in the response
//       String? transactionId;

//       // Try different possible field names
//       if (result.containsKey('transaction_id')) {
//         transactionId = result['transaction_id']?.toString();
//       } else if (result.containsKey('id')) {
//         transactionId = result['id']?.toString();
//       } else if (result.containsKey('transactionId')) {
//         transactionId = result['transactionId']?.toString();
//       } else if (result.containsKey('data') && result['data'] is Map) {
//         // If the data is nested
//         final data = result['data'] as Map;
//         transactionId =
//             data['transaction_id']?.toString() ?? data['id']?.toString();
//       }

//       setState(() {
//         _transactionId = transactionId;
//         _isProcessing = false;
//       });

//       if (_transactionId != null && _transactionId!.isNotEmpty) {
//         // Show OTP dialog
//         await _showOtpDialog();
//       } else {
//         // If no transaction ID, check if payment was successful anyway
//         if (result.containsKey('message') &&
//             result['message'] == 'transaction successfull') {
//           // Payment was successful without needing OTP
//           await _showPaymentSuccess('Payment successful');
//         } else {
//           throw Exception(
//             'No transaction ID received and payment status unknown',
//           );
//         }
//       }
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//         _errorMessage = e.toString().replaceAll('Exception: ', '');
//       });
//       _showPaymentError(_errorMessage!);
//     }
//   }

//   Future<void> _showOtpDialog() async {
//     final otpController = TextEditingController();

//     return showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
// title: Row(
//           children: [
//             Icon(Icons.sms_outlined, color: Theme.of(context).colorScheme.primary),
//             SizedBox(width: 10),
//             Text('Enter OTP'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'An OTP has been sent to your registered phone/email. Enter it below to confirm the transaction.',
//               style: TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: otpController,
//               keyboardType: TextInputType.number,
//               maxLength: 6,
//               decoration: const InputDecoration(
//                 labelText: 'OTP',
//                 hintText: 'Enter 6-digit OTP',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.sms),
//                 counterText: '',
//               ),
//               autofocus: true,
//               onSubmitted: (_) async {
//                 if (otpController.text.length == 6) {
//                   Navigator.pop(context);
//                   await _confirmPayment(otpController.text);
//                 }
//               },
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'For testing, use OTP: 369049',
//               style: TextStyle(fontSize: 12, color: Colors.grey),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
// child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () async {
//               if (otpController.text.length != 6) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Please enter a 6-digit OTP'),
//                     backgroundColor: Colors.orange,
//                   ),
//                 );
//                 return;
//               }

//               Navigator.pop(context);
//               await _confirmPayment(otpController.text);
//             },
//             child: const Text('Verify'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _confirmPayment(String otp) async {
//     if (_transactionId == null || _transactionId!.isEmpty) {
//       _showPaymentError('No transaction ID found');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final result = await _apiService.confirmPayment(
//         transactionId: _transactionId!,
//         otp: otp,
//       );

//       print('📦 Confirm Payment Result: $result');

//       setState(() {
//         _isProcessing = false;
//       });

//       await _showPaymentSuccess(result['message'] ?? 'Payment successful');
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//       });
//       _showPaymentError(e.toString().replaceAll('Exception: ', ''));
//     }
//   }

//   void _showPaymentError(String message) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         title: const Row(
//           children: [
//             Icon(Icons.error_outline, color: Colors.red),
//             SizedBox(width: 10),
//             Text('Payment Failed'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(message),
//             const SizedBox(height: 8),
//             const Text(
//               'Please try again.',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//             },
// child: Text('Close'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () {
//               Navigator.pop(context);
//               _showPasswordDialog();
//             },
//             child: const Text('Try Again'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _showPaymentSuccess(String message) async {
//     final prefs = await SharedPreferences.getInstance();
//     final transactions = prefs.getStringList('transactions') ?? [];

//     final transaction = {
//       'id': _transactionId ?? DateTime.now().millisecondsSinceEpoch.toString(),
//       'amount': widget.amount,
//       'currency': widget.currencySymbol,
//       'recipient_email': widget.recipientEmail,
//       'recipient_name': widget.recipientName,
//       'note': widget.note ?? '',
//       'date': DateTime.now().toIso8601String(),
//       'status': 'success',
//       'type': 'sent',
//     };

//     transactions.add(jsonEncode(transaction));
//     await prefs.setStringList('transactions', transactions);

//     if (!mounted) return;

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         title: const Row(
//           children: [
//             Icon(Icons.check_circle, color: Colors.green, size: 28),
//             SizedBox(width: 10),
//             Text('Payment Successful'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'You sent ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} to ${widget.recipientName}',
// style: TextStyle(fontSize: 14),
//             ),
// SizedBox(height: 8),
//             Text(
//               'Transaction ID: ${_transactionId ?? "N/A"}',
// style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
//             ),
//             if (widget.note != null && widget.note!.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(top: 8),
//                 child: Text(
//                   'Note: ${widget.note}',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Theme.of(context).textTheme.bodySmall?.color,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: const Text('Done'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xffF5F5F5),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 12,
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         GestureDetector(
//                           onTap: () => Navigator.pop(context),
//                           child: Container(
//                             width: 42,
//                             height: 42,
// decoration: BoxDecoration(
//                               color: Color(0xffEEEEEE),
//                               shape: BoxShape.circle,
//                             ),
//                             child: Icon(
//                               Icons.arrow_back,
//                               color: Theme.of(context).textTheme.titleMedium?.color,
//                             ),
//                           ),
//                         ),
// Expanded(
//                           child: Center(
//                             child: Text(
//                               'Review Payment',
//                               style: TextStyle(
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.w700,
//                                 color: Theme.of(context).textTheme.titleMedium?.color,
//                               ),
//                             ),
//                           ),
//                         ),
// SizedBox(width: 42),
//                       ],
//                     ),
// SizedBox(height: 40),
//                     Container(
//                       width: 68,
//                       height: 68,
//                       decoration: BoxDecoration(
//                         color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Center(
//                         child: Text(
//                           _getInitials(widget.recipientName),
//                           style: TextStyle(
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Theme.of(context).colorScheme.primary,
//                           ),
//                         ),
//                       ),
//                     ),
// SizedBox(height: 18),
//                     Text(
//                       'Sending to ${widget.recipientName}',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Theme.of(context).textTheme.bodySmall?.color,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       widget.recipientEmail,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: Color(0xff9CA3AF),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                       style: const TextStyle(
//                         fontSize: 52,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xff0F172A),
//                       ),
//                     ),
//                     const SizedBox(height: 34),
//                     Divider(color: Colors.grey.shade300),
//                     const SizedBox(height: 28),
//                     _sectionTitle('PAYMENT METHOD'),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: const Color(0xffF1F5F9),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: 52,
//                             height: 36,
//                             decoration: BoxDecoration(
//                               color: const Color(0xff0057B8),
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 'USD',
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                             ),
//                           ),
// SizedBox(width: 12),
// Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'AmejPay Balance',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: Theme.of(context).textTheme.titleMedium?.color,
//                                   ),
//                                 ),
//                                 Text(
//                                   'Available',
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: Theme.of(context).textTheme.bodySmall?.color,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Icon(Icons.check_circle, color: Colors.green),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     _sectionTitle('TRANSACTION DETAILS'),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Column(
//                         children: [
//                           _transactionRow(
//                             'Amount',
//                             '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                           ),
//                           const SizedBox(height: 12),
//                           _transactionRow(
//                             'Transfer Fee',
//                             'Free',
//                             isSmall: true,
//                           ),
//                           const Divider(height: 24),
//                           _transactionRow(
//                             'Total',
//                             '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                             isBold: true,
//                           ),
//                         ],
//                       ),
//                     ),
//                     if (widget.note != null && widget.note!.isNotEmpty) ...[
//                       const SizedBox(height: 16),
//                       _sectionTitle('NOTE'),
//                       const SizedBox(height: 12),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           widget.note!,
//                           style: const TextStyle(
//                             fontSize: 14,
//                             color: Color(0xff374151),
//                           ),
//                         ),
//                       ),
//                     ],
//                     const SizedBox(height: 32),
//                   ],
//                 ),
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.all(24),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 52,
//                 child: ElevatedButton(
//                   onPressed: _isProcessing ? null : _showPasswordDialog,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Theme.of(context).colorScheme.primary,
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     disabledBackgroundColor: const Color(0xffCBD5E1),
//                   ),
//                   child: _isProcessing
//                       ? const SizedBox(
//                           width: 24,
//                           height: 24,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                               Colors.white,
//                             ),
//                           ),
//                         )
//                       : Text(
//                           'Send ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} →',
//                           style: const TextStyle(
//                             fontSize: 17,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   static Widget _sectionTitle(String title) {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Text(
//         title,
//         style: TextStyle(
//           fontSize: 13,
//           letterSpacing: 1,
//           fontWeight: FontWeight.w700,
//           color: Theme.of(context).textTheme.bodySmall?.color,
//         ),
//       ),
//     );
//   }

//   static Widget _transactionRow(
//     String title,
//     String value, {
//     bool isBold = false,
//     bool isSmall = false,
//     Color valueColor = const Color(0xff111827),
//   }) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: isSmall ? 13 : (isBold ? 18 : 16),
//             fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
//             color: isSmall ? const Color(0xff6B7280) : const Color(0xff374151),
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: isSmall ? 13 : (isBold ? 18 : 16),
//             fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
//             color: valueColor,
//           ),
//         ),
//       ],
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:apay/service/api_service.dart';
// import 'dart:convert';

// class ReviewPaymentScreen extends StatefulWidget {
//   final double amount;
//   final String currencySymbol;
//   final String recipientEmail;
//   final String recipientName;
//   final String? note;

//   const ReviewPaymentScreen({
//     super.key,
//     required this.amount,
//     required this.currencySymbol,
//     required this.recipientEmail,
//     required this.recipientName,
//     this.note,
//   });

//   @override
//   State<ReviewPaymentScreen> createState() => _ReviewPaymentScreenState();
// }

// class _ReviewPaymentScreenState extends State<ReviewPaymentScreen> {
//   final ApiService _apiService = ApiService();
//   bool _isProcessing = false;
//   String? _transactionId;
//   String? _errorMessage;
//   String _userEmail = '';

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   Future<void> _loadUserData() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _userEmail = prefs.getString('user_email') ?? '';
//     });
//   }

//   String _getInitials(String name) {
//     List<String> nameParts = name.split(' ');
//     if (nameParts.isEmpty) return '?';
//     if (nameParts.length == 1) return nameParts[0][0].toUpperCase();
//     return (nameParts[0][0] + nameParts[1][0]).toUpperCase();
//   }

//   Future<void> _showPasswordDialog() async {
//     final passwordController = TextEditingController();

//     return showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
// title: Row(
//           children: [
//             Icon(Icons.lock_outline, color: Theme.of(context).colorScheme.primary),
//             SizedBox(width: 10),
//             Text('Confirm Payment'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Enter your password to confirm payment of ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} to ${widget.recipientName}',
//               style: const TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: passwordController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: 'Password',
//                 hintText: 'Enter your password',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.lock),
//               ),
//               autofocus: true,
//               onSubmitted: (_) async {
//                 if (passwordController.text.isNotEmpty) {
//                   Navigator.pop(context);
//                   await _initiatePayment(passwordController.text);
//                 }
//               },
//             ),
//             if (_errorMessage != null) ...[
//               const SizedBox(height: 12),
//               Text(
//                 _errorMessage!,
//                 style: const TextStyle(color: Colors.red, fontSize: 12),
//               ),
//             ],
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               setState(() {
//                 _errorMessage = null;
//               });
//             },
// child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () async {
//               if (passwordController.text.isEmpty) {
//                 setState(() {
//                   _errorMessage = 'Please enter your password';
//                 });
//                 return;
//               }

//               Navigator.pop(context);
//               await _initiatePayment(passwordController.text);
//             },
//             child: const Text('Confirm'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _initiatePayment(String password) async {
//     setState(() {
//       _isProcessing = true;
//       _errorMessage = null;
//     });

//     try {
//       final result = await _apiService.sendMoney(
//         email: _userEmail,
//         password: password,
//         amount: widget.amount,
//         to: widget.recipientEmail,
//         remarks: widget.note ?? '',
//       );

//       print('📦 Send Money Result: $result');

//       // Extract transaction ID from response
//       String? transactionId;

//       // Check if the response indicates OTP is required
//       if (result.containsKey('message') &&
//           result['message'] == 'add otp code') {
//         // Extract transaction ID - the API returns it as 'transaction'
//         if (result.containsKey('transaction')) {
//           transactionId = result['transaction']?.toString();
//         } else if (result.containsKey('transaction_id')) {
//           transactionId = result['transaction_id']?.toString();
//         } else if (result.containsKey('id')) {
//           transactionId = result['id']?.toString();
//         }

//         print('🔑 Transaction ID extracted: $transactionId');

//         setState(() {
//           _transactionId = transactionId;
//           _isProcessing = false;
//         });

//         if (_transactionId != null && _transactionId!.isNotEmpty) {
//           // Show OTP dialog for confirmation
//           await _showOtpDialog();
//         } else {
//           throw Exception('No transaction ID received. Please try again.');
//         }
//       } else if (result.containsKey('message') &&
//           result['message'] == 'transaction successfull') {
//         // Payment was successful without needing OTP
//         setState(() {
//           _isProcessing = false;
//         });
//         await _showPaymentSuccess('Payment successful');
//       } else {
//         // Check if there's a success message without OTP requirement
//         if (result.containsKey('status') && result['status'] == 'success') {
//           setState(() {
//             _isProcessing = false;
//           });
//           await _showPaymentSuccess(result['message'] ?? 'Payment successful');
//         } else {
//           setState(() {
//             _isProcessing = false;
//           });
//           throw Exception(
//             result['message'] ?? 'Payment failed. Please try again.',
//           );
//         }
//       }
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//         _errorMessage = e.toString().replaceAll('Exception: ', '');
//       });
//       _showPaymentError(_errorMessage!);
//     }
//   }

//   Future<void> _showOtpDialog() async {
//     final otpController = TextEditingController();

//     return showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
// title: Row(
//           children: [
//             Icon(Icons.sms_outlined, color: Theme.of(context).colorScheme.primary),
//             SizedBox(width: 10),
//             Text('Enter OTP'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'An OTP has been sent to your registered phone/email. Enter it below to confirm the transaction.',
//               style: TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: otpController,
//               keyboardType: TextInputType.number,
//               maxLength: 6,
//               decoration: const InputDecoration(
//                 labelText: 'OTP',
//                 hintText: 'Enter 6-digit OTP',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.sms),
//                 counterText: '',
//               ),
//               autofocus: true,
//               onSubmitted: (_) async {
//                 if (otpController.text.length == 6) {
//                   Navigator.pop(context);
//                   await _confirmPayment(otpController.text);
//                 }
//               },
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'For testing, use OTP: 369049',
//               style: TextStyle(fontSize: 12, color: Colors.grey),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               // Go back to review screen
//               Navigator.pop(context);
//             },
// child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () async {
//               if (otpController.text.length != 6) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Please enter a 6-digit OTP'),
//                     backgroundColor: Colors.orange,
//                   ),
//                 );
//                 return;
//               }

//               Navigator.pop(context);
//               await _confirmPayment(otpController.text);
//             },
//             child: const Text('Verify'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _confirmPayment(String otp) async {
//     if (_transactionId == null || _transactionId!.isEmpty) {
//       _showPaymentError('No transaction ID found');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final result = await _apiService.confirmPayment(
//         transactionId: _transactionId!,
//         otp: otp,
//       );

//       print('📦 Confirm Payment Result: $result');

//       setState(() {
//         _isProcessing = false;
//       });

//       if (result.containsKey('message') &&
//           result['message'] == 'transaction successfull') {
//         await _showPaymentSuccess('Payment successful');
//       } else {
//         await _showPaymentSuccess(result['message'] ?? 'Payment successful');
//       }
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//       });
//       _showPaymentError(e.toString().replaceAll('Exception: ', ''));
//     }
//   }

//   void _showPaymentError(String message) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         title: const Row(
//           children: [
//             Icon(Icons.error_outline, color: Colors.red),
//             SizedBox(width: 10),
//             Text('Payment Failed'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(message),
//             const SizedBox(height: 8),
//             const Text(
//               'Please try again.',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//             },
// child: Text('Close'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () {
//               Navigator.pop(context);
//               _showPasswordDialog();
//             },
//             child: const Text('Try Again'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _showPaymentSuccess(String message) async {
//     final prefs = await SharedPreferences.getInstance();
//     final transactions = prefs.getStringList('transactions') ?? [];

//     final transaction = {
//       'id': _transactionId ?? DateTime.now().millisecondsSinceEpoch.toString(),
//       'amount': widget.amount,
//       'currency': widget.currencySymbol,
//       'recipient_email': widget.recipientEmail,
//       'recipient_name': widget.recipientName,
//       'note': widget.note ?? '',
//       'date': DateTime.now().toIso8601String(),
//       'status': 'success',
//       'type': 'sent',
//     };

//     transactions.add(jsonEncode(transaction));
//     await prefs.setStringList('transactions', transactions);

//     if (!mounted) return;

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         title: const Row(
//           children: [
//             Icon(Icons.check_circle, color: Colors.green, size: 28),
//             SizedBox(width: 10),
//             Text('Payment Successful'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'You sent ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} to ${widget.recipientName}',
// style: TextStyle(fontSize: 14),
//             ),
// SizedBox(height: 8),
//             Text(
//               'Transaction ID: ${_transactionId ?? "N/A"}',
// style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
//             ),
//             if (widget.note != null && widget.note!.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(top: 8),
//                 child: Text(
//                   'Note: ${widget.note}',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Theme.of(context).textTheme.bodySmall?.color,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: const Text('Done'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xffF5F5F5),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 12,
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         GestureDetector(
//                           onTap: () => Navigator.pop(context),
//                           child: Container(
//                             width: 42,
//                             height: 42,
// decoration: BoxDecoration(
//                               color: Color(0xffEEEEEE),
//                               shape: BoxShape.circle,
//                             ),
//                             child: Icon(
//                               Icons.arrow_back,
//                               color: Theme.of(context).textTheme.titleMedium?.color,
//                             ),
//                           ),
//                         ),
// Expanded(
//                           child: Center(
//                             child: Text(
//                               'Review Payment',
//                               style: TextStyle(
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.w700,
//                                 color: Theme.of(context).textTheme.titleMedium?.color,
//                               ),
//                             ),
//                           ),
//                         ),
// SizedBox(width: 42),
//                       ],
//                     ),
// SizedBox(height: 40),
//                     Container(
//                       width: 68,
//                       height: 68,
//                       decoration: BoxDecoration(
//                         color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Center(
//                         child: Text(
//                           _getInitials(widget.recipientName),
//                           style: TextStyle(
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Theme.of(context).colorScheme.primary,
//                           ),
//                         ),
//                       ),
//                     ),
// SizedBox(height: 18),
//                     Text(
//                       'Sending to ${widget.recipientName}',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Theme.of(context).textTheme.bodySmall?.color,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       widget.recipientEmail,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: Color(0xff9CA3AF),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                       style: const TextStyle(
//                         fontSize: 52,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xff0F172A),
//                       ),
//                     ),
//                     const SizedBox(height: 34),
//                     Divider(color: Colors.grey.shade300),
//                     const SizedBox(height: 28),
//                     _sectionTitle('PAYMENT METHOD'),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: const Color(0xffF1F5F9),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: 52,
//                             height: 36,
//                             decoration: BoxDecoration(
//                               color: const Color(0xff0057B8),
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 'USD',
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                             ),
//                           ),
// SizedBox(width: 12),
// Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'AmejPay Balance',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: Theme.of(context).textTheme.titleMedium?.color,
//                                   ),
//                                 ),
//                                 Text(
//                                   'Available',
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: Theme.of(context).textTheme.bodySmall?.color,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Icon(Icons.check_circle, color: Colors.green),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     _sectionTitle('TRANSACTION DETAILS'),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Column(
//                         children: [
//                           _transactionRow(
//                             'Amount',
//                             '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                           ),
//                           const SizedBox(height: 12),
//                           _transactionRow(
//                             'Transfer Fee',
//                             'Free',
//                             isSmall: true,
//                           ),
//                           const Divider(height: 24),
//                           _transactionRow(
//                             'Total',
//                             '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                             isBold: true,
//                           ),
//                         ],
//                       ),
//                     ),
//                     if (widget.note != null && widget.note!.isNotEmpty) ...[
//                       const SizedBox(height: 16),
//                       _sectionTitle('NOTE'),
//                       const SizedBox(height: 12),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           widget.note!,
//                           style: const TextStyle(
//                             fontSize: 14,
//                             color: Color(0xff374151),
//                           ),
//                         ),
//                       ),
//                     ],
//                     const SizedBox(height: 32),
//                   ],
//                 ),
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.all(24),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 52,
//                 child: ElevatedButton(
//                   onPressed: _isProcessing ? null : _showPasswordDialog,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Theme.of(context).colorScheme.primary,
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     disabledBackgroundColor: const Color(0xffCBD5E1),
//                   ),
//                   child: _isProcessing
//                       ? const SizedBox(
//                           width: 24,
//                           height: 24,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                               Colors.white,
//                             ),
//                           ),
//                         )
//                       : Text(
//                           'Send ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} →',
//                           style: const TextStyle(
//                             fontSize: 17,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   static Widget _sectionTitle(String title) {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Text(
//         title,
//         style: TextStyle(
//           fontSize: 13,
//           letterSpacing: 1,
//           fontWeight: FontWeight.w700,
//           color: Theme.of(context).textTheme.bodySmall?.color,
//         ),
//       ),
//     );
//   }

//   static Widget _transactionRow(
//     String title,
//     String value, {
//     bool isBold = false,
//     bool isSmall = false,
//     Color valueColor = const Color(0xff111827),
//   }) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: isSmall ? 13 : (isBold ? 18 : 16),
//             fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
//             color: isSmall ? const Color(0xff6B7280) : const Color(0xff374151),
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: isSmall ? 13 : (isBold ? 18 : 16),
//             fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
//             color: valueColor,
//           ),
//         ),
//       ],
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:apay/service/api_service.dart';
// import 'dart:convert';

// class ReviewPaymentScreen extends StatefulWidget {
//   final double amount;
//   final String currencySymbol;
//   final String recipientEmail;
//   final String recipientName;
//   final String? note;

//   const ReviewPaymentScreen({
//     super.key,
//     required this.amount,
//     required this.currencySymbol,
//     required this.recipientEmail,
//     required this.recipientName,
//     this.note,
//   });

//   @override
//   State<ReviewPaymentScreen> createState() => _ReviewPaymentScreenState();
// }

// class _ReviewPaymentScreenState extends State<ReviewPaymentScreen> {
//   final ApiService _apiService = ApiService();
//   bool _isProcessing = false;
//   String? _transactionId;
//   String? _errorMessage;

//   String _getInitials(String name) {
//     List<String> nameParts = name.split(' ');
//     if (nameParts.isEmpty) return '?';
//     if (nameParts.length == 1) return nameParts[0][0].toUpperCase();
//     return (nameParts[0][0] + nameParts[1][0]).toUpperCase();
//   }

//   Future<void> _initiatePayment() async {
//     setState(() {
//       _isProcessing = true;
//       _errorMessage = null;
//     });

//     try {
//       final result = await _apiService.sendMoney(
//         amount: widget.amount,
//         to: widget.recipientEmail,
//         remarks: widget.note ?? '',
//       );

//       print('📦 Send Money Result: $result');

//       // Extract transaction ID from response
//       String? transactionId;

//       // Check if the response indicates OTP is required
//       if (result.containsKey('message') &&
//           result['message'] == 'add otp code') {
//         // Extract transaction ID - the API returns it as 'transaction'
//         if (result.containsKey('transaction')) {
//           transactionId = result['transaction']?.toString();
//         } else if (result.containsKey('transaction_id')) {
//           transactionId = result['transaction_id']?.toString();
//         }

//         print('🔑 Transaction ID extracted: $transactionId');

//         setState(() {
//           _transactionId = transactionId;
//           _isProcessing = false;
//         });

//         if (_transactionId != null && _transactionId!.isNotEmpty) {
//           // Show OTP dialog for confirmation
//           await _showOtpDialog();
//         } else {
//           throw Exception('No transaction ID received. Please try again.');
//         }
//       } else if (result.containsKey('message') &&
//           result['message'] == 'transaction successfull') {
//         // Payment was successful without needing OTP
//         setState(() {
//           _isProcessing = false;
//         });
//         await _showPaymentSuccess('Payment successful');
//       } else {
//         setState(() {
//           _isProcessing = false;
//         });
//         throw Exception(
//           result['message'] ?? 'Payment failed. Please try again.',
//         );
//       }
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//         _errorMessage = e.toString().replaceAll('Exception: ', '');
//       });
//       _showPaymentError(_errorMessage!);
//     }
//   }

//   Future<void> _showOtpDialog() async {
//     final otpController = TextEditingController();

//     return showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
// title: Row(
//           children: [
//             Icon(Icons.sms_outlined, color: Theme.of(context).colorScheme.primary),
//             SizedBox(width: 10),
//             Text('Enter OTP'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'An OTP has been sent to your registered phone/email. Enter it below to confirm the transaction.',
//               style: TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: otpController,
//               keyboardType: TextInputType.number,
//               maxLength: 6,
//               decoration: const InputDecoration(
//                 labelText: 'OTP',
//                 hintText: 'Enter 6-digit OTP',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.sms),
//                 counterText: '',
//               ),
//               autofocus: true,
//               onSubmitted: (_) async {
//                 if (otpController.text.length == 6) {
//                   Navigator.pop(context);
//                   await _confirmPayment(otpController.text);
//                 }
//               },
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'For testing, use OTP: 369049',
//               style: TextStyle(fontSize: 12, color: Colors.grey),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               // Go back to review screen
//               Navigator.pop(context);
//             },
// child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () async {
//               if (otpController.text.length != 6) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Please enter a 6-digit OTP'),
//                     backgroundColor: Colors.orange,
//                   ),
//                 );
//                 return;
//               }

//               Navigator.pop(context);
//               await _confirmPayment(otpController.text);
//             },
//             child: const Text('Verify'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _confirmPayment(String otp) async {
//     if (_transactionId == null || _transactionId!.isEmpty) {
//       _showPaymentError('No transaction ID found');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final result = await _apiService.confirmPayment(
//         transactionId: _transactionId!,
//         otp: otp,
//       );

//       print('📦 Confirm Payment Result: $result');

//       setState(() {
//         _isProcessing = false;
//       });

//       if (result.containsKey('message') &&
//           result['message'] == 'transaction successfull') {
//         await _showPaymentSuccess('Payment successful');
//       } else {
//         await _showPaymentSuccess(result['message'] ?? 'Payment successful');
//       }
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//       });
//       _showPaymentError(e.toString().replaceAll('Exception: ', ''));
//     }
//   }

//   void _showPaymentError(String message) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         title: const Row(
//           children: [
//             Icon(Icons.error_outline, color: Colors.red),
//             SizedBox(width: 10),
//             Text('Payment Failed'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(message),
//             const SizedBox(height: 8),
//             const Text(
//               'Please try again.',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//             },
// child: Text('Close'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () {
//               Navigator.pop(context);
//               _initiatePayment();
//             },
//             child: const Text('Try Again'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _showPaymentSuccess(String message) async {
//     final prefs = await SharedPreferences.getInstance();
//     final transactions = prefs.getStringList('transactions') ?? [];

//     final transaction = {
//       'id': _transactionId ?? DateTime.now().millisecondsSinceEpoch.toString(),
//       'amount': widget.amount,
//       'currency': widget.currencySymbol,
//       'recipient_email': widget.recipientEmail,
//       'recipient_name': widget.recipientName,
//       'note': widget.note ?? '',
//       'date': DateTime.now().toIso8601String(),
//       'status': 'success',
//       'type': 'sent',
//     };

//     transactions.add(jsonEncode(transaction));
//     await prefs.setStringList('transactions', transactions);

//     if (!mounted) return;

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         title: const Row(
//           children: [
//             Icon(Icons.check_circle, color: Colors.green, size: 28),
//             SizedBox(width: 10),
//             Text('Payment Successful'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'You sent ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} to ${widget.recipientName}',
// style: TextStyle(fontSize: 14),
//             ),
// SizedBox(height: 8),
//             Text(
//               'Transaction ID: ${_transactionId ?? "N/A"}',
// style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
//             ),
//             if (widget.note != null && widget.note!.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(top: 8),
//                 child: Text(
//                   'Note: ${widget.note}',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Theme.of(context).textTheme.bodySmall?.color,
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: const Text('Done'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xffF5F5F5),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 12,
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         GestureDetector(
//                           onTap: () => Navigator.pop(context),
//                           child: Container(
//                             width: 42,
//                             height: 42,
// decoration: BoxDecoration(
//                               color: Color(0xffEEEEEE),
//                               shape: BoxShape.circle,
//                             ),
//                             child: Icon(
//                               Icons.arrow_back,
//                               color: Theme.of(context).textTheme.titleMedium?.color,
//                             ),
//                           ),
//                         ),
// Expanded(
//                           child: Center(
//                             child: Text(
//                               'Review Payment',
//                               style: TextStyle(
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.w700,
//                                 color: Theme.of(context).textTheme.titleMedium?.color,
//                               ),
//                             ),
//                           ),
//                         ),
// SizedBox(width: 42),
//                       ],
//                     ),
// SizedBox(height: 40),
//                     Container(
//                       width: 68,
//                       height: 68,
//                       decoration: BoxDecoration(
//                         color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Center(
//                         child: Text(
//                           _getInitials(widget.recipientName),
//                           style: TextStyle(
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Theme.of(context).colorScheme.primary,
//                           ),
//                         ),
//                       ),
//                     ),
// SizedBox(height: 18),
//                     Text(
//                       'Sending to ${widget.recipientName}',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Theme.of(context).textTheme.bodySmall?.color,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       widget.recipientEmail,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: Color(0xff9CA3AF),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                       style: const TextStyle(
//                         fontSize: 52,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xff0F172A),
//                       ),
//                     ),
//                     const SizedBox(height: 34),
//                     Divider(color: Colors.grey.shade300),
//                     const SizedBox(height: 28),
//                     _sectionTitle('PAYMENT METHOD'),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: const Color(0xffF1F5F9),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: 52,
//                             height: 36,
//                             decoration: BoxDecoration(
//                               color: const Color(0xff0057B8),
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 'USD',
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                             ),
//                           ),
// SizedBox(width: 12),
// Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'AmejPay Balance',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: Theme.of(context).textTheme.titleMedium?.color,
//                                   ),
//                                 ),
//                                 Text(
//                                   'Available',
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: Theme.of(context).textTheme.bodySmall?.color,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Icon(Icons.check_circle, color: Colors.green),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     _sectionTitle('TRANSACTION DETAILS'),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Column(
//                         children: [
//                           _transactionRow(
//                             'Amount',
//                             '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                           ),
//                           const SizedBox(height: 12),
//                           _transactionRow(
//                             'Transfer Fee',
//                             'Free',
//                             isSmall: true,
//                           ),
//                           const Divider(height: 24),
//                           _transactionRow(
//                             'Total',
//                             '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
//                             isBold: true,
//                           ),
//                         ],
//                       ),
//                     ),
//                     if (widget.note != null && widget.note!.isNotEmpty) ...[
//                       const SizedBox(height: 16),
//                       _sectionTitle('NOTE'),
//                       const SizedBox(height: 12),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           widget.note!,
//                           style: const TextStyle(
//                             fontSize: 14,
//                             color: Color(0xff374151),
//                           ),
//                         ),
//                       ),
//                     ],
//                     const SizedBox(height: 32),
//                   ],
//                 ),
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.all(24),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 52,
//                 child: ElevatedButton(
//                   onPressed: _isProcessing ? null : _initiatePayment,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Theme.of(context).colorScheme.primary,
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     disabledBackgroundColor: const Color(0xffCBD5E1),
//                   ),
//                   child: _isProcessing
//                       ? const SizedBox(
//                           width: 24,
//                           height: 24,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                               Colors.white,
//                             ),
//                           ),
//                         )
//                       : Text(
//                           'Send ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} →',
//                           style: const TextStyle(
//                             fontSize: 17,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   static Widget _sectionTitle(String title) {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Text(
//         title,
//         style: TextStyle(
//           fontSize: 13,
//           letterSpacing: 1,
//           fontWeight: FontWeight.w700,
//           color: Theme.of(context).textTheme.bodySmall?.color,
//         ),
//       ),
//     );
//   }

//   static Widget _transactionRow(
//     String title,
//     String value, {
//     bool isBold = false,
//     bool isSmall = false,
//     Color valueColor = const Color(0xff111827),
//   }) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: isSmall ? 13 : (isBold ? 18 : 16),
//             fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
//             color: isSmall ? const Color(0xff6B7280) : const Color(0xff374151),
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: isSmall ? 13 : (isBold ? 18 : 16),
//             fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
//             color: valueColor,
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:apay/view/home_screen.dart';
import 'package:apay/view/navigation_screens/home_content.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apay/service/api_service.dart';
import 'dart:convert';

class ReviewPaymentScreen extends StatefulWidget {
  final double amount;
  final String currencySymbol;
  final String recipientEmail;
  final String recipientName;
  final String? note;

 ReviewPaymentScreen({
    super.key,
    required this.amount,
    required this.currencySymbol,
    required this.recipientEmail,
    required this.recipientName,
    this.note,
  });

  @override
  State<ReviewPaymentScreen> createState() => _ReviewPaymentScreenState();
}

class _ReviewPaymentScreenState extends State<ReviewPaymentScreen> {
  final ApiService _apiService = ApiService();
  bool _isProcessing = false;
  String? _transactionId;
  String? _errorMessage;

  String _getInitials(String name) {
    if (name.isEmpty) return '?';

    List<String> nameParts = name.trim().split(' ');
    if (nameParts.isEmpty) return '?';
    if (nameParts.length == 1) {
      // If only one part, take first character
      return nameParts[0].isNotEmpty ? nameParts[0][0].toUpperCase() : '?';
    }
    // Take first character of first and last name
    String first = nameParts[0].isNotEmpty ? nameParts[0][0].toUpperCase() : '';
    String last = nameParts[1].isNotEmpty ? nameParts[1][0].toUpperCase() : '';
    return first + last;
  }

  Future<void> _initiatePayment() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.sendMoney(
        amount: widget.amount,
        to: widget.recipientEmail,
        remarks: widget.note ?? '',
      );

      print('📦 Send Money Result: $result');

      // Extract transaction ID from response
      String? transactionId;

      // Check if the response indicates OTP is required
      if (result.containsKey('message') &&
          result['message'] == 'add otp code') {
        // Extract transaction ID - the API returns it as 'transaction'
        if (result.containsKey('transaction')) {
          transactionId = result['transaction']?.toString();
        } else if (result.containsKey('transaction_id')) {
          transactionId = result['transaction_id']?.toString();
        }

        print('🔑 Transaction ID extracted: $transactionId');

        setState(() {
          _transactionId = transactionId;
          _isProcessing = false;
        });

        if (_transactionId != null && _transactionId!.isNotEmpty) {
          // Show OTP dialog for confirmation
          await _showOtpDialog();
        } else {
          throw Exception('No transaction ID received. Please try again.');
        }
      } else if (result.containsKey('message') &&
          result['message'] == 'transaction successfull') {
        // Payment was successful without needing OTP
        setState(() {
          _isProcessing = false;
        });
        await _showPaymentSuccess('Payment successful');
      } else {
        setState(() {
          _isProcessing = false;
        });
        throw Exception(
          result['message'] ?? 'Payment failed. Please try again.',
        );
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
      _showPaymentError(_errorMessage!);
    }
  }

  Future<void> _showOtpDialog() async {
    final otpController = TextEditingController();

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
 title: Row(
          children: [
            Icon(Icons.sms_outlined, color: Theme.of(context).colorScheme.primary),
            SizedBox(width: 10),
            Text('Enter OTP'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'An OTP has been sent to your registered phone/email. Enter it below to confirm the transaction.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'OTP',
                hintText: 'Enter 6-digit OTP',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.sms),
                counterText: '',
              ),
              autofocus: true,
              onSubmitted: (_) async {
                if (otpController.text.length == 6) {
                  Navigator.pop(context);
                  await _confirmPayment(otpController.text);
                }
              },
            ),
            const SizedBox(height: 8),
           
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Go back to review screen
              Navigator.pop(context);
            },
 child: Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () async {
              if (otpController.text.length != 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a 6-digit OTP'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }

              Navigator.pop(context);
              await _confirmPayment(otpController.text);
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmPayment(String otp) async {
    if (_transactionId == null || _transactionId!.isEmpty) {
      _showPaymentError('No transaction ID found');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final result = await _apiService.confirmPayment(
        transactionId: _transactionId!,
        otp: otp,
      );

      print('📦 Confirm Payment Result: $result');

      setState(() {
        _isProcessing = false;
      });

      if (result.containsKey('message') &&
          result['message'] == 'transaction successfull') {
        await _showPaymentSuccess('Payment successful');
      } else {
        await _showPaymentSuccess(result['message'] ?? 'Payment successful');
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showPaymentError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  void _showPaymentError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
 title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 10),
            Text('Payment Failed'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 8),
            const Text(
              'Please try again.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
 child: Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () {
              Navigator.pop(context);
              _initiatePayment();
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPaymentSuccess(String message) async {
    final prefs = await SharedPreferences.getInstance();
    final transactions = prefs.getStringList('transactions') ?? [];

    final transaction = {
      'id': _transactionId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      'amount': widget.amount,
      'currency': widget.currencySymbol,
      'recipient_email': widget.recipientEmail,
      'recipient_name': widget.recipientName,
      'note': widget.note ?? '',
      'date': DateTime.now().toIso8601String(),
      'status': 'success',
      'type': 'sent',
    };

    transactions.add(jsonEncode(transaction));
    await prefs.setStringList('transactions', transactions);

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
 title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('Payment Successful'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You sent ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} to ${widget.recipientName}',
 style: TextStyle(fontSize: 14),
            ),
 SizedBox(height: 8),
            Text(
              'Transaction ID: ${_transactionId ?? "N/A"}',
 style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
            ),
            if (widget.note != null && widget.note!.isNotEmpty)
              Padding(
 padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Note: ${widget.note}',
 style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
//        Navigator.pushAndRemoveUntil(
//   context,
//   MaterialPageRoute(builder: (context) => WalletHomeScreen()),
//   (Route<dynamic> route) => false, // Clears the entire navigation stack
// );


     Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                HomeScreen()));
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
 backgroundColor: Color(0xffF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
 padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 42,
                            height: 42,
 decoration: BoxDecoration(
                              color: Color(0xffEEEEEE),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_back,
                              color: Theme.of(context).textTheme.titleMedium?.color,
                            ),
                          ),
                        ),
 Expanded(
                          child: Center(
                            child: Text(
                              'Review Payment',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).textTheme.titleMedium?.color,
                              ),
                            ),
                          ),
                        ),
 SizedBox(width: 42),
                      ],
                    ),
 SizedBox(height: 40),
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          _getInitials(widget.recipientName),
 style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
 SizedBox(height: 18),
                    Text(
                      widget.recipientName.isNotEmpty
                          ? 'Sending to ${widget.recipientName}'
                          : 'Sending to ${widget.recipientEmail}',
 style: TextStyle(
                        fontSize: 18,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
 SizedBox(height: 6),
                    Text(
                      widget.recipientEmail,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xff9CA3AF),
                      ),
                    ),
 SizedBox(height: 10),
                    Text(
                      '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
 style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff0F172A),
                      ),
                    ),
 SizedBox(height: 34),
                    Divider(color: Theme.of(context).colorScheme.outlineVariant),
 SizedBox(height: 28),
                    _sectionTitle('PAYMENT METHOD', color: Theme.of(context).textTheme.bodySmall?.color),
 SizedBox(height: 12),
                    Container(
 padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xff0057B8),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Center(
                              child: Text(
                                'USD',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
 SizedBox(width: 12),
 Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AmejPay Balance',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).textTheme.titleMedium?.color,
                                  ),
                                ),
                                Text(
                                  'Available',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context).textTheme.bodySmall?.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.check_circle, color: Colors.green),
                        ],
                      ),
                    ),
 SizedBox(height: 24),
                    _sectionTitle('TRANSACTION DETAILS', color: Theme.of(context).textTheme.bodySmall?.color),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          _transactionRow(
                            'Amount',
                            '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
                          ),
                          const SizedBox(height: 12),
                          _transactionRow(
                            'Transfer Fee',
                            'Free',
                            isSmall: true,
                          ),
 Divider(height: 24),
                          _transactionRow(
                            'Total',
                            '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                    if (widget.note != null && widget.note!.isNotEmpty) ...[
 SizedBox(height: 16),
                      _sectionTitle('NOTE', color: Theme.of(context).textTheme.bodySmall?.color),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.note!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xff374151),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            Container(
 padding: EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _initiatePayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
 disabledBackgroundColor: Theme.of(context).colorScheme.outline,
                  ),
                  child: _isProcessing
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
                          'Send ${widget.currencySymbol}${widget.amount.toStringAsFixed(2)} →',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _sectionTitle(String title, {Color? color}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
 style: TextStyle(
          fontSize: 13,
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
          color: color ?? const Color(0xff6B7280),
        ),
      ),
    );
  }

  static Widget _transactionRow(
    String title,
    String value, {
    bool isBold = false,
    bool isSmall = false,
    Color valueColor = const Color(0xff111827),
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isSmall ? 13 : (isBold ? 18 : 16),
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: isSmall ? const Color(0xff6B7280) : const Color(0xff374151),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isSmall ? 13 : (isBold ? 18 : 16),
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
