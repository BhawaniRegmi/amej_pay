// // otp_screen.dart - Fixed resend OTP with proper headers and countdown
// import 'dart:async';

// import 'package:apay/view/auth/forget_password.dart';
// import 'package:apay/view/home_screen.dart';
// import 'package:apay/view/login_screen.dart';
// import 'package:apay/view/sign_up.dart';
// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class OTPScreen extends StatefulWidget {
//   final String email;
//   final bool isRegistration;
//   final Map<String, dynamic>? userData;
//   final String? sessionCookie;
//   final DateTime? otpSentTime;

//   const OTPScreen({
//     super.key,
//     required this.email,
//     this.isRegistration = false,
//     this.userData,
//     this.sessionCookie,
//     this.otpSentTime,
//   });

//   @override
//   State<OTPScreen> createState() {
//     print('🏗️ [OTPScreen] Created for email: $email');
//     print('   📝 Registration: $isRegistration');
//     print('   🍪 Has session cookie: ${sessionCookie != null}');
//     return _OTPScreenState();
//   }
// }

// class _OTPScreenState extends State<OTPScreen> {
//   final List<TextEditingController> _otpControllers = List.generate(
//     6,
//     (index) => TextEditingController(),
//   );
//   final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

//   bool isLoading = false;
//   bool isResending = false;
//   int retryCount = 0;

//   // Countdown timers
//   int remainingExpirySeconds = 600; // 10 minutes = 600 seconds
//   int remainingCooldownSeconds = 0; // 2 minutes = 120 seconds
//   Timer? _expiryTimer;
//   Timer? _cooldownTimer;

//   late final Dio _dio;

//   @override
//   void initState() {
//     super.initState();
//     _initDio();
//     _startExpiryTimer();
//     print('🚀 OTP Screen initialized for ${widget.email}');
//     print('⏰ OTP sent at: ${widget.otpSentTime ?? DateTime.now()}');
//   }

//   void _initDio() {
//     _dio = Dio(
//       BaseOptions(
//         baseUrl: 'https://api.amejpays.com',
//         connectTimeout: const Duration(seconds: 30),
//         receiveTimeout: const Duration(seconds: 30),
//         validateStatus: (status) => status! < 500,
//         headers: {'Content-Type': 'application/json'},
//       ),
//     );
//   }

//   void _startExpiryTimer() {
//     // Calculate remaining time based on when OTP was sent
//     if (widget.otpSentTime != null) {
//       final elapsed = DateTime.now().difference(widget.otpSentTime!).inSeconds;
//       remainingExpirySeconds = (600 - elapsed).clamp(0, 600);
//     }

//     if (remainingExpirySeconds <= 0) {
//       _handleSessionExpired();
//       return;
//     }

//     _expiryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (mounted) {
//         setState(() {
//           if (remainingExpirySeconds > 0) {
//             remainingExpirySeconds--;
//           } else {
//             timer.cancel();
//             _handleSessionExpired();
//           }
//         });
//       } else {
//         timer.cancel();
//       }
//     });
//   }

//   void _startCooldownTimer() {
//     // Cancel existing timer if any
//     _cooldownTimer?.cancel();

//     remainingCooldownSeconds = 120; // 2 minutes

//     _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (mounted) {
//         setState(() {
//           if (remainingCooldownSeconds > 0) {
//             remainingCooldownSeconds--;
//           } else {
//             timer.cancel();
//           }
//         });
//       } else {
//         timer.cancel();
//       }
//     });
//   }

//   void _handleSessionExpired() {
//     print('⚠️ OTP session has expired!');
//     _showSnackBar(
//       'OTP has expired. Please restart registration.',
//       isError: true,
//       duration: const Duration(seconds: 5),
//     );

