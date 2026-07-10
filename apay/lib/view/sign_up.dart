



// // lib/view/auth/signup_screen.dart
// import 'package:apay/view/auth/signup_otp_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:dio/dio.dart';

// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});

//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }

// class _SignupScreenState extends State<SignupScreen> {
//   // Controllers
//   final TextEditingController _firstNameController = TextEditingController();
//   final TextEditingController _middleNameController = TextEditingController();
//   final TextEditingController _lastNameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _phoneController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _confirmPasswordController = TextEditingController();

//   // States
//   bool isPasswordVisible = false;
//   bool isConfirmPasswordVisible = false;
//   bool isTermsAccepted = false;
//   bool isLoading = false;

//   // Selected country code
//   String selectedCountryCode = '+977';
//   String selectedCurrency = 'NPR';

//   // Dio instance
//   late final Dio _dio;

//   // Form key for validation
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

//   // Country data with phone codes and currencies
//   final List<CountryData> countries = [
//     CountryData(code: '+977', name: 'Nepal', currency: 'NPR', flag: '🇳🇵'),
//     CountryData(code: '+91', name: 'India', currency: 'INR', flag: '🇮🇳'),
//     CountryData(code: '+1', name: 'USA', currency: 'USD', flag: '🇺🇸'),
//     CountryData(code: '+44', name: 'UK', currency: 'GBP', flag: '🇬🇧'),
//     CountryData(code: '+61', name: 'Australia', currency: 'AUD', flag: '🇦🇺'),
//     CountryData(code: '+81', name: 'Japan', currency: 'JPY', flag: '🇯🇵'),
//     CountryData(code: '+86', name: 'China', currency: 'CNY', flag: '🇨🇳'),
//     CountryData(code: '+82', name: 'South Korea', currency: 'KRW', flag: '🇰🇷'),
//     CountryData(code: '+49', name: 'Germany', currency: 'EUR', flag: '🇩🇪'),
//     CountryData(code: '+33', name: 'France', currency: 'EUR', flag: '🇫🇷'),
//     CountryData(code: '+39', name: 'Italy', currency: 'EUR', flag: '🇮🇹'),
//     CountryData(code: '+34', name: 'Spain', currency: 'EUR', flag: '🇪🇸'),
//     CountryData(code: '+55', name: 'Brazil', currency: 'BRL', flag: '🇧🇷'),
//     CountryData(code: '+7', name: 'Russia', currency: 'RUB', flag: '🇷🇺'),
//     CountryData(code: '+20', name: 'Egypt', currency: 'EGP', flag: '🇪🇬'),
//     CountryData(code: '+234', name: 'Nigeria', currency: 'NGN', flag: '🇳🇬'),
//     CountryData(code: '+27', name: 'South Africa', currency: 'ZAR', flag: '🇿🇦'),
//     CountryData(code: '+60', name: 'Malaysia', currency: 'MYR', flag: '🇲🇾'),
//     CountryData(code: '+65', name: 'Singapore', currency: 'SGD', flag: '🇸🇬'),
//     CountryData(code: '+66', name: 'Thailand', currency: 'THB', flag: '🇹🇭'),
//     CountryData(code: '+62', name: 'Indonesia', currency: 'IDR', flag: '🇮🇩'),
//     CountryData(code: '+63', name: 'Philippines', currency: 'PHP', flag: '🇵🇭'),
//     CountryData(code: '+64', name: 'New Zealand', currency: 'NZD', flag: '🇳🇿'),
//     CountryData(code: '+52', name: 'Mexico', currency: 'MXN', flag: '🇲🇽'),
//     CountryData(code: '+54', name: 'Argentina', currency: 'ARS', flag: '🇦🇷'),
//     CountryData(code: '+56', name: 'Chile', currency: 'CLP', flag: '🇨🇱'),
//     CountryData(code: '+57', name: 'Colombia', currency: 'COP', flag: '🇨🇴'),
//     CountryData(code: '+58', name: 'Venezuela', currency: 'VES', flag: '🇻🇪'),
//     CountryData(code: '+92', name: 'Pakistan', currency: 'PKR', flag: '🇵🇰'),
//     CountryData(code: '+880', name: 'Bangladesh', currency: 'BDT', flag: '🇧🇩'),
//     CountryData(code: '+94', name: 'Sri Lanka', currency: 'LKR', flag: '🇱🇰'),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _initDio();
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

//   @override
//   void dispose() {
//     _firstNameController.dispose();
//     _middleNameController.dispose();
//     _lastNameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
//   }

//   // Helper method to get currency based on country code
//   String _getCurrencyFromCode(String countryCode) {
//     final country = countries.firstWhere(
//       (c) => c.code == countryCode,
//       orElse: () => countries.first,
//     );
//     return country.currency;
//   }

//   // Validate email format
//   String? validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your email';
//     }
//     final emailRegex = RegExp(
//       r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//     );
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }
//     return null;
//   }

//   // Validate phone number
//   String? validatePhone(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your phone number';
//     }
//     if (value.length < 9) {
//       return 'Please enter a valid phone number';
//     }
//     return null;
//   }

//   // Validate password
//   String? validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your password';
//     }
//     if (value.length < 8) {
//       return 'Password must be at least 8 characters';
//     }
//     if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&])[A-Za-z\d@$!%*#?&]{8,}$')
//         .hasMatch(value)) {
//       return 'Password must contain letters, numbers, and special characters';
//     }
//     return null;
//   }

//   // Validate confirm password
//   String? validateConfirmPassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please confirm your password';
//     }
//     if (value != _passwordController.text) {
//       return 'Passwords do not match';
//     }
//     return null;
//   }

//   // Show snackbar message
//   void showSnackBar(String message, {bool isError = true}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   // Helper method to extract error messages
//   String _extractErrorMessage(dynamic data) {
//     if (data == null) return 'Registration failed. Please try again.';
//     if (data is String) return data;
    
