// // lib/view/auth/login_screen.dart
// import 'package:apay/data/datasources/cache_service.dart';
// import 'package:apay/presentation/controllers/auth_controller.dart';
// import 'package:apay/service/biometric_service.dart';
// import 'package:apay/service/shared_preference.dart';
// import 'package:apay/view/auth/biometric_setup_screen.dart';
// import 'package:apay/view/auth/forget_password.dart';
// import 'package:apay/view/home_screen.dart';
// import 'package:apay/view/sign_up.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:get/get.dart';

// class LoginScreen extends StatefulWidget {
//  LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   bool isPasswordVisible = false;
//   bool isLoading = false;

//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();

//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: 'https://api.amejpays.com',
//       connectTimeout: const Duration(seconds: 30),
//       receiveTimeout: const Duration(seconds: 30),
//       headers: {'Content-Type': 'application/json'},
//     ),
//   );

//   final PreferencesService _prefs = PreferencesService();

//   @override
//   void dispose() {
//     emailController.dispose();
//     passwordController.dispose();
//     super.dispose();
//   }

//   Future<void> loginUser() async {
//     if (emailController.text.isEmpty) {
//       _showSnackBar('Please enter your email', Colors.red);
//       return;
//     }
//     if (passwordController.text.isEmpty) {
//       _showSnackBar('Please enter your password', Colors.red);
//       return;
//     }

//     setState(() {
//       isLoading = true;
//     });

//     try {
//       final response = await _dio.post(
//         '/v1/auth/login',
//         data: {
//           'email': emailController.text,
//           'password': passwordController.text,
//         },
//       );

//       if (response.statusCode == 200 && response.data['success'] == true) {
//         final accessToken = response.data['tokens']['access'];
//         final refreshToken = response.data['tokens']['refresh'];
//         final user = response.data['user'];

//         await CacheService().clearAllCache();

//         await _prefs.saveAuthToken(accessToken);
//         await _prefs.saveRefreshToken(refreshToken);
//         await _prefs.saveUserInfo(
//           userId: user['id'].toString(),
//           email: user['email'],
//           fullName: user['full_name'],
//           image: user['image'] ?? '',
//         );

//         _showSnackBar(
//           response.data['message'] ?? 'Login successful',
//           Colors.green,
//         );

//         final biometricService = BiometricService();
//         final canUseBiometric = await biometricService.isDeviceSupported();
//         final hasMpin = user['has_mpin'] == true;

//         if (canUseBiometric && hasMpin) {
//           _showBiometricSetupDialog();
//         } else {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const HomeScreen()),
//           );
//         }
//       } else {
//         _showSnackBar(response.data['message'] ?? 'Login failed', Colors.red);
//       }
//     } on DioException catch (e) {
//       String errorMessage = 'Network error occurred';
//       if (e.response != null && e.response!.data != null) {
//         errorMessage = e.response!.data['message'] ?? 'Server error';
//       } else if (e.type == DioExceptionType.connectionTimeout) {
//         errorMessage = 'Connection timeout';
//       } else if (e.type == DioExceptionType.connectionError) {
//         errorMessage = 'No internet connection';
//       }
//       _showSnackBar(errorMessage, Colors.red);
//     } catch (e) {
//       _showSnackBar('An unexpected error occurred', Colors.red);
//     } finally {
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }

//   void _showSnackBar(String message, Color color) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: color,
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }

//   Future<void> _showBiometricSetupDialog() async {
//     final biometricService = BiometricService();
//     final biometricType = await biometricService.getAvailableBiometricType();
//     String biometricName;
//     switch (biometricType) {
//       case AppBiometricType.face:
//         biometricName = 'Face ID';
//         break;
//       case AppBiometricType.fingerprint:
//         biometricName = 'Fingerprint';
//         break;
//       case AppBiometricType.iris:
//         biometricName = 'Iris';
//         break;
//       default:
//         biometricName = 'Biometric';
//     }