//     // Show dialog to restart registration
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: const Text('Session Expired'),
//         content: const Text(
//           'Your OTP has expired. Please restart the registration process.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (context) => const SignupScreen()),
//                 (route) => false,
//               );
//             },
//             child: const Text('Restart Registration'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     for (var controller in _otpControllers) {
//       controller.dispose();
//     }
//     for (var node in _focusNodes) {
//       node.dispose();
//     }
//     _expiryTimer?.cancel();
//     _cooldownTimer?.cancel();
//     super.dispose();
//   }

//   void _onOTPChanged(String value, int index) {
//     if (value.length == 1 && index < 5) {
//       _focusNodes[index + 1].requestFocus();
//     } else if (value.isEmpty && index > 0) {
//       _focusNodes[index - 1].requestFocus();
//     }
//   }

//   String _formatTime(int seconds) {
//     int minutes = seconds ~/ 60;
//     int remainingSeconds = seconds % 60;
//     return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
//   }

//   Future<void> _verifyOTP() async {
//     // Check if session is already expired
//     if (remainingExpirySeconds <= 0) {
//       _handleSessionExpired();
//       return;
//     }

//     String enteredOTP = _otpControllers.map((c) => c.text).join();

//     print('\n========== 🔐 OTP VERIFICATION ==========');
//     print('📧 Email: ${widget.email}');
//     print('🔑 OTP: $enteredOTP');
//     print('⏰ Time remaining: ${_formatTime(remainingExpirySeconds)}');

//     if (enteredOTP.length != 6) {
//       print('❌ Invalid OTP length');
//       _showSnackBar('Please enter complete 6-digit OTP', isError: true);
//       return;
//     }

//     setState(() {
//       isLoading = true;
//     });

//     final requestBody = {'email': widget.email, 'otp_code': enteredOTP};

//     print('📤 Sending request to: /v1/auth/verify-otp');
//     print('📦 Request body: $requestBody');

//     try {
//       final options = Options(
//         headers: {
//           'Content-Type': 'application/json',
//           if (widget.sessionCookie != null) 'Cookie': widget.sessionCookie,
//         },
//       );

//       final response = await _dio.post(
//         '/v1/auth/verify-otp',
//         data: requestBody,
//         options: options,
//       );

//       print('📥 Response status: ${response.statusCode}');
//       print('📄 Response body: ${response.data}');

//       if ((response.statusCode == 200 || response.statusCode == 201) &&
//           response.data['success'] == true) {
//         print('✅ OTP VERIFICATION SUCCESSFUL!');
//         await _handleSuccessfulVerification(response.data);
//         return;
//       } else {
//         String errorMessage = response.data['message'] ?? 'Verification failed';
//         print('❌ Verification failed: $errorMessage');
//         _handleError(errorMessage);
//       }
//     } on DioException catch (e) {
//       print('❌ Dio Error: ${e.type}');

//       if (e.response?.statusCode == 400) {
//         String errorMessage =
//             e.response?.data['message'] ?? 'Invalid OTP. Please try again.';
//         _handleError(errorMessage);
//       } else if (e.response?.statusCode == 404) {
//         print('⚠️ Session expired or not found');
//         _handleSessionExpired();
//       } else {
//         String errorMessage = 'Network error occurred';
//         if (e.type == DioExceptionType.connectionTimeout) {
//           errorMessage = 'Connection timeout. Please check your internet.';
//         } else if (e.type == DioExceptionType.connectionError) {
//           errorMessage = 'No internet connection.';
//         }
//         _handleError(errorMessage);
//       }
//     } catch (e) {
//       print('❌ Unexpected error: $e');
//       _handleError('An unexpected error occurred. Please try again.');
//     } finally {
//       if (mounted && isLoading) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _handleSuccessfulVerification(
//     Map<String, dynamic> responseData,
//   ) async {
//     print('\n🎉 SUCCESSFUL VERIFICATION');

//     // Cancel timers
//     _expiryTimer?.cancel();
//     _cooldownTimer?.cancel();