//     if (data is Map) {
//       if (data['message'] != null && data['message'].toString().isNotEmpty) {
//         return data['message'].toString();
//       }
      
//       if (data['errors'] != null) {
//         final errors = data['errors'];
//         if (errors is Map) {
//           List<String> errorMessages = [];
//           errors.forEach((key, value) {
//             if (value is List) {
//               errorMessages.add('${_capitalize(key)}: ${value.join(', ')}');
//             } else if (value is String) {
//               errorMessages.add('${_capitalize(key)}: $value');
//             } else if (value is Map) {
//               errorMessages.add(_extractErrorMessage(value));
//             } else if (value != null) {
//               errorMessages.add(value.toString());
//             }
//           });
//           return errorMessages.join('; ');
//         } else if (errors is List) {
//           return errors.join(', ');
//         } else if (errors is String) {
//           return errors;
//         }
//       }
      
//       if (data['error'] != null) {
//         return data['error'].toString();
//       }
      
//       if (data['detail'] != null) {
//         return data['detail'].toString();
//       }
//     }
    
//     if (data is List) {
//       return data.join(', ');
//     }
    
//     return 'Registration failed. Please try again.';
//   }

//   String _capitalize(String str) {
//     if (str.isEmpty) return str;
//     return str[0].toUpperCase() + str.substring(1);
//   }

//   Future<void> sendOtp() async {
//     print('\n========== STEP 1: SEND OTP ==========');
//     print('🔵 Starting registration process...');

//     // Validate form
//     if (!_formKey.currentState!.validate()) {
//       print('❌ Form validation failed');
//       return;
//     }

//     if (!isTermsAccepted) {
//       print('❌ Terms & Conditions not accepted');
//       showSnackBar('Please accept Terms & Conditions');
//       return;
//     }

//     setState(() {
//       isLoading = true;
//     });

//     // Get currency based on selected country code
//     final currency = _getCurrencyFromCode(selectedCountryCode);

//     // Prepare request body with all required fields
//     final Map<String, dynamic> requestBody = {
//       'email': _emailController.text.trim(),
//       'password': _passwordController.text,
//       'confirm_password': _confirmPasswordController.text,
//       'first_name': _firstNameController.text.trim(),
//       'last_name': _lastNameController.text.trim(),
//       'phone_number': _phoneController.text.trim(),
//       'phone_country_code': selectedCountryCode,
//       'default_currency': currency,
//     };

//     // Add middle name only if not empty
//     if (_middleNameController.text.trim().isNotEmpty) {
//       requestBody['middle_name'] = _middleNameController.text.trim();
//     }

//     print('\n📤 Sending Registration Request:');
//     print('📍 URL: /v1/auth/register');
//     print('📦 Request Body: $requestBody');
//     print('🌍 Selected Country: ${selectedCountryCode}');
//     print('💰 Currency: $currency');

//     try {
//       final response = await _dio.post(
//         '/v1/auth/register',
//         data: requestBody,
//         options: Options(headers: {'Content-Type': 'application/json'}),
//       );

//       print('\n📥 Received Response:');
//       print('📊 Status Code: ${response.statusCode}');
//       print('📄 Response Body: ${response.data}');

//       if (response.statusCode == 200 && response.data['success'] == true) {
//         print('\n✅ Registration successful! OTP sent!');
//         print('📝 Server Response: ${response.data['message']}');

//         setState(() {
//           isLoading = false;
//         });