//     if (!mounted) return;

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Column(
//           children: [
//             Container(
//  padding: EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 biometricType == AppBiometricType.face
//                     ? Icons.face
//                     : Icons.fingerprint,
//                 color: Theme.of(context).colorScheme.primary,
//                 size: 40,
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Enable Quick Login',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//         content: Text(
//           'Would you like to enable $biometricName for faster and more secure access to your account?',
//           textAlign: TextAlign.center,
//           style: const TextStyle(fontSize: 16),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pushReplacement(
//                 context,
//  MaterialPageRoute(builder: (context) => HomeScreen()),
//               );
//             },
//  child: Text('Skip'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             onPressed: () async {
//               Navigator.pop(context);
//               final result = await Navigator.push<bool>(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => BiometricSetupScreen(),
//                 ),
//               );

//               if (!mounted) return;

//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (context) => const HomeScreen()),
//               );
//             },
//             child: const Text('Enable'),
//           ),
//         ],
//       ),
//     );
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
//  decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [Theme.of(context).colorScheme.primary, Color(0xff2FE0D0)],
//             ),
//           ),
//           child: SafeArea(
//             child: SingleChildScrollView(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 8),
//                     // Back Button
//                     Container(
//                       height: 42,
//                       width: 42,
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.08),
//                             blurRadius: 8,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: IconButton(
//                         padding: EdgeInsets.zero,
//                         onPressed: () async {
//                           await SystemNavigator.pop();
//                         },
//                         icon: const Icon(
//                           Icons.arrow_back_ios_new,
//                           color: Colors.black87,
//                           size: 20,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     // Logo
//                     Center(
//                       child: Image.asset(
//                         'assets/images/logo.png',
//                         height: 80,
//                         width: 80,
//                         fit: BoxFit.contain,
//                         errorBuilder: (context, error, stackTrace) {
//                           return Container(
//                             height: 80,
//                             width: 80,
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             child: const Icon(
//                               Icons.account_balance_wallet,
//                               size: 50,
//                               color: Colors.white,
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     const Text(
//                       "Welcome Back",
//                       style: TextStyle(
//                         fontSize: 32,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     const Text(
//                       "Sign in to continue",
//                       style: TextStyle(fontSize: 16, color: Colors.white70),
//                     ),
//                     const SizedBox(height: 40),
//                     // Email Field
//                     _buildTextField(
//                       hintText: "Email or Username",
//                       prefixIcon: Icons.email_outlined,
//                       controller: emailController,
//                     ),
//                     const SizedBox(height: 20),
//                     // Password Field
//                     _buildTextField(
//                       hintText: "Password",
//                       isPassword: true,
//                       prefixIcon: Icons.lock_outline,
//                       controller: passwordController,
//                       icon: IconButton(
//                         icon: Icon(
//                           isPasswordVisible
//                               ? Icons.visibility
//                               : Icons.visibility_off,
//                           color: Colors.grey,
//                           size: 20,
//                         ),
//                         onPressed: () {
//                           setState(() {
//                             isPasswordVisible = !isPasswordVisible;
//                           });
//                         },
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     // Forgot Password
//                     Align(
//                       alignment: Alignment.centerRight,
//                       child: TextButton(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) =>
//                                   const ForgotPasswordScreen(),
//                             ),
//                           );
//                         },
//                         style: TextButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 8),
//                         ),
//                         child: const Text(
//                           "Forgot Password?",
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.white70,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                     ),
//  SizedBox(height: 32),
//                     // Login Button
//                     SizedBox(
//                       width: double.infinity,
//                       height: 52,
//                       child: ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//  backgroundColor: Theme.of(context).colorScheme.primary,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           elevation: 0,
//                         ),
//                         onPressed: isLoading ? null : loginUser,
//                         child: isLoading
//                             ? const SizedBox(
//                                 height: 20,
//                                 width: 20,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2,
//                                 ),
//                               )
//                             : const Text(
//                                 "Sign In",
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     // Sign Up Button
//                     SizedBox(
//                       width: double.infinity,
//                       height: 48,
//                       child: ElevatedButton(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//  builder: (context) => SignupScreen(),
//                             ),
//                           );
//                         },
//                         style: ElevatedButton.styleFrom(
                          
//  foregroundColor: Theme.of(context).colorScheme.primary,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           elevation: 2,
//                         ),
//                         child: const Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(Icons.person_add_rounded, size: 20),
//                             SizedBox(width: 8),
//                             Text(
//                               "Sign Up",
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required String hintText,
//     IconData? prefixIcon,
//     Widget? icon,
//     bool isPassword = false,
//     required TextEditingController controller,
//   }) {
//     return Container(
//       height: 54,
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.95),
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextField(
//         controller: controller,
//         obscureText: isPassword && !isPasswordVisible,
//         style: const TextStyle(fontSize: 16, color: Colors.black87),
//         decoration: InputDecoration(
//           border: InputBorder.none,
//           hintText: hintText,
//           hintStyle: const TextStyle(fontSize: 15, color: Colors.grey),
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 18,
//             vertical: 16,
//           ),
//           prefixIcon: prefixIcon != null
//               ? Icon(prefixIcon, size: 20, color: Colors.grey)
//               : null,
//           suffixIcon: icon,
//         ),
//       ),
//     );
//   }
// }




// lib/view/auth/login_screen.dart
import 'package:apay/data/datasources/cache_service.dart';
import 'package:apay/model/auth.dart';
import 'package:apay/presentation/controllers/auth_controller.dart';
import 'package:apay/service/biometric_service.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:apay/view/auth/biometric_setup_screen.dart';
import 'package:apay/view/auth/forget_password.dart';
import 'package:apay/view/home_screen.dart';
import 'package:apay/view/sign_up.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isPasswordVisible = false;
  bool isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.amejpays.com',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  final PreferencesService _prefs = PreferencesService();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> loginUser() async {
    if (emailController.text.isEmpty) {
      _showSnackBar('Please enter your email', Colors.red);
      return;
    }
    if (passwordController.text.isEmpty) {
      _showSnackBar('Please enter your password', Colors.red);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await _dio.post(
        '/v1/auth/login',
        data: {
          'email': emailController.text,
          'password': passwordController.text,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        // Parse the complete response
        final loginResponse = LoginResponse.fromJson(response.data);
        
        // Save tokens
        await _prefs.saveAuthToken(loginResponse.tokens.access);
        await _prefs.saveRefreshToken(loginResponse.tokens.refresh);
        
        // Save user info
        await _prefs.saveUserInfo(
          userId: loginResponse.user.id.toString(),
          email: loginResponse.user.email,
          fullName: loginResponse.user.fullName,
          image: '', // Add image if available
        );
        
        // IMPORTANT: Save complete login response with currency rates
        await _prefs.saveLoginResponse(loginResponse);
        
        // Also save currency rates separately for quick access
        await _prefs.saveCurrencyRates(loginResponse.currencyRates);
        
        print('✅ Login successful - User: ${loginResponse.user.fullName}');
        print('✅ Currency rates loaded: ${loginResponse.currencyRates.rates.length} currencies');
        
        // Clear cache if needed
        await CacheService().clearAllCache();

        _showSnackBar(
          response.data['message'] ?? 'Login successful',
          Colors.green,
        );

        final biometricService = BiometricService();
        final canUseBiometric = await biometricService.isDeviceSupported();
        final hasMpin = loginResponse.user.hasMpin;

        if (canUseBiometric && hasMpin) {
          _showBiometricSetupDialog();
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        _showSnackBar(response.data['message'] ?? 'Login failed', Colors.red);
      }
    } on DioException catch (e) {
      String errorMessage = 'Network error occurred';
      if (e.response != null && e.response!.data != null) {
        errorMessage = e.response!.data['message'] ?? 'Server error';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'No internet connection';
      }
      _showSnackBar(errorMessage, Colors.red);
    } catch (e) {
      _showSnackBar('An unexpected error occurred', Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showBiometricSetupDialog() async {
    final biometricService = BiometricService();
    final biometricType = await biometricService.getAvailableBiometricType();
    String biometricName;
    switch (biometricType) {
      case AppBiometricType.face:
        biometricName = 'Face ID';
        break;
      case AppBiometricType.fingerprint:
        biometricName = 'Fingerprint';
        break;
      case AppBiometricType.iris:
        biometricName = 'Iris';
        break;
      default:
        biometricName = 'Biometric';
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                biometricType == AppBiometricType.face
                    ? Icons.face
                    : Icons.fingerprint,
                color: Theme.of(context).colorScheme.primary,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Enable Quick Login',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'Would you like to enable $biometricName for faster and more secure access to your account?',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            },
            child: Text('Skip'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) => BiometricSetupScreen(),
                ),
              );

              if (!mounted) return;

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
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
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const CustomBackButton(),
                    const SizedBox(height: 24),
                    const CustomLogo(),
                    const SizedBox(height: 16),
                    const Text(
                      "Welcome Back",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Sign in to continue",
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                    const SizedBox(height: 40),
                    CustomTextField(
                      hintText: "Email or Username",
                      prefixIcon: Icons.email_outlined,
                      controller: emailController,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      hintText: "Password",
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      controller: passwordController,
                      isPasswordVisible: isPasswordVisible,
                      onVisibilityToggle: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerRight,
                      child: CustomForgotPasswordButton(),
                    ),
                    const SizedBox(height: 32),
                    CustomLoginButton(
                      isLoading: isLoading,
                      onPressed: loginUser,
                    ),
                    const SizedBox(height: 20),
                    const CustomSignUpButton(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
        onPressed: () async {
          await SystemNavigator.pop();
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

// 3. Text Field Widget
class CustomTextField extends StatelessWidget {
  final String hintText;
  final IconData? prefixIcon;
  final bool isPassword;
  final TextEditingController controller;
  final bool isPasswordVisible;
  final VoidCallback? onVisibilityToggle;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.prefixIcon,
    this.isPassword = false,
    required this.controller,
    this.isPasswordVisible = false,
    this.onVisibilityToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword && !isPasswordVisible,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
        decoration: InputDecoration(
          border: InputBorder.none,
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
                    isPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey,
                    size: 20,
                  ),
                  onPressed: onVisibilityToggle,
                )
              : null,
        ),
      ),
    );
  }
}

// 4. Forgot Password Button Widget
class CustomForgotPasswordButton extends StatelessWidget {
  const CustomForgotPasswordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ForgotPasswordScreen(),
          ),
        );
      },
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8),
      ),
      child: const Text(
        "Forgot Password?",
        style: TextStyle(
          fontSize: 14,
          color: Colors.white70,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// 5. Login Button Widget with proper styling
class CustomLoginButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const CustomLoginButton({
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
          shadowColor: Colors.transparent,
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
                    Icons.login_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Sign In",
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

// 6. Sign Up Button Widget with better UI
class CustomSignUpButton extends StatelessWidget {
  const CustomSignUpButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SignupScreen(),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: Colors.white.withOpacity(0.5),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.person_add_rounded,
              size: 20,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            const Text(
              "Create New Account",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}