import 'package:apay/view/auth/signup_otp_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // States
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isTermsAccepted = false;
  bool isLoading = false;

  // Dio instance
  late final Dio _dio;

  // Form key for validation
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
        validateStatus: (status) => status! < 500, // Accept all status codes
        headers: {'Content-Type': 'application/json'},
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

  // Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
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








  

// Helper method to extract error messages from various response formats
String _extractErrorMessage(dynamic data) {
  if (data == null) return 'Registration failed. Please try again.';
  
  // If data is a String, return it directly
  if (data is String) return data;
  
  // If data is a Map
  if (data is Map) {
    // Check for 'message' field
    if (data['message'] != null && data['message'].toString().isNotEmpty) {
      return data['message'].toString();
    }
    
    // Check for 'errors' field
    if (data['errors'] != null) {
      final errors = data['errors'];
      
      // If errors is a Map (like in your case)
      if (errors is Map) {
        List<String> errorMessages = [];
        errors.forEach((key, value) {
          if (value is List) {
            // Handle list of errors
            errorMessages.add('${_capitalize(key)}: ${value.join(', ')}');
          } else if (value is String) {
            errorMessages.add('${_capitalize(key)}: $value');
          } else if (value is Map) {
            // Recursive extraction for nested errors
            errorMessages.add(_extractErrorMessage(value));
          } else if (value != null) {
            errorMessages.add(value.toString());
          }
        });
        return errorMessages.join('; ');
      } 
      // If errors is a List
      else if (errors is List) {
        return errors.join(', ');
      }
      // If errors is a String
      else if (errors is String) {
        return errors;
      }
    }
    
    // Check for 'error' field
    if (data['error'] != null) {
      return data['error'].toString();
    }
    
    // Check for 'detail' field (common in DRF)
    if (data['detail'] != null) {
      return data['detail'].toString();
    }
    
    // If the whole response is an error object with specific fields
    if (data.containsKey('first_name') || data.containsKey('email') || data.containsKey('password')) {
      List<String> errors = [];
      data.forEach((key, value) {
        if (value is List) {
          errors.add('${_capitalize(key)}: ${value.join(', ')}');
        } else if (value is String) {
          errors.add('${_capitalize(key)}: $value');
        }
      });
      if (errors.isNotEmpty) {
        return errors.join('; ');
      }
    }
  }
  
  // If data is a List
  if (data is List) {
    return data.join(', ');
  }
  
  return 'Registration failed. Please try again.';
}