//         // Navigate to OTP screen
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => OTPScreen(
//               email: _emailController.text.trim(),
//               isRegistration: true,
//               userData: requestBody,
//               sessionCookie: null,
//               otpSentTime: DateTime.now(),
//             ),
//           ),
//         );

//         showSnackBar(
//           response.data['message'] ?? 'OTP sent successfully!',
//           isError: false,
//         );
//       } else {
//         String errorMessage = _extractErrorMessage(response.data);
//         print('\n❌ Registration failed!');
//         print('⚠️ Error: $errorMessage');
//         showSnackBar(errorMessage);
//         setState(() {
//           isLoading = false;
//         });
//       }
//     } on DioException catch (e) {
//       print('\n❌ Dio Error: ${e.type}');
//       String errorMessage = 'Network error occurred';

//       if (e.response != null) {
//         print('Response data: ${e.response?.data}');
//         if (e.response!.data != null) {
//           errorMessage = _extractErrorMessage(e.response!.data);
//         } else {
//           errorMessage = 'Server error: ${e.response?.statusCode}';
//         }
//       } else if (e.type == DioExceptionType.connectionTimeout) {
//         errorMessage = 'Connection timeout. Please check your internet.';
//       } else if (e.type == DioExceptionType.receiveTimeout) {
//         errorMessage = 'Receive timeout. Please try again.';
//       } else if (e.type == DioExceptionType.connectionError) {
//         errorMessage = 'No internet connection.';
//       }

//       print('⚠️ Error: $errorMessage');
//       showSnackBar(errorMessage);
//       setState(() {
//         isLoading = false;
//       });
//     } catch (e) {
//       print('\n❌ Unexpected Error!');
//       print('⚠️ Exception: $e');
//       showSnackBar('An unexpected error occurred. Please try again.');
//       setState(() {
//         isLoading = false;
//       });
//     }

//     print('========== END STEP 1 ==========\n');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (bool didPop, Object? result) async {
//         if (didPop) return;
//         await SystemNavigator.pop();
//       },
//       child: Scaffold(
//         body: Container(
//           width: double.infinity,
//           height: double.infinity,
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [
//                 Theme.of(context).colorScheme.primary,
//                 const Color(0xff2FE0D0)
//               ],
//             ),
//           ),
//           child: SafeArea(
//             child: Stack(
//               children: [
//                 SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 24),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(height: 8),
//                         const CustomBackButton(),
//                         const SizedBox(height: 24),
//                         const CustomLogo(),
//                         const SizedBox(height: 24),
//                         const CustomTitle(),
//                         const SizedBox(height: 40),
                        
//                         Form(
//                           key: _formKey,
//                           child: Column(
//                             children: [
//                               CustomTextField(
//                                 controller: _firstNameController,
//                                 hintText: "First Name *",
//                                 prefixIcon: Icons.person_outline,
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return 'First name is required';
//                                   }
//                                   return null;
//                                 },
//                               ),
//                               const SizedBox(height: 16),
//                               CustomTextField(
//                                 controller: _middleNameController,
//                                 hintText: "Middle Name",
//                                 prefixIcon: Icons.person_outline,
//                               ),
//                               const SizedBox(height: 16),
//                               CustomTextField(
//                                 controller: _lastNameController,
//                                 hintText: "Last Name *",
//                                 prefixIcon: Icons.person_outline,
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return 'Last name is required';
//                                   }
//                                   return null;
//                                 },
//                               ),
//                               const SizedBox(height: 16),
//                               CustomTextField(
//                                 controller: _emailController,
//                                 hintText: "Email Address *",
//                                 prefixIcon: Icons.email_outlined,
//                                 keyboardType: TextInputType.emailAddress,
//                                 validator: validateEmail,
//                               ),
//                               const SizedBox(height: 16),
//                               CustomPhoneField(
//                                 controller: _phoneController,
//                                 selectedCountryCode: selectedCountryCode,
//                                 onCountryChanged: (code) {
//                                   setState(() {
//                                     selectedCountryCode = code;
//                                   });
//                                 },
//                                 countries: countries,
//                                 validator: validatePhone,
//                               ),
//                               const SizedBox(height: 16),
//                               CustomPasswordField(
//                                 controller: _passwordController,
//                                 hintText: "Password *",
//                                 isVisible: isPasswordVisible,
//                                 onVisibilityToggle: () {
//                                   setState(() {
//                                     isPasswordVisible = !isPasswordVisible;
//                                   });
//                                 },
//                                 validator: validatePassword,
//                               ),
//                               const SizedBox(height: 16),
//                               CustomPasswordField(
//                                 controller: _confirmPasswordController,
//                                 hintText: "Confirm Password *",
//                                 isVisible: isConfirmPasswordVisible,
//                                 onVisibilityToggle: () {
//                                   setState(() {
//                                     isConfirmPasswordVisible =
//                                         !isConfirmPasswordVisible;
//                                   });
//                                 },
//                                 validator: validateConfirmPassword,
//                               ),
//                             ],
//                           ),
//                         ),
                        
//                         const SizedBox(height: 16),
//                         CustomTermsCheckbox(
//                           value: isTermsAccepted,
//                           onChanged: (value) {
//                             setState(() {
//                               isTermsAccepted = value;
//                             });
//                           },
//                         ),
//                         const SizedBox(height: 32),
//                         CustomSignUpButton(
//                           isLoading: isLoading,
//                           onPressed: sendOtp,
//                         ),
//                         const SizedBox(height: 24),
//                         const CustomLoginLink(),
//                         const SizedBox(height: 24),
//                       ],
//                     ),
//                   ),
//                 ),
//                 if (isLoading) const CustomLoadingOverlay(),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ============== DATA MODEL ==============
// class CountryData {
//   final String code;
//   final String name;
//   final String currency;
//   final String flag;

//   CountryData({
//     required this.code,
//     required this.name,
//     required this.currency,
//     required this.flag,
//   });
// }

// // ============== EXTRACTED WIDGETS ==============

// // 1. Back Button Widget
// class CustomBackButton extends StatelessWidget {
//   const CustomBackButton({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 42,
//       width: 42,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: IconButton(
//         padding: EdgeInsets.zero,
//         onPressed: () {
//           Navigator.pop(context);
//         },
//         icon: const Icon(
//           Icons.arrow_back_ios_new,
//           color: Colors.black87,
//           size: 20,
//         ),
//       ),
//     );
//   }
// }

// // 2. Logo Widget
// class CustomLogo extends StatelessWidget {
//   const CustomLogo({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Image.asset(
//         'assets/images/logo.png',
//         height: 80,
//         width: 80,
//         fit: BoxFit.contain,
//         errorBuilder: (context, error, stackTrace) {
//           return Container(
//             height: 80,
//             width: 80,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: const Icon(
//               Icons.account_balance_wallet,
//               size: 50,
//               color: Colors.white,
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// // 3. Title Widget
// class CustomTitle extends StatelessWidget {
//   const CustomTitle({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: const [
//         Text(
//           "Create Account",
//           style: TextStyle(
//             fontSize: 32,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         SizedBox(height: 8),
//         Text(
//           "Sign up to get started",
//           style: TextStyle(fontSize: 16, color: Colors.white70),
//         ),
//       ],
//     );
//   }
// }

// // 4. Text Field Widget
// class CustomTextField extends StatelessWidget {
//   final TextEditingController controller;
//   final String hintText;
//   final IconData? prefixIcon;
//   final TextInputType? keyboardType;
//   final String? Function(String?)? validator;
//   final bool isPassword;
//   final bool isVisible;
//   final VoidCallback? onVisibilityToggle;

//   const CustomTextField({
//     super.key,
//     required this.controller,
//     required this.hintText,
//     this.prefixIcon,
//     this.keyboardType,
//     this.validator,
//     this.isPassword = false,
//     this.isVisible = false,
//     this.onVisibilityToggle,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       controller: controller,
//       obscureText: isPassword && !isVisible,
//       style: const TextStyle(fontSize: 16, color: Colors.black87),
//       keyboardType: keyboardType,
//       validator: validator,
//       decoration: InputDecoration(
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.95),
//         hintText: hintText,
//         hintStyle: const TextStyle(fontSize: 15, color: Colors.grey),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 18,
//           vertical: 16,
//         ),
//         prefixIcon: prefixIcon != null
//             ? Icon(prefixIcon, size: 20, color: Colors.grey)
//             : null,
//         suffixIcon: isPassword
//             ? IconButton(
//                 icon: Icon(
//                   isVisible ? Icons.visibility : Icons.visibility_off,
//                   color: Colors.grey,
//                   size: 20,
//                 ),
//                 onPressed: onVisibilityToggle,
//               )
//             : null,
//       ),
//     );
//   }
// }

// // 5. Password Field Widget
// class CustomPasswordField extends StatelessWidget {
//   final TextEditingController controller;
//   final String hintText;
//   final bool isVisible;
//   final VoidCallback onVisibilityToggle;
//   final String? Function(String?)? validator;

//   const CustomPasswordField({
//     super.key,
//     required this.controller,
//     required this.hintText,
//     required this.isVisible,
//     required this.onVisibilityToggle,
//     this.validator,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       controller: controller,
//       obscureText: !isVisible,
//       style: const TextStyle(fontSize: 16, color: Colors.black87),
//       validator: validator,
//       decoration: InputDecoration(
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.95),
//         hintText: hintText,
//         hintStyle: const TextStyle(fontSize: 15, color: Colors.grey),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 18,
//           vertical: 16,
//         ),
//         prefixIcon: const Icon(
//           Icons.lock_outline,
//           size: 20,
//           color: Colors.grey,
//         ),
//         suffixIcon: IconButton(
//           icon: Icon(
//             isVisible ? Icons.visibility : Icons.visibility_off,
//             color: Colors.grey,
//             size: 20,
//           ),
//           onPressed: onVisibilityToggle,
//         ),
//       ),
//     );
//   }
// }

