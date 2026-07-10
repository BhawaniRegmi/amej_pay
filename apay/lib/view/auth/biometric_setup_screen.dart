// import 'package:apay/service/biometric_auth_manager.dart';
// import 'package:apay/service/biometric_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:local_auth/local_auth.dart';

// class BiometricSetupScreen extends StatefulWidget {
//   final VoidCallback? onSetupComplete;

//   const BiometricSetupScreen({super.key, this.onSetupComplete});

//   @override
//   State<BiometricSetupScreen> createState() => _BiometricSetupScreenState();
// }

// class _BiometricSetupScreenState extends State<BiometricSetupScreen> {
//   final BiometricService _biometricService = BiometricService();
//   final BiometricAuthManager _authManager = BiometricAuthManager();
//   final LocalAuthentication _localAuth = LocalAuthentication();

//   int _currentStep = 0;
//   bool _isLoading = false;
//   String? _errorMessage;
//   String _biometricType = 'Biometric';

//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _mpinController = TextEditingController();
//   final TextEditingController _confirmMpinController = TextEditingController();

//   bool _obscurePassword = true;
//   bool _obscureMpin = true;
//   bool _obscureConfirmMpin = true;

//   @override
//   void initState() {
//     super.initState();
//     _checkBiometricType();
//   }

//   Future<void> _checkBiometricType() async {
//     final type = await _biometricService.getAvailableBiometricType();
//     setState(() {
//       switch (type) {
//         case BiometricType.face:
//           _biometricType = 'Face ID';
//           break;
//         case BiometricType.fingerprint:
//           _biometricType = 'Fingerprint';
//           break;
//         case BiometricType.iris:
//           _biometricType = 'Iris';
//           break;
//         default:
//           _biometricType = 'Biometric';
//       }
//     });
//   }

//   Future<void> _authenticateBiometric() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final authenticated = await _biometricService.authenticateWithBiometric(
//         localizedReason: 'Authenticate to enable $_biometricType login',
//       );

//       if (authenticated) {
//         setState(() {
//           _currentStep = 1;
//         });
//       } else {
//         setState(() {
//           _errorMessage = 'Authentication failed. Please try again.';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Error authenticating. Please try again.';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _verifyAndSetup() async {
//     if (_passwordController.text.isEmpty) {
//       setState(() {
//         _errorMessage = 'Please enter your password';
//       });
//       return;
//     }

//     if (_mpinController.text.length != 4) {
//       setState(() {
//         _errorMessage = 'MPIN must be exactly 4 digits';
//       });
//       return;
//     }