//     if (widget.isRegistration) {
//       print('📝 Completing registration process...');

//       if (responseData['tokens'] != null) {
//         final tokens = responseData['tokens'];
//         SharedPreferences prefs = await SharedPreferences.getInstance();

//         if (tokens['access'] != null) {
//           await prefs.setString('token', tokens['access']);
//           print('🔐 Access Token saved');
//         }

//         if (tokens['refresh'] != null) {
//           await prefs.setString('refresh_token', tokens['refresh']);
//           print('🔄 Refresh Token saved');
//         }

//         if (responseData['user'] != null) {
//           final user = responseData['user'];
//           await prefs.setInt('user_id', user['id']);
//           await prefs.setString('user_email', user['email']);
//           await prefs.setString('user_full_name', user['full_name'] ?? '');
//           await prefs.setString('user_first_name', user['first_name'] ?? '');
//           await prefs.setString('user_last_name', user['last_name'] ?? '');
//           print('👤 User info saved');
//         }
//       }

//       setState(() {
//         isLoading = false;
//       });

//       _showSnackBar(
//         responseData['message'] ?? 'Account created successfully!',
//         isError: false,
//       );

//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (context) => const LoginScreen()),
//         (route) => false,
//       );
//     } else {
//       setState(() {
//         isLoading = false;
//       });

//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           // builder: (context) => ForgetPasswordScreen(email: widget.email),
//           builder: (context) => ForgotPasswordScreen(),
//         ),
//       );
//     }
//   }

//   void _handleError(String message) {
//     print('❌ Error: $message');
//     setState(() {
//       isLoading = false;
//     });
//     _showSnackBar(message, isError: true);
//   }

//   Future<void> _resendOTP() async {
//     // Check cooldown
//     if (remainingCooldownSeconds > 0) {
//       _showSnackBar(
//         'Please wait ${_formatTime(remainingCooldownSeconds)} before requesting another OTP',
//         isError: true,
//       );
//       return;
//     }

//     // Check if session is expired
//     if (remainingExpirySeconds <= 0) {
//       _handleSessionExpired();
//       return;
//     }

//     print('\n========== 📨 RESEND OTP ==========');
//     print('📧 Email: ${widget.email}');

//     setState(() {
//       isResending = true;
//     });

//     // Try using the registration endpoint again (which sends OTP)
//     // Since resend-otp endpoint returns 404, we'll use the register endpoint
//     final requestBody = widget.userData ?? {'email': widget.email};

//     print('📤 Sending to: /v1/auth/register (to resend OTP)');
//     print('📦 Request body: $requestBody');

//     try {
//       final response = await _dio.post(
//         '/v1/auth/register',
//         data: requestBody,
//         options: Options(headers: {'Content-Type': 'application/json'}),
//       );

//       print('📥 Response status: ${response.statusCode}');
//       print('📄 Response body: ${response.data}');

//       if ((response.statusCode == 200 || response.statusCode == 201) &&
//           response.data['success'] == true) {
//         print('✅ OTP resent successfully');
//         print('⏰ Expires in: ${response.data['expires_in_minutes']} minutes');

//         // Reset timers
//         remainingExpirySeconds = 600; // Reset to 10 minutes
//         _startExpiryTimer();
//         _startCooldownTimer();

//         // Clear OTP fields
//         for (var controller in _otpControllers) {
//           controller.clear();
//         }
//         if (_focusNodes.isNotEmpty) {
//           _focusNodes[0].requestFocus();
//         }

//         _showSnackBar(
//           'New OTP sent to your email. Please check your inbox.',
//           isError: false,
//         );
//       } else {
//         String errorMessage =
//             response.data['message'] ?? 'Failed to resend OTP';
//         print('❌ $errorMessage');
//         _showSnackBar(errorMessage, isError: true);
//       }
//     } on DioException catch (e) {
//       print('❌ Dio error: ${e.type}');
//       if (e.response != null) {
//         print('Response status: ${e.response?.statusCode}');
//         print('Response data: ${e.response?.data}');
//       }
//       _showSnackBar('Network error. Please try again.', isError: true);
//     } catch (e) {
//       print('❌ Unexpected error: $e');
//       _showSnackBar('An unexpected error occurred', isError: true);
//     }