// // 6. Phone Field with Country Code Dropdown - IMPROVED VERSION
// class CustomPhoneField extends StatelessWidget {
//   final TextEditingController controller;
//   final String selectedCountryCode;
//   final ValueChanged<String> onCountryChanged;
//   final List<CountryData> countries;
//   final String? Function(String?)? validator;

//   const CustomPhoneField({
//     super.key,
//     required this.controller,
//     required this.selectedCountryCode,
//     required this.onCountryChanged,
//     required this.countries,
//     this.validator,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       controller: controller,
//       style: const TextStyle(fontSize: 16, color: Colors.black87),
//       keyboardType: TextInputType.phone,
//       validator: validator,
//       decoration: InputDecoration(
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.95),
//         hintText: "Phone Number *",
//         hintStyle: const TextStyle(fontSize: 15, color: Colors.grey),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 16,
//         ),
//         prefixIcon: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//           margin: const EdgeInsets.only(left: 4, right: 4),
//           child: GestureDetector(
//             onTap: () {
//               _showCountryPicker(context);
//             },
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   _getCountryFlag(selectedCountryCode),
//                   style: const TextStyle(fontSize: 20),
//                 ),
//                 const SizedBox(width: 4),
//                 Text(
//                   selectedCountryCode,
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(width: 2),
//                 Icon(
//                   Icons.arrow_drop_down,
//                   size: 22,
//                   color: Colors.grey.shade600,
//                 ),
//               ],
//             ),
//           ),
//         ),
//         prefixIconConstraints: const BoxConstraints(
//           minWidth: 80,
//           maxHeight: 40,
//         ),
//       ),
//     );
//   }

//   String _getCountryFlag(String code) {
//     final country = countries.firstWhere(
//       (c) => c.code == code,
//       orElse: () => countries.first,
//     );
//     return country.flag;
//   }

// void _showCountryPicker(BuildContext context) {
//   showModalBottomSheet(
//     context: context,
//     isScrollControlled: true,
//     shape: const RoundedRectangleBorder(
//       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//     ),
//     builder: (context) {
//       return Container(
//         height: MediaQuery.of(context).size.height * 0.8,
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             // Handle bar
//             Container(
//               width: 40,
//               height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade300,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//             const SizedBox(height: 16),
//             // Title
//             const Text(
//               'Select Country',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 16),
//             // Search Field - Wrap with Expanded and use Flexible
//             Expanded(
//               child: CountrySearchField(
//                 countries: countries,
//                 onCountrySelected: (country) {
//                   onCountryChanged(country.code);
//                   Navigator.pop(context);
//                 },
//                 selectedCountryCode: selectedCountryCode,
//               ),
//             ),
//           ],
//         ),
//       );
//     },
//   );
// }
// }

// class CountrySearchField extends StatefulWidget {
//   final List<CountryData> countries;
//   final Function(CountryData) onCountrySelected;
//   final String selectedCountryCode;

//   const CountrySearchField({
//     super.key,
//     required this.countries,
//     required this.onCountrySelected,
//     required this.selectedCountryCode,
//   });

//   @override
//   State<CountrySearchField> createState() => _CountrySearchFieldState();
// }

// class _CountrySearchFieldState extends State<CountrySearchField> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Filter countries based on search query
//     final filteredCountries = _searchQuery.isEmpty
//         ? widget.countries
//         : widget.countries.where((country) {
//             return country.name.toLowerCase().contains(_searchQuery) ||
//                 country.code.contains(_searchQuery) ||
//                 country.currency.toLowerCase().contains(_searchQuery);
//           }).toList();