//     if (_mpinController.text != _confirmMpinController.text) {
//       setState(() {
//         _errorMessage = 'MPIN and confirm MPIN do not match';
//       });
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final success = await _authManager.setupBiometric(
//         password: _passwordController.text,
//         mpin: _mpinController.text,
//       );

//       if (success) {
//         setState(() {
//           _currentStep = 2;
//         });
//       } else {
//         setState(() {
//           _errorMessage = 'Setup failed. Please check your credentials.';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Error during setup. Please try again.';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   void _showSuccessAndReturn() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: const BoxDecoration(
//                 color: Colors.green,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(Icons.check, color: Colors.white, size: 32),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Setup Complete!',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//         content: Text(
//           'You can now use $_biometricType or MPIN to log in.',
//           textAlign: TextAlign.center,
//           style: const TextStyle(fontSize: 16),
//         ),
//         actions: [
//           Center(
//             child: ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 widget.onSetupComplete?.call();
//               },
//               style: ElevatedButton.styleFrom(
//                 minimumSize: const Size(200, 45),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: const Text('Done'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: Theme.of(context).textTheme.bodyMedium?.color),
//           onPressed: () => Navigator.pop(context),
//         ),
// title: Text(
//           'Setup Biometric',
//           style: TextStyle(
//             color: Theme.of(context).textTheme.bodyMedium?.color,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             children: [
//               _buildProgressIndicator(),
//               const SizedBox(height: 32),
//               Expanded(child: _buildCurrentStep()),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProgressIndicator() {
//     return Row(
//       children: [
//         _buildStepDot(0),
//         Expanded(child: _buildStepLine(0)),
//         _buildStepDot(1),
//         Expanded(child: _buildStepLine(1)),
//         _buildStepDot(2),
//       ],
//     );
//   }

//   Widget _buildStepDot(int step) {
//     final isActive = _currentStep >= step;
//     return Container(
//       width: 32,
//       height: 32,
//       decoration: BoxDecoration(
//         color: isActive ? const Color(0xff0F67B1) : Colors.grey.shade300,
//         shape: BoxShape.circle,
//       ),
//       child: Center(
//         child: _currentStep > step
//             ? Icon(Icons.check, color: Colors.white, size: 18)
//             : Text(
//                 '${step + 1}',
//                 style: TextStyle(
//                   color: isActive ? Colors.white : Colors.grey,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget _buildStepLine(int step) {
//     return Container(
//       height: 3,
//       margin: const EdgeInsets.symmetric(horizontal: 8),
//       decoration: BoxDecoration(
//         color: _currentStep > step
//             ? const Color(0xff0F67B1)
//             : Colors.grey.shade300,
//         borderRadius: BorderRadius.circular(2),
//       ),
//     );
//   }

//   Widget _buildCurrentStep() {
//     switch (_currentStep) {
//       case 0:
//         return _buildBiometricAuthStep();
//       case 1:
//         return _buildCredentialsStep();
//       case 2:
//         return _buildCompletionStep();
//       default:
//         return const SizedBox.shrink();
//     }
//   }

//   Widget _buildBiometricAuthStep() {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           width: 120,
//           height: 120,
//           decoration: BoxDecoration(
// gradient: LinearGradient(
//               colors: [Color(0xff0F67B1), Color(0xff0A4D82)],
//             ),
//             shape: BoxShape.circle,
//             boxShadow: [
//               BoxShadow(
//                 color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
//                 blurRadius: 20,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//           child: Icon(
//             _biometricType == 'Face ID' ? Icons.face : Icons.fingerprint,
//             size: 60,
//             color: Colors.white,
//           ),
//         ),
// SizedBox(height: 32),
//         Text(
//           'Enable $_biometricType Login',
//           style: TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: Theme.of(context).textTheme.bodyMedium?.color,
//           ),
//         ),
//         const SizedBox(height: 12),
//         Text(
//           'Use $_biometricType for quick and secure access to your account',
//           textAlign: TextAlign.center,
//           style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
//         ),
//         const SizedBox(height: 48),
//         if (_errorMessage != null) ...[
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.red.shade50,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _errorMessage!,
//               style: TextStyle(color: Colors.red.shade700),
//               textAlign: TextAlign.center,
//             ),
//           ),
// SizedBox(height: 24),
//         ],
//         SizedBox(
//           width: double.infinity,
//           height: 56,
//           child: ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               elevation: 0,
//             ),
//             onPressed: _isLoading ? null : _authenticateBiometric,
//             child: _isLoading
//                 ? const SizedBox(
//                     height: 24,
//                     width: 24,
//                     child: CircularProgressIndicator(
//                       color: Colors.white,
//                       strokeWidth: 2,
//                     ),
//                   )
//                 : Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         _biometricType == 'Face ID'
//                             ? Icons.face
//                             : Icons.fingerprint,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(width: 12),
//                       Text(
//                         'Enable $_biometricType',
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCredentialsStep() {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
// Text(
//             'Verify Your Identity',
//             style: TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Theme.of(context).textTheme.bodyMedium?.color,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Enter your password and create an MPIN for backup',
//             style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
//           ),
//           const SizedBox(height: 32),
//           if (_errorMessage != null) ...[
//             Container(
//               padding: const EdgeInsets.all(12),
//               margin: const EdgeInsets.only(bottom: 16),
//               decoration: BoxDecoration(
//                 color: Colors.red.shade50,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Text(
//                 _errorMessage!,
//                 style: TextStyle(color: Colors.red.shade700),
//               ),
//             ),
//           ],
//           _buildPasswordField(),
//           const SizedBox(height: 16),
//           _buildMpinField(
//             controller: _mpinController,
//             label: 'MPIN (4 digits)',
//             hint: 'Enter 4-digit MPIN',
//             obscure: _obscureMpin,
//             onToggle: () => setState(() => _obscureMpin = !_obscureMpin),
//           ),
//           const SizedBox(height: 16),
//           _buildMpinField(
//             controller: _confirmMpinController,
//             label: 'Confirm MPIN',
//             hint: 'Re-enter 4-digit MPIN',
//             obscure: _obscureConfirmMpin,
//             onToggle: () =>
//                 setState(() => _obscureConfirmMpin = !_obscureConfirmMpin),
//           ),
// SizedBox(height: 32),
//           SizedBox(
//             width: double.infinity,
//             height: 56,
//             child: ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Theme.of(context).colorScheme.primary,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 elevation: 0,
//               ),
//               onPressed: _isLoading ? null : _verifyAndSetup,
//               child: _isLoading
//                   ? const SizedBox(
//                       height: 24,
//                       width: 24,
//                       child: CircularProgressIndicator(
//                         color: Colors.white,
//                         strokeWidth: 2,
//                       ),
//                     )
//                   : const Text(
//                       'Complete Setup',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPasswordField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Password',
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: Color(0xff374151),
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextField(
//           controller: _passwordController,
//           obscureText: _obscurePassword,
//           decoration: InputDecoration(
//             hintText: 'Enter your password',
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//             prefixIcon: const Icon(Icons.lock_outline),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                 color: Colors.grey,
//               ),
//               onPressed: () =>
//                   setState(() => _obscurePassword = !_obscurePassword),
//             ),
//             filled: true,
//             fillColor: Colors.grey.shade50,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMpinField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required bool obscure,
//     required VoidCallback onToggle,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: Color(0xff374151),
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextField(
//           controller: controller,
//           obscureText: obscure,
//           maxLength: 4,
//           keyboardType: TextInputType.number,
//           inputFormatters: [
//             FilteringTextInputFormatter.digitsOnly,
//             LengthLimitingTextInputFormatter(4),
//           ],
//           decoration: InputDecoration(
//             hintText: hint,
//             counterText: '',
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//             prefixIcon: const Icon(Icons.pin_outlined),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 obscure ? Icons.visibility_off : Icons.visibility,
//                 color: Colors.grey,
//               ),
//               onPressed: onToggle,
//             ),
//             filled: true,
//             fillColor: Colors.grey.shade50,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCompletionStep() {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           width: 120,
//           height: 120,
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               colors: [Colors.green, Color(0xff059669)],
//             ),
//             shape: BoxShape.circle,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.green.withOpacity(0.3),
//                 blurRadius: 20,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//           child: Icon(Icons.check, size: 60, color: Colors.white),
//         ),
// SizedBox(height: 32),
//         Text(
//           '$_biometricType Enabled!',
//           style: TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: Theme.of(context).textTheme.bodyMedium?.color,
//           ),
//         ),
//         const SizedBox(height: 12),
//         Text(
//           'You can now use $_biometricType or MPIN to quickly and securely access your account',
//           textAlign: TextAlign.center,
//           style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
//         ),
// SizedBox(height: 48),
//         SizedBox(
//           width: double.infinity,
//           height: 56,
//           child: ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               elevation: 0,
//             ),
//             onPressed: () {
//               Navigator.pop(context, true);
//             },
//             child: const Text(
//               'Get Started',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   @override
//   void dispose() {
//     _passwordController.dispose();
//     _mpinController.dispose();
//     _confirmMpinController.dispose();
//     super.dispose();
//   }
// }

import 'package:apay/service/biometric_auth_manager.dart';
import 'package:apay/service/biometric_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricSetupScreen extends StatefulWidget {
  final VoidCallback? onSetupComplete;

  BiometricSetupScreen({super.key, this.onSetupComplete});

  @override
  State<BiometricSetupScreen> createState() => _BiometricSetupScreenState();
}

class _BiometricSetupScreenState extends State<BiometricSetupScreen> {
  final BiometricService _biometricService = BiometricService();
  final BiometricAuthManager _authManager = BiometricAuthManager();
  final LocalAuthentication _localAuth = LocalAuthentication();

  int _currentStep = 0;
  bool _isLoading = false;
  String? _errorMessage;
  String _biometricType = 'Biometric';

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _mpinController = TextEditingController();
  final TextEditingController _confirmMpinController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureMpin = true;
  bool _obscureConfirmMpin = true;

  @override
  void initState() {
    super.initState();
    _checkBiometricType();
  }

  Future<void> _checkBiometricType() async {
    try {
      final type = await _biometricService.getAvailableBiometricType();
      setState(() {
        switch (type) {
          case BiometricType.face:
            _biometricType = 'Face ID';
            break;
          case BiometricType.fingerprint:
            _biometricType = 'Fingerprint';
            break;
          case BiometricType.iris:
            _biometricType = 'Iris';
            break;
          default:
            _biometricType = 'Biometric';
        }
      });
      print('✅ Biometric type detected: $_biometricType');
    } catch (e, stackTrace) {
      print('❌ Error checking biometric type: $e');
      print('📚 Stack trace: $stackTrace');
      // Set default fallback
      setState(() {
        _biometricType = 'Biometric';
      });
    }
  }

  Future<void> _authenticateBiometric() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🔐 Starting biometric authentication...');
      print('📱 Biometric type: $_biometricType');

      final authenticated = await _biometricService.authenticateWithBiometric(
        localizedReason: 'Authenticate to enable $_biometricType login',
      );

      if (authenticated) {
        print('✅ Biometric authentication successful');
        setState(() {
          _currentStep = 1;
        });
      } else {
        print(
          '⚠️ Biometric authentication failed - User cancelled or authentication not successful',
        );
        setState(() {
          _errorMessage = 'Authentication failed. Please try again.';
        });
      }
    } on PlatformException catch (e) {
      // Handle platform-specific errors
      print('❌ Platform exception during biometric authentication:');
      print('   Code: ${e.code}');
      print('   Message: ${e.message}');
      print('   Details: ${e.details}');

      String userMessage = 'Error authenticating. Please try again.';
      if (e.code == 'NotAvailable') {
        userMessage =
            'Biometric authentication is not available on this device.';
      } else if (e.code == 'NotEnrolled') {
        userMessage =
            'No biometrics enrolled on this device. Please set up biometrics in device settings.';
      } else if (e.code == 'LockedOut') {
        userMessage =
            'Biometric authentication is locked out. Please try again later.';
      } else if (e.code == 'PermanentlyLockedOut') {
        userMessage =
            'Biometric authentication is permanently locked out. Please use device passcode.';
      }

      setState(() {
        _errorMessage = userMessage;
      });
    } catch (e, stackTrace) {
      print('❌ Unexpected error during biometric authentication: $e');
      print('📚 Stack trace: $stackTrace');
      setState(() {
        _errorMessage = 'Error authenticating. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _verifyAndSetup() async {
    // Clear previous errors
    setState(() {
      _errorMessage = null;
    });

    // Validate password
    if (_passwordController.text.isEmpty) {
      final errorMsg = 'Please enter your password';
      print('⚠️ Validation error: $errorMsg');
      setState(() {
        _errorMessage = errorMsg;
      });
      return;
    }

    // Validate MPIN length
    if (_mpinController.text.length != 4) {
      final errorMsg = 'MPIN must be exactly 4 digits';
      print(
        '⚠️ Validation error: $errorMsg (Current length: ${_mpinController.text.length})',
      );
      setState(() {
        _errorMessage = errorMsg;
      });
      return;
    }

    // Validate MPIN match
    if (_mpinController.text != _confirmMpinController.text) {
      final errorMsg = 'MPIN and confirm MPIN do not match';
      print('⚠️ Validation error: $errorMsg');
      print('   MPIN: ${_mpinController.text}');
      print('   Confirm MPIN: ${_confirmMpinController.text}');
      setState(() {
        _errorMessage = errorMsg;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🔐 Starting biometric setup...');
      print(
        '📝 Password length: ${_passwordController.text.length} characters',
      );
      print('📝 MPIN: ${_mpinController.text}');

      final success = await _authManager.setupBiometric(
        password: _passwordController.text,
        mpin: _mpinController.text,
      );

      if (success) {
        print('✅ Biometric setup completed successfully');
        setState(() {
          _currentStep = 2;
        });
      } else {
        print('⚠️ Biometric setup failed - Service returned false');
        setState(() {
          _errorMessage = 'Setup failed. Please check your credentials.';
        });
      }
    } on PlatformException catch (e) {
      print('❌ Platform exception during setup:');
      print('   Code: ${e.code}');
      print('   Message: ${e.message}');
      print('   Details: ${e.details}');

      String userMessage = 'Error during setup. Please try again.';
      if (e.code == 'InvalidPassword') {
        userMessage = 'Invalid password. Please check and try again.';
      } else if (e.code == 'WeakMPIN') {
        userMessage = 'MPIN is too weak. Please choose a stronger MPIN.';
      } else if (e.code == 'BiometricNotAvailable') {
        userMessage = 'Biometric authentication is not available.';
      }

      setState(() {
        _errorMessage = userMessage;
      });
    } catch (e, stackTrace) {
      print('❌ Unexpected error during setup: $e');
      print('📚 Stack trace: $stackTrace');
      setState(() {
        _errorMessage = 'Error during setup. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccessAndReturn() {
    print('🎉 Showing success dialog');
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Setup Complete!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'You can now use $_biometricType or MPIN to log in.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                print('🔄 User clicked Done on success dialog');
                Navigator.of(context).pop();
                widget.onSetupComplete?.call();
                print('✅ Setup flow completed');
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  // ... rest of your build methods remain the same ...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Setup Biometric',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildProgressIndicator(),
              const SizedBox(height: 32),
              Expanded(child: _buildCurrentStep()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      children: [
        _buildStepDot(0),
        Expanded(child: _buildStepLine(0)),
        _buildStepDot(1),
        Expanded(child: _buildStepLine(1)),
        _buildStepDot(2),
      ],
    );
  }

  Widget _buildStepDot(int step) {
    final isActive = _currentStep >= step;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isActive
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outlineVariant,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: _currentStep > step
            ? Icon(Icons.check, color: Colors.white, size: 18)
            : Text(
                '${step + 1}',
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildStepLine(int step) {
    return Container(
      height: 3,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: _currentStep > step
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildBiometricAuthStep();
      case 1:
        return _buildCredentialsStep();
      case 2:
        return _buildCompletionStep();
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildBiometricAuthStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primary,
              ],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(
            _biometricType == 'Face ID' ? Icons.face : Icons.fingerprint,
            size: 60,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 32),
        Text(
          'Enable $_biometricType Login',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Use $_biometricType for quick and secure access to your account',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
        SizedBox(height: 48),
        if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _errorMessage!,
              style: TextStyle(color: Colors.red.shade700),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 24),
        ],
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            onPressed: _isLoading ? null : _authenticateBiometric,
            child: _isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _biometricType == 'Face ID'
                            ? Icons.face
                            : Icons.fingerprint,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Enable $_biometricType',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCredentialsStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verify Your Identity',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Enter your password and create an MPIN for backup',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          SizedBox(height: 32),
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _errorMessage!,
                style: TextStyle(color: Colors.red.shade700),
              ),
            ),
          ],
          _buildPasswordField(),
          SizedBox(height: 16),
          _buildMpinField(
            controller: _mpinController,
            label: 'MPIN (4 digits)',
            hint: 'Enter 4-digit MPIN',
            obscure: _obscureMpin,
            onToggle: () => setState(() => _obscureMpin = !_obscureMpin),
          ),
          SizedBox(height: 16),
          _buildMpinField(
            controller: _confirmMpinController,
            label: 'Confirm MPIN',
            hint: 'Re-enter 4-digit MPIN',
            obscure: _obscureConfirmMpin,
            onToggle: () =>
                setState(() => _obscureConfirmMpin = !_obscureConfirmMpin),
          ),
          SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              onPressed: _isLoading ? null : _verifyAndSetup,
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Complete Setup',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Password',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xff374151),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            hintText: 'Enter your password',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
      ],
    );
  }

  Widget _buildMpinField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xff374151),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          maxLength: 4,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.pin_outlined),
            suffixIcon: IconButton(
              icon: Icon(
                obscure ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.green, Color(0xff059669)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(Icons.check, size: 60, color: Colors.white),
        ),
        SizedBox(height: 32),
        Text(
          '$_biometricType Enabled!',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'You can now use $_biometricType or MPIN to quickly and securely access your account',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
        SizedBox(height: 48),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text(
              'Get Started',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    print('🧹 Cleaning up BiometricSetupScreen resources');
    _passwordController.dispose();
    _mpinController.dispose();
    _confirmMpinController.dispose();
    super.dispose();
    print('✅ Resources cleaned up');
  }
}