//     setState(() {
//       isResending = false;
//     });

//     print('========== 📨 RESEND COMPLETE ==========\n');
//   }

//   void _showSnackBar(
//     String message, {
//     bool isError = true,
//     Color? backgroundColor,
//     Duration duration = const Duration(seconds: 3),
//   }) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor:
//             backgroundColor ?? (isError ? Colors.red : Colors.green),
//         duration: duration,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     bool isExpired = remainingExpirySeconds <= 0;

//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [Color(0xff0D1FBF), Color(0xff2FE0D0)],
//           ),
//         ),
//         child: SafeArea(
//           child: Stack(
//             children: [
//               SingleChildScrollView(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const SizedBox(height: 8),

//                       /// Back Button
//                       Container(
//                         height: 42,
//                         width: 42,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.08),
//                               blurRadius: 8,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: IconButton(
//                           padding: EdgeInsets.zero,
//                           onPressed: () => Navigator.pop(context),
//                           icon: const Icon(
//                             Icons.arrow_back_ios_new,
//                             color: Colors.black87,
//                             size: 20,
//                           ),
//                         ),
//                       ),

//                       const SizedBox(height: 32),

//                       /// Title
//                       const Text(
//                         "Verify OTP",
//                         style: TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),

//                       const SizedBox(height: 12),

//                       Text(
//                         "We've sent a 6-digit verification code to\n${widget.email}",
//                         style: const TextStyle(
//                           fontSize: 15,
//                           color: Colors.white70,
//                           height: 1.4,
//                         ),
//                       ),

//                       const SizedBox(height: 48),