//     return Column(
//       children: [
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.grey.shade100,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.grey.shade300),
//           ),
//           child: TextField(
//             controller: _searchController,
//             onChanged: (value) {
//               setState(() {
//                 _searchQuery = value.toLowerCase().trim();
//               });
//             },
//             decoration: InputDecoration(
//               hintText: 'Search country...',
//               hintStyle: TextStyle(color: Colors.grey.shade500),
//               prefixIcon: Icon(
//                 Icons.search,
//                 color: Colors.grey.shade600,
//               ),
//               border: InputBorder.none,
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 16,
//                 vertical: 14,
//               ),
//               suffixIcon: _searchController.text.isNotEmpty
//                   ? IconButton(
//                       icon: Icon(
//                         Icons.clear,
//                         color: Colors.grey.shade600,
//                       ),
//                       onPressed: () {
//                         setState(() {
//                           _searchController.clear();
//                           _searchQuery = '';
//                         });
//                       },
//                     )
//                   : null,
//             ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         // Show filtered results count
//         Align(
//           alignment: Alignment.centerLeft,
//           child: Text(
//             '${filteredCountries.length} countries found',
//             style: TextStyle(
//               fontSize: 13,
//               color: Colors.grey.shade600,
//             ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         // Use Flexible with fit: FlexFit.tight to properly constrain the ListView
//         Flexible(
//           fit: FlexFit.tight,
//           child: CountryListView(
//             countries: filteredCountries,
//             selectedCountryCode: widget.selectedCountryCode,
//             onCountrySelected: widget.onCountrySelected,
//           ),
//         ),
//       ],
//     );
//   }
// }

// // 8. Country List View Widget - UPDATED
// class CountryListView extends StatelessWidget {
//   final List<CountryData> countries;
//   final String selectedCountryCode;
//   final Function(CountryData) onCountrySelected;