// Helper method to capitalize field names
String _capitalize(String str) {
  if (str.isEmpty) return str;
  return str[0].toUpperCase() + str.substring(1);
}

  // // Step 1: User Registration - Send OTP for email verification
  // Future<void> sendOtp() async {
  //   print('\n========== STEP 1: SEND OTP ==========');
  //   print('🔵 Starting registration process...');

  //   // Validate form
  //   if (!_formKey.currentState!.validate()) {
  //     print('❌ Form validation failed');
  //     return;
  //   }

  //   if (!isTermsAccepted) {
  //     print('❌ Terms & Conditions not accepted');
  //     showSnackBar('Please accept Terms & Conditions');
  //     return;
  //   }

  //   setState(() {
  //     isLoading = true;
  //   });

  //   // Prepare request body (excluding middle_name if empty)
  //   final Map<String, dynamic> requestBody = {
  //     'email': _emailController.text.trim(),
  //     'password': _passwordController.text,
  //     'confirm_password': _confirmPasswordController.text,
  //     'first_name': _firstNameController.text.trim(),
  //     'last_name': _lastNameController.text.trim(),
  //   };

  //   // Add middle name only if not empty
  //   if (_middleNameController.text.trim().isNotEmpty) {
  //     requestBody['middle_name'] = _middleNameController.text.trim();
  //   }

  //   print('\n📤 Sending OTP Request:');
  //   print('📍 URL: /v1/auth/register');
  //   print('📦 Request Body: $requestBody');

  //   try {
  //     final response = await _dio.post(
  //       '/v1/auth/register',
  //       data: requestBody,
  //       options: Options(headers: {'Content-Type': 'application/json'}),
  //     );

  //     print('\n📥 Received Response:');
  //     print('📊 Status Code: ${response.statusCode}');
  //     print('📄 Response Body: ${response.data}');

  //     if (response.statusCode == 200 && response.data['success'] == true) {
  //       print('\n✅ OTP sent successfully!');
  //       print('📝 Server Response: ${response.data['message']}');

  //       // Extract session cookie if any
  //       String? sessionCookie;
  //       if (response.headers['set-cookie'] != null) {
  //         sessionCookie = response.headers['set-cookie']!.join('; ');
  //         print('🍪 Session cookie received');
  //       }

  //       setState(() {
  //         isLoading = false;
  //       });

  //       // Navigate to OTP screen with user data and session
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(
  //           builder: (context) => OTPScreen(
  //             email: _emailController.text.trim(),
  //             isRegistration: true,
  //             userData: requestBody,
  //             sessionCookie: sessionCookie,
  //             otpSentTime: DateTime.now(), // Pass the time OTP was sent
  //           ),
  //         ),
  //       );

  //       showSnackBar(
  //         response.data['message'] ?? 'OTP sent successfully!',
  //         isError: false,
  //       );
  //     } else {
  //       String errorMessage =
  //           response.data['message'] ??
  //           'Registration failed. Please try again.';
  //       print('\n❌ OTP sending failed!');
  //       print('⚠️ Error: $errorMessage');
  //       showSnackBar(errorMessage);
  //       setState(() {
  //         isLoading = false;
  //       });
  //     }
  //   } on DioException catch (e) {
  //     print('\n❌ Dio Error: ${e.type}');
  //     String errorMessage = 'Network error occurred';

  //     if (e.response != null) {
  //       print('Response data: ${e.response?.data}');
  //       if (e.response!.data != null && e.response!.data['message'] != null) {
  //         errorMessage = e.response!.data['message'];
  //       } else {
  //         errorMessage = 'Server error: ${e.response?.statusCode}';
  //       }
  //     } else if (e.type == DioExceptionType.connectionTimeout) {
  //       errorMessage = 'Connection timeout. Please check your internet.';
  //     } else if (e.type == DioExceptionType.receiveTimeout) {
  //       errorMessage = 'Receive timeout. Please try again.';
  //     } else if (e.type == DioExceptionType.connectionError) {
  //       errorMessage = 'No internet connection.';
  //     }

  //     print('⚠️ Error: $errorMessage');
  //     showSnackBar(errorMessage);
  //     setState(() {
  //       isLoading = false;
  //     });
  //   } catch (e) {
  //     print('\n❌ Unexpected Error!');
  //     print('⚠️ Exception: $e');
  //     showSnackBar('An unexpected error occurred. Please try again.');
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }

  //   print('========== END STEP 1 ==========\n');
  // }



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

  // Prepare request body (excluding middle_name if empty)
  final Map<String, dynamic> requestBody = {
    'email': _emailController.text.trim(),
    'password': _passwordController.text,
    'confirm_password': _confirmPasswordController.text,
    'first_name': _firstNameController.text.trim(),
    'last_name': _lastNameController.text.trim(),
  };

  // Add middle name only if not empty
  if (_middleNameController.text.trim().isNotEmpty) {
    requestBody['middle_name'] = _middleNameController.text.trim();
  }

  print('\n📤 Sending OTP Request:');
  print('📍 URL: /v1/auth/register');
  print('📦 Request Body: $requestBody');

  try {
    final response = await _dio.post(
      '/v1/auth/register',
      data: requestBody,
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    print('\n📥 Received Response:');
    print('📊 Status Code: ${response.statusCode}');
    print('📄 Response Body: ${response.data}');

    if (response.statusCode == 200 && response.data['success'] == true) {
      print('\n✅ OTP sent successfully!');
      print('📝 Server Response: ${response.data['message']}');

      // Extract session cookie if any
      String? sessionCookie;
      if (response.headers['set-cookie'] != null) {
        sessionCookie = response.headers['set-cookie']!.join('; ');
        print('🍪 Session cookie received');
      }

      setState(() {
        isLoading = false;
      });

      // Navigate to OTP screen with user data and session
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OTPScreen(
            email: _emailController.text.trim(),
            isRegistration: true,
            userData: requestBody,
            sessionCookie: sessionCookie,
            otpSentTime: DateTime.now(), // Pass the time OTP was sent
          ),
        ),
      );

      showSnackBar(
        response.data['message'] ?? 'OTP sent successfully!',
        isError: false,
      );
    } else {
      // Extract error message from response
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
      // Try to extract error message from Dio response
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
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.black87,
                              size: 20,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Center(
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
                        ),

                        const SizedBox(height: 24),

                        /// Title
                        const Text(
                          "Create Account",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          "Sign up to get started",
                          style: TextStyle(fontSize: 16, color: Colors.white70),
                        ),

                        const SizedBox(height: 40),

                        /// Registration Form
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              /// First Name Field
                              _buildTextField(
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

                              /// Middle Name Field
                              _buildTextField(
                                controller: _middleNameController,
                                hintText: "Middle Name",
                                prefixIcon: Icons.person_outline,
                              ),

                              const SizedBox(height: 16),

                              /// Last Name Field
                              _buildTextField(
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

                              /// Email Field
                              _buildTextField(
                                controller: _emailController,
                                hintText: "Email Address *",
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: validateEmail,
                              ),

                              const SizedBox(height: 16),

                              /// Phone Number Field
                              _buildTextField(
                                controller: _phoneController,
                                hintText: "Phone Number",
                                prefixIcon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                              ),

                              const SizedBox(height: 16),

                              /// Password Field
                              TextFormField(
                                controller: _passwordController,
                                obscureText: !isPasswordVisible,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                                validator: validatePassword,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.95),
                                  hintText: "Password *",
                                  hintStyle: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.grey,
                                  ),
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
                                      isPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.grey,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        isPasswordVisible = !isPasswordVisible;
                                      });
                                    },
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),

                              /// Confirm Password Field
                              TextFormField(
                                controller: _confirmPasswordController,
                                obscureText: !isConfirmPasswordVisible,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                                validator: validateConfirmPassword,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.95),
                                  hintText: "Confirm Password *",
                                  hintStyle: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.grey,
                                  ),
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
                                      isConfirmPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.grey,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        isConfirmPasswordVisible =
                                            !isConfirmPasswordVisible;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// Terms & Conditions
                        Row(
                          children: [
                            SizedBox(
                              height: 24,
                              width: 24,
                              child: Checkbox(
                                value: isTermsAccepted,
                                onChanged: (value) {
                                  setState(() {
                                    isTermsAccepted = value ?? false;
                                  });
                                },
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
                        ),

 SizedBox(height: 32),

                        /// Sign Up Button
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
                            onPressed: isLoading ? null : sendOtp,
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
                                : const Text(
                                    "Sign Up",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        /// Divider
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: Colors.white.withOpacity(0.3),
                                thickness: 0.8,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                "Or Register with",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Colors.white.withOpacity(0.3),
                                thickness: 0.8,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        /// Social Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _socialButton(
                              icon: FontAwesomeIcons.google,
                              label: "Google",
                              color: const Color(0xffDE4032),
                              onTap: () {},
                            ),
                            const SizedBox(width: 16),
                            _socialButton(
                              icon: FontAwesomeIcons.facebookF,
                              label: "Facebook",
                              color: Colors.blue,
                              onTap: () {},
                            ),
                          ],
                        ),

                        const SizedBox(height: 48),

                        /// Login Text
                        Row(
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
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                /// Loading Overlay
                if (isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            "Sending OTP...",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    IconData? prefixIcon,
    Widget? icon,
    bool isPassword = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int? maxLength,
    TextAlign textAlign = TextAlign.start,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(fontSize: 16, color: Colors.black87),
      keyboardType: keyboardType,
      textAlign: textAlign,
      maxLength: maxLength,
      validator: validator,
      decoration: InputDecoration(
        counterText: "",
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
        suffixIcon: icon,
      ),
    );
  }

  Widget _socialButton({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FaIcon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