//                       /// OTP Input Fields
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: List.generate(6, (index) {
//                           return SizedBox(
//                             width: 50,
//                             child: TextFormField(
//                               controller: _otpControllers[index],
//                               focusNode: _focusNodes[index],
//                               onChanged: (value) => _onOTPChanged(value, index),
//                               textAlign: TextAlign.center,
//                               keyboardType: TextInputType.number,
//                               maxLength: 1,
//                               enabled: !isExpired,
//                               style: const TextStyle(
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black87,
//                               ),
//                               decoration: InputDecoration(
//                                 counterText: '',
//                                 filled: true,
//                                 fillColor: Colors.white.withOpacity(0.95),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                   borderSide: BorderSide.none,
//                                 ),
//                                 contentPadding: const EdgeInsets.symmetric(
//                                   vertical: 16,
//                                 ),
//                               ),
//                             ),
//                           );
//                         }),
//                       ),

//                       const SizedBox(height: 32),

//                       /// Verify Button
//                       SizedBox(
//                         width: double.infinity,
//                         height: 52,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xff2D6BFF),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             elevation: 0,
//                           ),
//                           onPressed: (isLoading || isExpired)
//                               ? null
//                               : _verifyOTP,
//                           child: isLoading
//                               ? const SizedBox(
//                                   height: 20,
//                                   width: 20,
//                                   child: CircularProgressIndicator(
//                                     strokeWidth: 2,
//                                     valueColor: AlwaysStoppedAnimation<Color>(
//                                       Colors.white,
//                                     ),
//                                   ),
//                                 )
//                               : Text(
//                                   isExpired ? "Session Expired" : "Verify OTP",
//                                   style: const TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.w600,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                         ),
//                       ),

//                       const SizedBox(height: 24),

//                       /// Resend OTP Section
//                       if (!isExpired) ...[
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Text(
//                               "Didn't receive the code? ",
//                               style: TextStyle(
//                                 color: Colors.white70,
//                                 fontSize: 14,
//                               ),
//                             ),
//                             GestureDetector(
//                               onTap:
//                                   (isLoading ||
//                                       isResending ||
//                                       remainingCooldownSeconds > 0)
//                                   ? null
//                                   : _resendOTP,
//                               child: Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 4,
//                                 ),
//                                 child: Text(
//                                   isResending
//                                       ? "Sending..."
//                                       : (remainingCooldownSeconds > 0
//                                             ? "Resend (${_formatTime(remainingCooldownSeconds)})"
//                                             : "Resend"),
//                                   style: TextStyle(
//                                     color:
//                                         (isLoading ||
//                                             isResending ||
//                                             remainingCooldownSeconds > 0)
//                                         ? Colors.white54
//                                         : Colors.white,
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.bold,
//                                     // decoration: TextDecoration.underline,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],

//                       const SizedBox(height: 16),

//                       /// Timer Information Cards
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Column(
//                           children: [
//                             /// OTP Expiry Timer
//                             Row(
//                               children: [
//                                 Icon(
//                                   isExpired
//                                       ? Icons.warning_amber_rounded
//                                       : Icons.timer,
//                                   color: isExpired
//                                       ? Colors.orange
//                                       : Colors.white70,
//                                   size: 16,
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: Text(
//                                     isExpired
//                                         ? "OTP has expired. Please restart registration."
//                                         : "⏰ OTP expires in: ${_formatTime(remainingExpirySeconds)}",
//                                     style: TextStyle(
//                                       color: isExpired
//                                           ? Colors.orange
//                                           : Colors.white70,
//                                       fontSize: 12,
//                                       fontWeight: isExpired
//                                           ? FontWeight.bold
//                                           : FontWeight.normal,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               if (isLoading || isResending)
//                 Container(
//                   color: Colors.black.withOpacity(0.5),
//                   child: Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const CircularProgressIndicator(
//                           valueColor: AlwaysStoppedAnimation<Color>(
//                             Colors.white,
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           isLoading ? "Verifying..." : "Resending OTP...",
//                           style: const TextStyle(color: Colors.white),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }









// otp_screen.dart - Fixed with proper snackbar responses
import 'dart:async';

import 'package:apay/view/auth/forget_password.dart';
import 'package:apay/view/home_screen.dart';
import 'package:apay/view/login_screen.dart';
import 'package:apay/view/sign_up.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OTPScreen extends StatefulWidget {
  final String email;
  final bool isRegistration;
  final Map<String, dynamic>? userData;
  final String? sessionCookie;
  final DateTime? otpSentTime;

  const OTPScreen({
    super.key,
    required this.email,
    this.isRegistration = false,
    this.userData,
    this.sessionCookie,
    this.otpSentTime,
  });

  @override
  State<OTPScreen> createState() {
    print('🏗️ [OTPScreen] Created for email: $email');
    print('   📝 Registration: $isRegistration');
    print('   🍪 Has session cookie: ${sessionCookie != null}');
    return _OTPScreenState();
  }
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  bool isLoading = false;
  bool isResending = false;
  int retryCount = 0;

  // Countdown timers
  int remainingExpirySeconds = 600; // 10 minutes = 600 seconds
  int remainingCooldownSeconds = 0; // 2 minutes = 120 seconds
  Timer? _expiryTimer;
  Timer? _cooldownTimer;

  late final Dio _dio;
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _initDio();
    _startExpiryTimer();
    print('🚀 OTP Screen initialized for ${widget.email}');
    print('⏰ OTP sent at: ${widget.otpSentTime ?? DateTime.now()}');
  }

  void _initDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.amejpays.com',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        validateStatus: (status) => status! < 500,
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  void _startExpiryTimer() {
    // Calculate remaining time based on when OTP was sent
    if (widget.otpSentTime != null) {
      final elapsed = DateTime.now().difference(widget.otpSentTime!).inSeconds;
      remainingExpirySeconds = (600 - elapsed).clamp(0, 600);
    }

    if (remainingExpirySeconds <= 0) {
      _handleSessionExpired();
      return;
    }

    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (remainingExpirySeconds > 0) {
            remainingExpirySeconds--;
          } else {
            timer.cancel();
            _handleSessionExpired();
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _startCooldownTimer() {
    // Cancel existing timer if any
    _cooldownTimer?.cancel();

    remainingCooldownSeconds = 120; // 2 minutes

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (remainingCooldownSeconds > 0) {
            remainingCooldownSeconds--;
          } else {
            timer.cancel();
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _handleSessionExpired() {
    print('⚠️ OTP session has expired!');
    _showSnackBar(
      'OTP has expired. Please restart registration.',
      isError: true,
      duration: const Duration(seconds: 5),
    );

    // Show dialog to restart registration
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Session Expired'),
        content: const Text(
          'Your OTP has expired. Please restart the registration process.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const SignupScreen()),
                (route) => false,
              );
            },
            child: const Text('Restart Registration'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    _expiryTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _onOTPChanged(String value, int index) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _verifyOTP() async {
    // Check if session is already expired
    if (remainingExpirySeconds <= 0) {
      _handleSessionExpired();
      return;
    }

    String enteredOTP = _otpControllers.map((c) => c.text).join();

    print('\n========== 🔐 OTP VERIFICATION ==========');
    print('📧 Email: ${widget.email}');
    print('🔑 OTP: $enteredOTP');
    print('⏰ Time remaining: ${_formatTime(remainingExpirySeconds)}');

    if (enteredOTP.length != 6) {
      print('❌ Invalid OTP length');
      _showSnackBar('Please enter complete 6-digit OTP', isError: true);
      return;
    }

    setState(() {
      isLoading = true;
    });

    final requestBody = {'email': widget.email, 'otp_code': enteredOTP};

    print('📤 Sending request to: /v1/auth/verify-otp');
    print('📦 Request body: $requestBody');

    try {
      final options = Options(
        headers: {
          'Content-Type': 'application/json',
          if (widget.sessionCookie != null) 'Cookie': widget.sessionCookie,
        },
      );

      final response = await _dio.post(
        '/v1/auth/verify-otp',
        data: requestBody,
        options: options,
      );

      print('📥 Response status: ${response.statusCode}');
      print('📄 Response body: ${response.data}');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data['success'] == true) {
        print('✅ OTP VERIFICATION SUCCESSFUL!');
        // Show success snackbar before navigation
        _showSnackBar(
          response.data['message'] ?? 'OTP verified successfully!',
          isError: false,
          duration: const Duration(seconds: 2),
        );
        // Add a small delay to show the snackbar before navigation
        await Future.delayed(const Duration(milliseconds: 500));
        await _handleSuccessfulVerification(response.data);
        return;
      } else {
        String errorMessage = response.data['message'] ?? 'Verification failed';
        print('❌ Verification failed: $errorMessage');
        setState(() {
          isLoading = false;
        });
        _showSnackBar(errorMessage, isError: true);
      }
    } on DioException catch (e) {
      print('❌ Dio Error: ${e.type}');
      
      setState(() {
        isLoading = false;
      });

      if (e.response?.statusCode == 400) {
        String errorMessage =
            e.response?.data['message'] ?? 'Invalid OTP. Please try again.';
        _showSnackBar(errorMessage, isError: true);
      } else if (e.response?.statusCode == 404) {
        print('⚠️ Session expired or not found');
        _showSnackBar('Session expired. Please try again.', isError: true);
        _handleSessionExpired();
      } else {
        String errorMessage = 'Network error occurred';
        if (e.type == DioExceptionType.connectionTimeout) {
          errorMessage = 'Connection timeout. Please check your internet.';
        } else if (e.type == DioExceptionType.connectionError) {
          errorMessage = 'No internet connection.';
        }
        _showSnackBar(errorMessage, isError: true);
      }
    } catch (e) {
      print('❌ Unexpected error: $e');
      setState(() {
        isLoading = false;
      });
      _showSnackBar('An unexpected error occurred. Please try again.', isError: true);
    }
  }

  Future<void> _handleSuccessfulVerification(
    Map<String, dynamic> responseData,
  ) async {
    print('\n🎉 SUCCESSFUL VERIFICATION');

    // Cancel timers
    _expiryTimer?.cancel();
    _cooldownTimer?.cancel();

    if (widget.isRegistration) {
      print('📝 Completing registration process...');

      if (responseData['tokens'] != null) {
        final tokens = responseData['tokens'];
        SharedPreferences prefs = await SharedPreferences.getInstance();

        if (tokens['access'] != null) {
          await prefs.setString('token', tokens['access']);
          print('🔐 Access Token saved');
        }

        if (tokens['refresh'] != null) {
          await prefs.setString('refresh_token', tokens['refresh']);
          print('🔄 Refresh Token saved');
        }

        if (responseData['user'] != null) {
          final user = responseData['user'];
          await prefs.setInt('user_id', user['id']);
          await prefs.setString('user_email', user['email']);
          await prefs.setString('user_full_name', user['full_name'] ?? '');
          await prefs.setString('user_first_name', user['first_name'] ?? '');
          await prefs.setString('user_last_name', user['last_name'] ?? '');
          print('👤 User info saved');
        }
      }

      // Show success message again before navigation
      _showSnackBar(
        responseData['message'] ?? 'Account created successfully! 🎉',
        isError: false,
        duration: const Duration(seconds: 2),
      );

      // Wait for snackbar to show before navigating
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
        );
      }
    } else {
      // For password reset flow
      _showSnackBar(
        'OTP verified! Proceeding to password reset.',
        isError: false,
        duration: const Duration(seconds: 2),
      );

      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ForgotPasswordScreen(),
          ),
        );
      }
    }
  }

  void _handleError(String message) {
    print('❌ Error: $message');
    setState(() {
      isLoading = false;
    });
    _showSnackBar(message, isError: true);
  }

  Future<void> _resendOTP() async {
    // Check cooldown
    if (remainingCooldownSeconds > 0) {
      _showSnackBar(
        'Please wait ${_formatTime(remainingCooldownSeconds)} before requesting another OTP',
        isError: true,
      );
      return;
    }

    // Check if session is expired
    if (remainingExpirySeconds <= 0) {
      _handleSessionExpired();
      return;
    }

    print('\n========== 📨 RESEND OTP ==========');
    print('📧 Email: ${widget.email}');

    setState(() {
      isResending = true;
    });

    // Try using the registration endpoint again (which sends OTP)
    // Since resend-otp endpoint returns 404, we'll use the register endpoint
    final requestBody = widget.userData ?? {'email': widget.email};

    print('📤 Sending to: /v1/auth/register (to resend OTP)');
    print('📦 Request body: $requestBody');

    try {
      final response = await _dio.post(
        '/v1/auth/register',
        data: requestBody,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      print('📥 Response status: ${response.statusCode}');
      print('📄 Response body: ${response.data}');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data['success'] == true) {
        print('✅ OTP resent successfully');
        print('⏰ Expires in: ${response.data['expires_in_minutes']} minutes');

        // Reset timers
        remainingExpirySeconds = 600; // Reset to 10 minutes
        _startExpiryTimer();
        _startCooldownTimer();

        // Clear OTP fields
        for (var controller in _otpControllers) {
          controller.clear();
        }
        if (_focusNodes.isNotEmpty) {
          _focusNodes[0].requestFocus();
        }

        setState(() {
          isResending = false;
        });

        _showSnackBar(
          'New OTP sent to your email. Please check your inbox.',
          isError: false,
        );
      } else {
        setState(() {
          isResending = false;
        });
        String errorMessage =
            response.data['message'] ?? 'Failed to resend OTP';
        print('❌ $errorMessage');
        _showSnackBar(errorMessage, isError: true);
      }
    } on DioException catch (e) {
      print('❌ Dio error: ${e.type}');
      setState(() {
        isResending = false;
      });
      if (e.response != null) {
        print('Response status: ${e.response?.statusCode}');
        print('Response data: ${e.response?.data}');
      }
      _showSnackBar('Network error. Please try again.', isError: true);
    } catch (e) {
      print('❌ Unexpected error: $e');
      setState(() {
        isResending = false;
      });
      _showSnackBar('An unexpected error occurred', isError: true);
    }

    print('========== 📨 RESEND COMPLETE ==========\n');
  }

  void _showSnackBar(
    String message, {
    bool isError = true,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (!mounted) return;
    
    // Clear any existing snackbars
    ScaffoldMessenger.of(context).clearSnackBars();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor:
            backgroundColor ?? (isError ? Colors.red.shade700 : Colors.green.shade700),
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(16),
        elevation: 6,
        // Add action button for errors to make them more noticeable
        action: isError ? SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isExpired = remainingExpirySeconds <= 0;

    return Scaffold(
      // Add scaffold messenger key
      key: _scaffoldMessengerKey,
      body: Container(
        width: double.infinity,
        height: double.infinity,
 decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Theme.of(context).colorScheme.primary, Color(0xff2FE0D0)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      /// Back Button
                      Container(
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.black87,
                            size: 20,
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      /// Title
                      const Text(
                        "Verify OTP",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "We've sent a 6-digit verification code to\n${widget.email}",
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 48),

                      /// OTP Input Fields
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(6, (index) {
                          return SizedBox(
                            width: 50,
                            child: TextFormField(
                              controller: _otpControllers[index],
                              focusNode: _focusNodes[index],
                              onChanged: (value) => _onOTPChanged(value, index),
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              maxLength: 1,
                              enabled: !isExpired,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              decoration: InputDecoration(
                                counterText: '',
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.95),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),

 SizedBox(height: 32),

                      /// Verify Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
 backgroundColor: Theme.of(context).colorScheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: (isLoading || isExpired)
                              ? null
                              : _verifyOTP,
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  isExpired ? "Session Expired" : "Verify OTP",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      /// Resend OTP Section
                      if (!isExpired) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Didn't receive the code? ",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            GestureDetector(
                              onTap:
                                  (isLoading ||
                                      isResending ||
                                      remainingCooldownSeconds > 0)
                                  ? null
                                  : _resendOTP,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Text(
                                  isResending
                                      ? "Sending..."
                                      : (remainingCooldownSeconds > 0
                                            ? "Resend (${_formatTime(remainingCooldownSeconds)})"
                                            : "Resend"),
                                  style: TextStyle(
                                    color:
                                        (isLoading ||
                                            isResending ||
                                            remainingCooldownSeconds > 0)
                                        ? Colors.white54
                                        : Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    // decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 16),

                      /// Timer Information Cards
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            /// OTP Expiry Timer
                            Row(
                              children: [
                                Icon(
                                  isExpired
                                      ? Icons.warning_amber_rounded
                                      : Icons.timer,
                                  color: isExpired
                                      ? Colors.orange
                                      : Colors.white70,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isExpired
                                        ? "OTP has expired. Please restart registration."
                                        : "⏰ OTP expires in: ${_formatTime(remainingExpirySeconds)}",
                                    style: TextStyle(
                                      color: isExpired
                                          ? Colors.orange
                                          : Colors.white70,
                                      fontSize: 12,
                                      fontWeight: isExpired
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (isLoading || isResending)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isLoading ? "Verifying..." : "Resending OTP...",
                          style: const TextStyle(color: Colors.white),
                        ),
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
}