//   const CountryListView({
//     super.key,
//     required this.countries,
//     required this.selectedCountryCode,
//     required this.onCountrySelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       itemCount: countries.length,
//       itemBuilder: (context, index) {
//         final country = countries[index];
//         return ListTile(
//           leading: Text(
//             country.flag,
//             style: const TextStyle(fontSize: 28),
//           ),
//           title: Text(
//             country.name,
//             style: const TextStyle(
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           subtitle: Text(
//             '${country.code} • ${country.currency}',
//             style: TextStyle(
//               color: Colors.grey.shade600,
//               fontSize: 13,
//             ),
//           ),
//           trailing: country.code == selectedCountryCode
//               ? Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: BoxDecoration(
//                     color: Colors.green,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.check,
//                     color: Colors.white,
//                     size: 16,
//                   ),
//                 )
//               : null,
//           onTap: () => onCountrySelected(country),
//         );
//       },
//     );
//   }
// }

// // 9. Terms and Conditions Checkbox
// class CustomTermsCheckbox extends StatelessWidget {
//   final bool value;
//   final ValueChanged<bool> onChanged;

//   const CustomTermsCheckbox({
//     super.key,
//     required this.value,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         SizedBox(
//           height: 24,
//           width: 24,
//           child: Checkbox(
//             value: value,
//             onChanged: (value) => onChanged(value ?? false),
//             activeColor: Theme.of(context).colorScheme.primary,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(4),
//             ),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: RichText(
//             text: const TextSpan(
//               children: [
//                 TextSpan(
//                   text: "I agree to the ",
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.white70,
//                   ),
//                 ),
//                 TextSpan(
//                   text: "Terms of Service",
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 TextSpan(
//                   text: " and ",
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.white70,
//                   ),
//                 ),
//                 TextSpan(
//                   text: "Privacy Policy",
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // 10. Sign Up Button
// class CustomSignUpButton extends StatelessWidget {
//   final bool isLoading;
//   final VoidCallback onPressed;

//   const CustomSignUpButton({
//     super.key,
//     required this.isLoading,
//     required this.onPressed,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: double.infinity,
//       height: 52,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.white,
//           foregroundColor: Theme.of(context).colorScheme.primary,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           elevation: 0,
//         ),
//         onPressed: isLoading ? null : onPressed,
//         child: isLoading
//             ? SizedBox(
//                 height: 20,
//                 width: 20,
//                 child: CircularProgressIndicator(
//                   color: Theme.of(context).colorScheme.primary,
//                   strokeWidth: 2,
//                 ),
//               )
//             : Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.person_add_rounded,
//                     size: 20,
//                     color: Theme.of(context).colorScheme.primary,
//                   ),
//                   const SizedBox(width: 10),
//                   Text(
//                     "Create Account",
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w600,
//                       color: Theme.of(context).colorScheme.primary,
//                     ),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }

// // 11. Login Link
// class CustomLoginLink extends StatelessWidget {
//   const CustomLoginLink({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           "Already have an account? ",
//           style: TextStyle(
//             color: Colors.white70,
//             fontSize: 15,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             Navigator.pop(context);
//           },
//           child: const Text(
//             "Sign In",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 15,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // 12. Loading Overlay
// class CustomLoadingOverlay extends StatelessWidget {
//   const CustomLoadingOverlay({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.black.withOpacity(0.5),
//       child: const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(
//               valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//             ),
//             SizedBox(height: 16),
//             Text(
//               "Creating Account...",
//               style: TextStyle(color: Colors.white),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }



// lib/view/auth/signup_screen.dart
import 'package:apay/view/auth/signup_otp_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // States
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isTermsAccepted = false;
  bool isLoading = false;

  // Selected country code
  String selectedCountryCode = '+977';
  String selectedCurrency = 'NPR';

  // Dio instance
  late final Dio _dio;

  // Form key for validation
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Country data with phone codes and currencies
  final List<CountryData> countries = [
    CountryData(code: '+977', name: 'Nepal', currency: 'NPR', flag: '🇳🇵'),
    CountryData(code: '+91', name: 'India', currency: 'INR', flag: '🇮🇳'),
    CountryData(code: '+1', name: 'USA', currency: 'USD', flag: '🇺🇸'),
    CountryData(code: '+44', name: 'UK', currency: 'GBP', flag: '🇬🇧'),
    CountryData(code: '+61', name: 'Australia', currency: 'AUD', flag: '🇦🇺'),
    CountryData(code: '+81', name: 'Japan', currency: 'JPY', flag: '🇯🇵'),
    CountryData(code: '+86', name: 'China', currency: 'CNY', flag: '🇨🇳'),
    CountryData(code: '+82', name: 'South Korea', currency: 'KRW', flag: '🇰🇷'),
    CountryData(code: '+49', name: 'Germany', currency: 'EUR', flag: '🇩🇪'),
    CountryData(code: '+33', name: 'France', currency: 'EUR', flag: '🇫🇷'),
    CountryData(code: '+39', name: 'Italy', currency: 'EUR', flag: '🇮🇹'),
    CountryData(code: '+34', name: 'Spain', currency: 'EUR', flag: '🇪🇸'),
    CountryData(code: '+55', name: 'Brazil', currency: 'BRL', flag: '🇧🇷'),
    CountryData(code: '+7', name: 'Russia', currency: 'RUB', flag: '🇷🇺'),
    CountryData(code: '+20', name: 'Egypt', currency: 'EGP', flag: '🇪🇬'),
    CountryData(code: '+234', name: 'Nigeria', currency: 'NGN', flag: '🇳🇬'),
    CountryData(code: '+27', name: 'South Africa', currency: 'ZAR', flag: '🇿🇦'),
    CountryData(code: '+60', name: 'Malaysia', currency: 'MYR', flag: '🇲🇾'),
    CountryData(code: '+65', name: 'Singapore', currency: 'SGD', flag: '🇸🇬'),
    CountryData(code: '+66', name: 'Thailand', currency: 'THB', flag: '🇹🇭'),
    CountryData(code: '+62', name: 'Indonesia', currency: 'IDR', flag: '🇮🇩'),
    CountryData(code: '+63', name: 'Philippines', currency: 'PHP', flag: '🇵🇭'),
    CountryData(code: '+64', name: 'New Zealand', currency: 'NZD', flag: '🇳🇿'),
    CountryData(code: '+52', name: 'Mexico', currency: 'MXN', flag: '🇲🇽'),
    CountryData(code: '+54', name: 'Argentina', currency: 'ARS', flag: '🇦🇷'),
    CountryData(code: '+56', name: 'Chile', currency: 'CLP', flag: '🇨🇱'),
    CountryData(code: '+57', name: 'Colombia', currency: 'COP', flag: '🇨🇴'),
    CountryData(code: '+58', name: 'Venezuela', currency: 'VES', flag: '🇻🇪'),
    CountryData(code: '+92', name: 'Pakistan', currency: 'PKR', flag: '🇵🇰'),
    CountryData(code: '+880', name: 'Bangladesh', currency: 'BDT', flag: '🇧🇩'),
    CountryData(code: '+94', name: 'Sri Lanka', currency: 'LKR', flag: '🇱🇰'),
  ];

  // Store session cookie from registration
  String? _sessionCookie;

  @override
  void initState() {
    super.initState();
    _initDio();
  }

  void _initDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.amejpays.com',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        validateStatus: (status) => status! < 500,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptor to capture cookies
    _dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) {
          // Capture session cookie from response headers
          final cookieHeader = response.headers['set-cookie'];
          if (cookieHeader != null && cookieHeader.isNotEmpty) {
            _sessionCookie = cookieHeader.join('; ');
            print('🍪 Session cookie captured: $_sessionCookie');
          }
          handler.next(response);
        },
        onError: (error, handler) {
          print('❌ Dio Error: ${error.message}');
          handler.next(error);
        },
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Helper method to get currency based on country code
  String _getCurrencyFromCode(String countryCode) {
    final country = countries.firstWhere(
      (c) => c.code == countryCode,
      orElse: () => countries.first,
    );
    return country.currency;
  }

  // Validate email format
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  // Validate phone number
  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your phone number';
    }
    if (value.length < 9) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  // Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&])[A-Za-z\d@$!%*#?&]{8,}$')
        .hasMatch(value)) {
      return 'Password must contain letters, numbers, and special characters';
    }
    return null;
  }

  // Validate confirm password
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Show snackbar message
  void showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Helper method to extract error messages
  String _extractErrorMessage(dynamic data) {
    if (data == null) return 'Registration failed. Please try again.';
    if (data is String) return data;
    
    if (data is Map) {
      if (data['message'] != null && data['message'].toString().isNotEmpty) {
        return data['message'].toString();
      }
      
      if (data['errors'] != null) {
        final errors = data['errors'];
        if (errors is Map) {
          List<String> errorMessages = [];
          errors.forEach((key, value) {
            if (value is List) {
              errorMessages.add('${_capitalize(key)}: ${value.join(', ')}');
            } else if (value is String) {
              errorMessages.add('${_capitalize(key)}: $value');
            } else if (value is Map) {
              errorMessages.add(_extractErrorMessage(value));
            } else if (value != null) {
              errorMessages.add(value.toString());
            }
          });
          return errorMessages.join('; ');
        } else if (errors is List) {
          return errors.join(', ');
        } else if (errors is String) {
          return errors;
        }
      }
      
      if (data['error'] != null) {
        return data['error'].toString();
      }
      
      if (data['detail'] != null) {
        return data['detail'].toString();
      }
    }
    
    if (data is List) {
      return data.join(', ');
    }
    
    return 'Registration failed. Please try again.';
  }

  String _capitalize(String str) {
    if (str.isEmpty) return str;
    return str[0].toUpperCase() + str.substring(1);
  }

  Future<void> sendOtp() async {
    print('\n========== STEP 1: SEND OTP ==========');
    print('🔵 Starting registration process...');

    // Validate form
    if (!_formKey.currentState!.validate()) {
      print('❌ Form validation failed');
      return;
    }

    if (!isTermsAccepted) {
      print('❌ Terms & Conditions not accepted');
      showSnackBar('Please accept Terms & Conditions');
      return;
    }

    setState(() {
      isLoading = true;
    });

    // Get currency based on selected country code
    final currency = _getCurrencyFromCode(selectedCountryCode);

    // Prepare request body with all required fields
    final Map<String, dynamic> requestBody = {
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
      'confirm_password': _confirmPasswordController.text,
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'phone_number': _phoneController.text.trim(),
      'phone_country_code': selectedCountryCode,
      'default_currency': currency,
    };

    // Add middle name only if not empty
    if (_middleNameController.text.trim().isNotEmpty) {
      requestBody['middle_name'] = _middleNameController.text.trim();
    }

    print('\n📤 Sending Registration Request:');
    print('📍 URL: /v1/auth/register');
    print('📦 Request Body: $requestBody');
    print('🌍 Selected Country: $selectedCountryCode');
    print('💰 Currency: $currency');

    try {
      final response = await _dio.post(
        '/v1/auth/register',
        data: requestBody,
      );

      print('\n📥 Received Response:');
      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.data}');

      if (response.statusCode == 200 && response.data['success'] == true) {
        print('\n✅ Registration successful! OTP sent!');
        print('📝 Server Response: ${response.data['message']}');

        setState(() {
          isLoading = false;
        });

        // Get the email from response (server might have modified it)
        final String responseEmail = response.data['email'] ?? _emailController.text.trim();
        
        // Show success snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.data['message'] ?? 'OTP sent successfully!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Navigate to OTP screen with session cookie
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OTPScreen(
              email: responseEmail, // Use email from response
              isRegistration: true,
              userData: requestBody,
              sessionCookie: _sessionCookie, // Pass the session cookie
              otpSentTime: DateTime.now(),
            ),
          ),
        );
      } else {
        String errorMessage = _extractErrorMessage(response.data);
        print('\n❌ Registration failed!');
        print('⚠️ Error: $errorMessage');
        showSnackBar(errorMessage);
        setState(() {
          isLoading = false;
        });
      }
    } on DioException catch (e) {
      print('\n❌ Dio Error: ${e.type}');
      String errorMessage = 'Network error occurred';

      if (e.response != null) {
        print('Response data: ${e.response?.data}');
        if (e.response!.data != null) {
          errorMessage = _extractErrorMessage(e.response!.data);
        } else {
          errorMessage = 'Server error: ${e.response?.statusCode}';
        }
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout. Please check your internet.';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Receive timeout. Please try again.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'No internet connection.';
      }

      print('⚠️ Error: $errorMessage');
      showSnackBar(errorMessage);
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print('\n❌ Unexpected Error!');
      print('⚠️ Exception: $e');
      showSnackBar('An unexpected error occurred. Please try again.');
      setState(() {
        isLoading = false;
      });
    }

    print('========== END STEP 1 ==========\n');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        await SystemNavigator.pop();
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).colorScheme.primary,
                const Color(0xff2FE0D0)
              ],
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
                        const CustomBackButton(),
                        const SizedBox(height: 24),
                        const CustomLogo(),
                        const SizedBox(height: 24),
                        const CustomTitle(),
                        const SizedBox(height: 40),
                        
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              CustomTextField(
                                controller: _firstNameController,
                                hintText: "First Name *",
                                prefixIcon: Icons.person_outline,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'First name is required';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                controller: _middleNameController,
                                hintText: "Middle Name",
                                prefixIcon: Icons.person_outline,
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                controller: _lastNameController,
                                hintText: "Last Name *",
                                prefixIcon: Icons.person_outline,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Last name is required';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                controller: _emailController,
                                hintText: "Email Address *",
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: validateEmail,
                              ),
                              const SizedBox(height: 16),
                              CustomPhoneField(
                                controller: _phoneController,
                                selectedCountryCode: selectedCountryCode,
                                onCountryChanged: (code) {
                                  setState(() {
                                    selectedCountryCode = code;
                                  });
                                },
                                countries: countries,
                                validator: validatePhone,
                              ),
                              const SizedBox(height: 16),
                              CustomPasswordField(
                                controller: _passwordController,
                                hintText: "Password *",
                                isVisible: isPasswordVisible,
                                onVisibilityToggle: () {
                                  setState(() {
                                    isPasswordVisible = !isPasswordVisible;
                                  });
                                },
                                validator: validatePassword,
                              ),
                              const SizedBox(height: 16),
                              CustomPasswordField(
                                controller: _confirmPasswordController,
                                hintText: "Confirm Password *",
                                isVisible: isConfirmPasswordVisible,
                                onVisibilityToggle: () {
                                  setState(() {
                                    isConfirmPasswordVisible =
                                        !isConfirmPasswordVisible;
                                  });
                                },
                                validator: validateConfirmPassword,
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        CustomTermsCheckbox(
                          value: isTermsAccepted,
                          onChanged: (value) {
                            setState(() {
                              isTermsAccepted = value;
                            });
                          },
                        ),
                        const SizedBox(height: 32),
                        CustomSignUpButton(
                          isLoading: isLoading,
                          onPressed: sendOtp,
                        ),
                        const SizedBox(height: 24),
                        const CustomLoginLink(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                if (isLoading) const CustomLoadingOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============== DATA MODEL ==============
class CountryData {
  final String code;
  final String name;
  final String currency;
  final String flag;

  CountryData({
    required this.code,
    required this.name,
    required this.currency,
    required this.flag,
  });
}

// ============== EXTRACTED WIDGETS ==============

// 1. Back Button Widget
class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.black87,
          size: 20,
        ),
      ),
    );
  }
}

// 2. Logo Widget
class CustomLogo extends StatelessWidget {
  const CustomLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/images/logo.png',
        height: 80,
        width: 80,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.account_balance_wallet,
              size: 50,
              color: Colors.white,
            ),
          );
        },
      ),
    );
  }
}

// 3. Title Widget
class CustomTitle extends StatelessWidget {
  const CustomTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          "Create Account",
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8),
        Text(
          "Sign up to get started",
          style: TextStyle(fontSize: 16, color: Colors.white70),
        ),
      ],
    );
  }
}

// 4. Text Field Widget
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool isPassword;
  final bool isVisible;
  final VoidCallback? onVisibilityToggle;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.validator,
    this.isPassword = false,
    this.isVisible = false,
    this.onVisibilityToggle,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && !isVisible,
      style: const TextStyle(fontSize: 16, color: Colors.black87),
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.95),
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 15, color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, size: 20, color: Colors.grey)
            : null,
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isVisible ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                  size: 20,
                ),
                onPressed: onVisibilityToggle,
              )
            : null,
      ),
    );
  }
}

// 5. Password Field Widget
class CustomPasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isVisible;
  final VoidCallback onVisibilityToggle;
  final String? Function(String?)? validator;

  const CustomPasswordField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.isVisible,
    required this.onVisibilityToggle,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: !isVisible,
      style: const TextStyle(fontSize: 16, color: Colors.black87),
      validator: validator,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.95),
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 15, color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        prefixIcon: const Icon(
          Icons.lock_outline,
          size: 20,
          color: Colors.grey,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            isVisible ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey,
            size: 20,
          ),
          onPressed: onVisibilityToggle,
        ),
      ),
    );
  }
}

// 6. Phone Field with Country Code Dropdown - IMPROVED VERSION
class CustomPhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String selectedCountryCode;
  final ValueChanged<String> onCountryChanged;
  final List<CountryData> countries;
  final String? Function(String?)? validator;

  const CustomPhoneField({
    super.key,
    required this.controller,
    required this.selectedCountryCode,
    required this.onCountryChanged,
    required this.countries,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(fontSize: 16, color: Colors.black87),
      keyboardType: TextInputType.phone,
      validator: validator,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.95),
        hintText: "Phone Number *",
        hintStyle: const TextStyle(fontSize: 15, color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
        prefixIcon: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          margin: const EdgeInsets.only(left: 4, right: 4),
          child: GestureDetector(
            onTap: () {
              _showCountryPicker(context);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _getCountryFlag(selectedCountryCode),
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 4),
                Text(
                  selectedCountryCode,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.arrow_drop_down,
                  size: 22,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 80,
          maxHeight: 40,
        ),
      ),
    );
  }

  String _getCountryFlag(String code) {
    final country = countries.firstWhere(
      (c) => c.code == code,
      orElse: () => countries.first,
    );
    return country.flag;
  }

void _showCountryPicker(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            const Text(
              'Select Country',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Search Field - Wrap with Expanded and use Flexible
            Expanded(
              child: CountrySearchField(
                countries: countries,
                onCountrySelected: (country) {
                  onCountryChanged(country.code);
                  Navigator.pop(context);
                },
                selectedCountryCode: selectedCountryCode,
              ),
            ),
          ],
        ),
      );
    },
  );
}
}

class CountrySearchField extends StatefulWidget {
  final List<CountryData> countries;
  final Function(CountryData) onCountrySelected;
  final String selectedCountryCode;

  const CountrySearchField({
    super.key,
    required this.countries,
    required this.onCountrySelected,
    required this.selectedCountryCode,
  });

  @override
  State<CountrySearchField> createState() => _CountrySearchFieldState();
}

class _CountrySearchFieldState extends State<CountrySearchField> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Filter countries based on search query
    final filteredCountries = _searchQuery.isEmpty
        ? widget.countries
        : widget.countries.where((country) {
            return country.name.toLowerCase().contains(_searchQuery) ||
                country.code.contains(_searchQuery) ||
                country.currency.toLowerCase().contains(_searchQuery);
          }).toList();

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value.toLowerCase().trim();
              });
            },
            decoration: InputDecoration(
              hintText: 'Search country...',
              hintStyle: TextStyle(color: Colors.grey.shade500),
              prefixIcon: Icon(
                Icons.search,
                color: Colors.grey.shade600,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Show filtered results count
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${filteredCountries.length} countries found',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Use Flexible with fit: FlexFit.tight to properly constrain the ListView
        Flexible(
          fit: FlexFit.tight,
          child: CountryListView(
            countries: filteredCountries,
            selectedCountryCode: widget.selectedCountryCode,
            onCountrySelected: widget.onCountrySelected,
          ),
        ),
      ],
    );
  }
}

// 8. Country List View Widget - UPDATED
class CountryListView extends StatelessWidget {
  final List<CountryData> countries;
  final String selectedCountryCode;
  final Function(CountryData) onCountrySelected;

  const CountryListView({
    super.key,
    required this.countries,
    required this.selectedCountryCode,
    required this.onCountrySelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: countries.length,
      itemBuilder: (context, index) {
        final country = countries[index];
        return ListTile(
          leading: Text(
            country.flag,
            style: const TextStyle(fontSize: 28),
          ),
          title: Text(
            country.name,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            '${country.code} • ${country.currency}',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
          trailing: country.code == selectedCountryCode
              ? Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                )
              : null,
          onTap: () => onCountrySelected(country),
        );
      },
    );
  }
}

// 9. Terms and Conditions Checkbox
class CustomTermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const CustomTermsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          height: 24,
          width: 24,
          child: Checkbox(
            value: value,
            onChanged: (value) => onChanged(value ?? false),
            activeColor: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: "I agree to the ",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
                TextSpan(
                  text: "Terms of Service",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: " and ",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
                TextSpan(
                  text: "Privacy Policy",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// 10. Sign Up Button
class CustomSignUpButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const CustomSignUpButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Theme.of(context).colorScheme.primary,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_add_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// 11. Login Link
class CustomLoginLink extends StatelessWidget {
  const CustomLoginLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Already have an account? ",
          style: TextStyle(
            color: Colors.white70,
            fontSize: 15,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: const Text(
            "Sign In",
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// 12. Loading Overlay
class CustomLoadingOverlay extends StatelessWidget {
  const CustomLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            SizedBox(height: 16),
            Text(
              "Creating Account...",
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}