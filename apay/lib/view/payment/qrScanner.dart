

// // qr_scanner_screen.dart
// import 'dart:io';
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:apay/model/profile_model.dart';
// import 'package:apay/service/api_service.dart';
// import 'package:apay/view/payment/my_qr.dart';
// import 'package:apay/view/payment/send_money.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:mobile_scanner/mobile_scanner.dart' as mobile_scanner;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:screenshot/screenshot.dart';
// import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart' as qr_scanner;

// class QRScannerScreen extends StatefulWidget {
//  QRScannerScreen({super.key});

//   @override
//   State<QRScannerScreen> createState() => _QRScannerScreenState();
// }

// class _QRScannerScreenState extends State<QRScannerScreen>
//     with SingleTickerProviderStateMixin {
//   late mobile_scanner.MobileScannerController cameraController;

//   bool isScanning = true;
//   bool isTorchOn = false;
//   String? scannedData;
//   late AnimationController _scanAnimationController;
//   late Animation<double> _scanAnimation;

//   // For QR image upload
//   final ImagePicker _imagePicker = ImagePicker();
//   final ScreenshotController _screenshotController = ScreenshotController();
//   bool isProcessingImage = false;

//   // Profile data
//   AuthorModel? userProfile;
//   bool isLoadingProfile = true;

//   final ApiService _apiService = ApiService();

//   // QR Controller for image processing
//   qr_scanner.QRViewController? _qrViewController;
//   final GlobalKey _qrKey = GlobalKey();

//   @override
//   void initState() {
//     super.initState();

//     cameraController = mobile_scanner.MobileScannerController(
//       facing: mobile_scanner.CameraFacing.back,
//       torchEnabled: false,
//       detectionSpeed: mobile_scanner.DetectionSpeed.normal,
//     );

//     print('🔵 [INIT] QRScannerScreen initialized');

//     _scanAnimationController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     );
//     _scanAnimation = Tween<double>(begin: 0, end: 280).animate(
//       CurvedAnimation(parent: _scanAnimationController, curve: Curves.linear),
//     );
//     _scanAnimationController.repeat();
//   }

//   Future<void> _loadUserProfile() async {
//     print('📱 [PROFILE] Loading user profile...');
//     setState(() {
//       isLoadingProfile = true;
//     });

//     try {
//       final responseData = await _apiService.getProfile();
//       print('📦 [PROFILE] Full response data: $responseData');

//       final authorData = responseData['author'];

//       if (authorData == null) {
//         print('❌ [PROFILE] No author data found in response');
//         throw Exception('No author data found');
//       }

//       print('✅ [PROFILE] Author data extracted: ${authorData['email']}');

//       setState(() {
//         userProfile = AuthorModel.fromJson(authorData);
//         isLoadingProfile = false;
//       });

//       print(
//         '✅ [PROFILE] Profile loaded successfully for: ${userProfile?.email}',
//       );
//     } catch (e) {
//       print('❌ [PROFILE] Error loading profile: $e');
//       setState(() {
//         isLoadingProfile = false;
//       });

//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
//       }
//     }
//   }

//   @override
//   void dispose() {
//     print('🔴 [DISPOSE] QRScannerScreen disposed');
//     cameraController.dispose();
//     _scanAnimationController.dispose();
//     _qrViewController?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     print('🎨 [BUILD] Building QRScannerScreen UI');
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         title: const Text('Scan QR Code'),
        
//         foregroundColor: Colors.black,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.qr_code),
//             onPressed: _showMyQRCode,
//             tooltip: 'My QR Code',
//           ),
//           IconButton(
//             icon: Icon(isTorchOn ? Icons.flash_on : Icons.flash_off),
//             onPressed: _toggleTorch,
//             tooltip: 'Toggle Flash',
//           ),
//           IconButton(
//             icon: const Icon(Icons.photo_library),
//             onPressed: _pickImageFromGallery,
//             tooltip: 'Select from Gallery',
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           // QR Code Scanner with prefix
//           mobile_scanner.MobileScanner(
//             controller: cameraController,
//             onDetect: _onDetect,
//           ),

//           // Hidden QR Scanner for image processing
//           Positioned(
//             left: -1000,
//             top: -1000,
//             child: qr_scanner.QRView(
//               key: _qrKey,
//               onQRViewCreated: _onQRViewCreated,
//               overlay: qr_scanner.QrScannerOverlayShape(
//                 borderColor: Colors.transparent,
//                 borderRadius: 0,
//                 borderLength: 0,
//                 borderWidth: 0,
//                 cutOutSize: 0,
//               ),
//             ),
//           ),

//           // Scanning overlay with cutout
//           Container(
//             color: Colors.black.withOpacity(0.6),
//             child: Center(
//               child: Container(
//                 width: 280,
//                 height: 280,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: Theme.of(context).colorScheme.primary, width: 3),
//                 ),
//                 child: Stack(
//                   children: [
//                     _buildCornerDecoration(),
//                     if (isScanning)
//                       AnimatedBuilder(
//                         animation: _scanAnimation,
//                         builder: (context, child) {
//                           return Positioned(
//                             top: _scanAnimation.value,
//                             left: 0,
//                             right: 0,
//                             child: Container(
//                               height: 3,
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     Colors.transparent,
//  Theme.of(context).colorScheme.primary,
//  Theme.of(context).colorScheme.primary,
//                                     Colors.transparent,
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Top instructions
//           Positioned(
//             top: 100,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.black.withOpacity(0.7),
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 child: const Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
//                     SizedBox(width: 8),
//                     Text(
//                       'Position QR code within frame',
//                       style: TextStyle(color: Colors.white, fontSize: 14),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Bottom instructions
//           Positioned(
//             bottom: 30,
//             left: 0,
//             right: 0,
//             child: Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 10,
//                   ),
//                   margin: const EdgeInsets.symmetric(horizontal: 40),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.7),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.center_focus_strong,
//                         color: Colors.white,
//                         size: 18,
//                       ),
//                       SizedBox(width: 8),
//                       Text(
//                         'Align QR code within frame',
//                         style: TextStyle(color: Colors.white, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   margin: const EdgeInsets.symmetric(horizontal: 40),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.7),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.photo_library, color: Colors.white, size: 16),
//                       SizedBox(width: 8),
//                       Text(
//                         'Or upload QR code from gallery',
//                         style: TextStyle(color: Colors.white, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Floating Action Button for My QR Code
//           Positioned(
//             bottom: 100,
//             right: 20,
//             child: FloatingActionButton(
//               onPressed: _showMyQRCode,
//               backgroundColor: Theme.of(context).colorScheme.primary,
//               child: const Icon(Icons.qr_code, size: 28),
//             ),
//           ),

//           // Processing overlay for image upload
//           if (isProcessingImage)
//             Container(
//               color: Colors.black.withOpacity(0.8),
//  child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(
//                         Theme.of(context).colorScheme.primary,
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                     Text(
//                       'Processing QR Code...',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   void _onQRViewCreated(qr_scanner.QRViewController controller) {
//     print('✅ [QR] QRViewController created');
//     _qrViewController = controller;
//     controller.resumeCamera();
//   }

//   void _showMyQRCode() {
//     print('📱 [MY_QR] Showing My QR Code');
//     if (userProfile == null) {
//       print('⚠️ [MY_QR] User profile not loaded yet');
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Loading profile...')));
//       return;
//     }

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//       ),
//       builder: (context) {
//         return DraggableScrollableSheet(
//           initialChildSize: 0.9,
//           minChildSize: 0.6,
//           maxChildSize: 0.95,
//           expand: false,
//           builder: (context, scrollController) {
//             return MyQRCodeSheet(
//               userProfile: userProfile!,
//               screenshotController: _screenshotController,
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildCornerDecoration() {
//     return Stack(
//       children: [
//         Positioned(
//           top: -3,
//           left: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 top: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
//                 left: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           top: -3,
//           right: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 top: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
//                 right: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 topRight: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: -3,
//           left: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 bottom: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
//                 left: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 bottomLeft: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: -3,
//           right: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 bottom: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
//                 right: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 bottomRight: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ============ QR CODE DETECTION ============

//   void _onDetect(mobile_scanner.BarcodeCapture capture) {
//     print('🔍 [SCAN] QR Code detected! Scanning: $isScanning');

//     if (!isScanning) {
//       print('⏸️ [SCAN] Scan is paused, ignoring detection');
//       return;
//     }

//     final List<mobile_scanner.Barcode> barcodes = capture.barcodes;
//     print('📊 [SCAN] Found ${barcodes.length} barcode(s)');

//     for (final barcode in barcodes) {
//       if (barcode.rawValue != null) {
//         print('✅ [SCAN] Valid QR Code found: ${barcode.rawValue}');
//         setState(() {
//           isScanning = false;
//           scannedData = barcode.rawValue;
//         });

//         HapticFeedback.vibrate();
//         print('📳 [SCAN] Haptic feedback triggered');

//         _processScannedData(barcode.rawValue!);
//         break;
//       } else {
//         print('⚠️ [SCAN] Barcode found but rawValue is null');
//       }
//     }
//   }

//   // ============ PROCESS SCANNED DATA ============

//   Future<void> _processScannedData(String data) async {
//     print('📝 [PROCESS] Processing scanned data: $data');

//     try {
//       // Try to extract email from QR data
//       String? email = _extractEmailFromQRData(data);

//       if (email != null && _isValidEmail(email)) {
//         print('✅ [PROCESS] Valid email found: $email');
//         _navigateToSendMoney(email);
//       } else {
//         print('❌ [PROCESS] No valid email found in QR code');
//         _showInvalidQRDialog(data);
//       }
//     } catch (e) {
//       print('❌ [PROCESS] Error processing scanned data: $e');
//       _showInvalidQRDialog(data);
//     }
//   }

//   String? _extractEmailFromQRData(String data) {
//     print('🔍 [EXTRACT] Extracting email from: $data');
    
//     // Try to parse as JSON first
//     try {
//       final jsonData = jsonDecode(data) as Map<String, dynamic>;
//       print('📦 [PROCESS] Parsed JSON QR data: $jsonData');

//       // Check for email in various fields
//       if (jsonData.containsKey('email')) {
//         final email = jsonData['email']?.toString();
//         if (email != null && email.isNotEmpty) {
//           print('✅ Found email in JSON: $email');
//           return email;
//         }
//       }
//       if (jsonData.containsKey('data') && jsonData['data'] is Map) {
//         final nestedData = jsonData['data'] as Map<String, dynamic>;
//         if (nestedData.containsKey('email')) {
//           final email = nestedData['email']?.toString();
//           if (email != null && email.isNotEmpty) {
//             print('✅ Found email in nested data: $email');
//             return email;
//           }
//         }
//       }
//       // Search for email in all string values
//       for (var value in jsonData.values) {
//         if (value is String && _isValidEmail(value)) {
//           print('✅ Found email in JSON value: $value');
//           return value;
//         }
//       }
//     } catch (e) {
//       // Not JSON, check if it's plain text with email
//       print('⚠️ [PROCESS] Not JSON or parse error: $e');
//     }

//     // Check if the entire data is an email
//     if (_isValidEmail(data)) {
//       print('✅ Data is valid email: $data');
//       return data;
//     }

//     // Extract email using regex
//     final emailMatch = RegExp(
//       r'[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
//     ).firstMatch(data);
//     if (emailMatch != null) {
//       final email = emailMatch.group(0);
//       print('✅ Extracted email using regex: $email');
//       return email;
//     }

//     print('❌ No email found in data');
//     return null;
//   }

//   bool _isValidEmail(String email) {
//     return RegExp(
//       r'^[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//     ).hasMatch(email);
//   }

//   void _handleProcessingError(String message) {
//   setState(() => isProcessingImage = false);
//   ScaffoldMessenger.of(context).showSnackBar(
//     SnackBar(content: Text(message), backgroundColor: Colors.red),
//   );
// }


// Future<void> _processQRImageFromFile(XFile image) async {
//   print('🖼️ [PROCESS] Processing QR image from file');

//   try {
//     final File imageFile = File(image.path);
    
//     // Use mobile_scanner to analyze the image directly
//     final mobile_scanner.BarcodeCapture? capture = 
//         await cameraController.analyzeImage(imageFile.path);

//     if (capture != null && capture.barcodes.isNotEmpty) {
//       print('✅ [PROCESS] QR Code found in image!');

//       for (final barcode in capture.barcodes) {
//         if (barcode.rawValue != null) {
//           final String data = barcode.rawValue!;
//           print('📊 [PROCESS] Scanned data: $data');

//           setState(() {
//             isProcessingImage = false;
//             isScanning = false;
//             scannedData = data;
//           });

//           HapticFeedback.vibrate();
//           await _processScannedData(data);
//           return;
//         }
//       }
//     }

//     // No QR code found
//     print('❌ [PROCESS] No QR code detected in the image');
//     setState(() => isProcessingImage = false);
//     _showInvalidQRDialog(null);

//   } catch (e) {
//     print('❌ [PROCESS] Error processing QR image: $e');
//     _handleProcessingError('Failed to scan QR code from image');
//   }
// }

//   // ============ GALLERY IMAGE PICKER ============

// Future<void> _pickImageFromGallery() async {
//   print('📸 [GALLERY] Opening gallery to pick QR code image');

//   try {
//     final XFile? image = await _imagePicker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 100,
//     );

//     if (image == null) {
//       print('⚠️ [GALLERY] No image selected');
//       return;
//     }

//     print('✅ [GALLERY] Image selected: ${image.path}');
//     setState(() => isProcessingImage = true);

//     await _processQRImageFromFile(image);
//   } catch (e) {
//     print('❌ [GALLERY] Error picking image: $e');
//     _handleProcessingError('Failed to pick image');
//   }
// }



//   // ============ DIALOGS ============

//   void _showInvalidQRDialog(String? qrData) {
//     print('💬 [DIALOG] Showing invalid QR dialog');
//     final TextEditingController emailController = TextEditingController();

//     if (qrData != null && qrData.isNotEmpty) {
//       print('📋 QR Data received: $qrData');
//     }

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.error_outline, color: Colors.orange.shade700),
//             const SizedBox(width: 8),
//             const Text('Invalid QR Code'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'The scanned QR code does not contain a valid email address.',
//               style: TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Please enter the recipient\'s email address manually:',
//               style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: emailController,
//               decoration: const InputDecoration(
//                 labelText: 'Email Address',
//                 hintText: 'Enter recipient email',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.email),
//               ),
//               keyboardType: TextInputType.emailAddress,
//               autofocus: true,
//             ),
//             if (qrData != null && qrData.isNotEmpty) ...[
//  SizedBox(height: 12),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).colorScheme.surfaceVariant,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'QR Data:',
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       qrData,
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Colors.grey,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 3,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               print('❌ [DIALOG] User cancelled');
//               Navigator.pop(context);
//               _resumeScanning();
//             },
//  child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.primary,
//             ),
//             onPressed: () {
//               final email = emailController.text.trim();
//               if (email.isNotEmpty && _isValidEmail(email)) {
//                 print('✅ [DIALOG] Valid email entered: $email');
//                 Navigator.pop(context);
//                 Future.microtask(() {
//                   _navigateToSendMoney(email);
//                 });
//               } else {
//                 print('⚠️ [DIALOG] Invalid email entered: $email');
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Please enter a valid email address'),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//               }
//             },
//             child: const Text('Continue'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showErrorDialog(String title, String message) {
//     print('❌ [ERROR] Showing error dialog: $title - $message');
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.error_outline, color: Colors.red),
//             const SizedBox(width: 8),
//             Text(title),
//           ],
//         ),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () {
//               print('🔄 [ERROR] User chose to try again');
//               Navigator.pop(context);
//               _resumeScanning();
//             },
//             child: const Text('Try Again'),
//           ),
//           TextButton(
//             onPressed: () {
//               print('🏠 [ERROR] User chose to cancel');
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: const Text('Cancel'),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============ NAVIGATION ============

//   void _navigateToSendMoney(String recipientEmail) {
//     print(
//       '🚀 [NAVIGATE] Navigating to SendMoneyScreen with recipient: $recipientEmail',
//     );

//     Future.microtask(() {
//       if (mounted) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) =>
//                 SendMoneyScreen(recipientEmail: recipientEmail),
//           ),
//         ).then((_) {
//           print(
//             '🔄 [NAVIGATE] Returned from SendMoneyScreen, resuming scanning',
//           );
//           _resumeScanning();
//         });
//       }
//     });
//   }

//   void _resumeScanning() {
//     print('▶️ [RESUME] Resuming QR code scanning');
//     setState(() {
//       isScanning = true;
//       scannedData = null;
//     });
//   }

//   // ============ TORCH ============

//   void _toggleTorch() {
//     print('🔦 [TORCH] Toggling torch: ${!isTorchOn}');
//     setState(() {
//       isTorchOn = !isTorchOn;
//     });
//     cameraController.toggleTorch();
//   }
// }









// // qr_scanner_screen.dart
// import 'dart:io';
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:apay/model/profile_model.dart';
// import 'package:apay/service/api_service.dart';
// import 'package:apay/view/payment/my_qr.dart';
// import 'package:apay/view/payment/send_money.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:mobile_scanner/mobile_scanner.dart' as mobile_scanner;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:screenshot/screenshot.dart';
// import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart' as qr_scanner;

// class QRScannerScreen extends StatefulWidget {
//   const QRScannerScreen({super.key});

//   @override
//   State<QRScannerScreen> createState() => _QRScannerScreenState();
// }

// class _QRScannerScreenState extends State<QRScannerScreen>
//     with SingleTickerProviderStateMixin {
//   late mobile_scanner.MobileScannerController cameraController;

//   bool isScanning = true;
//   bool isTorchOn = false;
//   String? scannedData;
//   late AnimationController _animationController;
//   late Animation<double> _scanAnimation;

//   // For QR image upload
//   final ImagePicker _imagePicker = ImagePicker();
//   final ScreenshotController _screenshotController = ScreenshotController();
//   bool isProcessingImage = false;

//   // Profile data
//   AuthorModel? userProfile;
//   bool isLoadingProfile = true;

//   final ApiService _apiService = ApiService();

//   // QR Controller for image processing
//   qr_scanner.QRViewController? _qrViewController;
//   final GlobalKey _qrKey = GlobalKey();

//   @override
//   void initState() {
//     super.initState();

//     // Initialize camera controller with prefix
//     cameraController = mobile_scanner.MobileScannerController(
//       facing: mobile_scanner.CameraFacing.back,
//       torchEnabled: false,
//       detectionSpeed: mobile_scanner.DetectionSpeed.normal,
//     );

//     print('🔵 [INIT] QRScannerScreen initialized');
//     _loadUserProfile();

//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     );
//     _scanAnimation = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.linear),
//     );
//     _animationController.repeat();
//   }

//   Future<void> _loadUserProfile() async {
//     print('📱 [PROFILE] Loading user profile...');
//     setState(() {
//       isLoadingProfile = true;
//     });

//     try {
//       final responseData = await _apiService.getProfile();
//       print('📦 [PROFILE] Full response data: $responseData');

//       final authorData = responseData['author'];

//       if (authorData == null) {
//         print('❌ [PROFILE] No author data found in response');
//         throw Exception('No author data found');
//       }

//       print('✅ [PROFILE] Author data extracted: ${authorData['email']}');

//       setState(() {
//         userProfile = AuthorModel.fromJson(authorData);
//         isLoadingProfile = false;
//       });

//       print(
//         '✅ [PROFILE] Profile loaded successfully for: ${userProfile?.email}',
//       );
//     } catch (e) {
//       print('❌ [PROFILE] Error loading profile: $e');
//       setState(() {
//         isLoadingProfile = false;
//       });

//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
//       }
//     }
//   }

//   @override
//   void dispose() {
//     print('🔴 [DISPOSE] QRScannerScreen disposed');
//     cameraController.dispose();
//     _animationController.dispose();
//     _qrViewController?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     print('🎨 [BUILD] Building QRScannerScreen UI');
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         title: const Text('Scan QR Code'),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.qr_code),
//             onPressed: _showMyQRCode,
//             tooltip: 'My QR Code',
//           ),
//           IconButton(
//             icon: Icon(isTorchOn ? Icons.flash_on : Icons.flash_off),
//             onPressed: _toggleTorch,
//             tooltip: 'Toggle Flash',
//           ),
//           IconButton(
//             icon: const Icon(Icons.photo_library),
//             onPressed: _pickImageFromGallery,
//             tooltip: 'Select from Gallery',
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           // QR Code Scanner with prefix
//           mobile_scanner.MobileScanner(
//             controller: cameraController,
//             onDetect: _onDetect,
//           ),

//           // Hidden QR Scanner for image processing
//           Positioned(
//             left: -1000,
//             top: -1000,
//             child: qr_scanner.QRView(
//               key: _qrKey,
//               onQRViewCreated: _onQRViewCreated,
//               overlay: qr_scanner.QrScannerOverlayShape(
//                 borderColor: Colors.transparent,
//                 borderRadius: 0,
//                 borderLength: 0,
//                 borderWidth: 0,
//                 cutOutSize: 0,
//               ),
//             ),
//           ),

//           // Scanning overlay with cutout
//           Container(
//             color: Colors.black.withOpacity(0.6),
//             child: Center(
//               child: Container(
//                 width: 280,
//                 height: 280,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: const Color(0xff0F67B1), width: 3),
//                 ),
//                 child: Stack(
//                   children: [
//                     _buildCornerDecoration(),
//                     if (isScanning)
//                       AnimatedBuilder(
//                         animation: _scanAnimation,
//                         builder: (context, child) {
//                           return Positioned(
//                             top: _scanAnimation.value * 280,
//                             left: 0,
//                             right: 0,
//                             child: Container(
//                               height: 3,
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     Colors.transparent,
//                                     const Color(0xff0F67B1),
//                                     const Color(0xff0F67B1),
//                                     Colors.transparent,
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Top instructions
//           Positioned(
//             top: 100,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.black.withOpacity(0.7),
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 child: const Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
//                     SizedBox(width: 8),
//                     Text(
//                       'Position QR code within frame',
//                       style: TextStyle(color: Colors.white, fontSize: 14),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Bottom instructions
//           Positioned(
//             bottom: 30,
//             left: 0,
//             right: 0,
//             child: Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 10,
//                   ),
//                   margin: const EdgeInsets.symmetric(horizontal: 40),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.7),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.center_focus_strong,
//                         color: Colors.white,
//                         size: 18,
//                       ),
//                       SizedBox(width: 8),
//                       Text(
//                         'Align QR code within frame',
//                         style: TextStyle(color: Colors.white, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   margin: const EdgeInsets.symmetric(horizontal: 40),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.7),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.photo_library, color: Colors.white, size: 16),
//                       SizedBox(width: 8),
//                       Text(
//                         'Or upload QR code from gallery',
//                         style: TextStyle(color: Colors.white, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Floating Action Button for My QR Code
//           Positioned(
//             bottom: 100,
//             right: 20,
//             child: FloatingActionButton(
//               onPressed: _showMyQRCode,
//               backgroundColor: const Color(0xff0F67B1),
//               child: const Icon(Icons.qr_code, size: 28),
//             ),
//           ),

//           // Processing overlay for image upload
//           if (isProcessingImage)
//             Container(
//               color: Colors.black.withOpacity(0.8),
//               child: const Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(
//                         Color(0xff0F67B1),
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                     Text(
//                       'Processing QR Code...',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   void _onQRViewCreated(qr_scanner.QRViewController controller) {
//     print('✅ [QR] QRViewController created');
//     _qrViewController = controller;
//     controller.resumeCamera();
//   }

//   void _showMyQRCode() {
//     print('📱 [MY_QR] Showing My QR Code');
//     if (userProfile == null) {
//       print('⚠️ [MY_QR] User profile not loaded yet');
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Loading profile...')));
//       return;
//     }

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//       ),
//       builder: (context) {
//         return DraggableScrollableSheet(
//           initialChildSize: 0.9,
//           minChildSize: 0.6,
//           maxChildSize: 0.95,
//           expand: false,
//           builder: (context, scrollController) {
//             return MyQRCodeSheet(
//               userProfile: userProfile!,
//               screenshotController: _screenshotController,
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildCornerDecoration() {
//     return Stack(
//       children: [
//         Positioned(
//           top: -3,
//           left: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 top: BorderSide(color: const Color(0xff0F67B1), width: 3),
//                 left: BorderSide(color: const Color(0xff0F67B1), width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           top: -3,
//           right: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 top: BorderSide(color: const Color(0xff0F67B1), width: 3),
//                 right: BorderSide(color: const Color(0xff0F67B1), width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 topRight: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: -3,
//           left: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 bottom: BorderSide(color: const Color(0xff0F67B1), width: 3),
//                 left: BorderSide(color: const Color(0xff0F67B1), width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 bottomLeft: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: -3,
//           right: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 bottom: BorderSide(color: const Color(0xff0F67B1), width: 3),
//                 right: BorderSide(color: const Color(0xff0F67B1), width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 bottomRight: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ============ QR CODE DETECTION ============

//   void _onDetect(mobile_scanner.BarcodeCapture capture) {
//     print('🔍 [SCAN] QR Code detected! Scanning: $isScanning');

//     if (!isScanning) {
//       print('⏸️ [SCAN] Scan is paused, ignoring detection');
//       return;
//     }

//     final List<mobile_scanner.Barcode> barcodes = capture.barcodes;
//     print('📊 [SCAN] Found ${barcodes.length} barcode(s)');

//     for (final barcode in barcodes) {
//       if (barcode.rawValue != null) {
//         print('✅ [SCAN] Valid QR Code found: ${barcode.rawValue}');
//         setState(() {
//           isScanning = false;
//           scannedData = barcode.rawValue;
//         });

//         HapticFeedback.vibrate();
//         print('📳 [SCAN] Haptic feedback triggered');

//         _processScannedData(barcode.rawValue!);
//         break;
//       } else {
//         print('⚠️ [SCAN] Barcode found but rawValue is null');
//       }
//     }
//   }

//   // ============ PROCESS SCANNED DATA ============

//   Future<void> _processScannedData(String data) async {
//     print('📝 [PROCESS] Processing scanned data: $data');

//     try {
//       // Try to extract email from QR data
//       String? email = _extractEmailFromQRData(data);

//       if (email != null && _isValidEmail(email)) {
//         print('✅ [PROCESS] Valid email found: $email');
//         _navigateToSendMoney(email);
//       } else {
//         print('❌ [PROCESS] No valid email found in QR code');
//         _showInvalidQRDialog(data);
//       }
//     } catch (e) {
//       print('❌ [PROCESS] Error processing scanned data: $e');
//       _showInvalidQRDialog(data);
//     }
//   }

//   String? _extractEmailFromQRData(String data) {
//     print('🔍 [EXTRACT] Extracting email from: $data');
    
//     // Try to parse as JSON first
//     try {
//       final jsonData = jsonDecode(data) as Map<String, dynamic>;
//       print('📦 [PROCESS] Parsed JSON QR data: $jsonData');

//       // Check for email in various fields
//       if (jsonData.containsKey('email')) {
//         final email = jsonData['email']?.toString();
//         if (email != null && email.isNotEmpty) {
//           print('✅ Found email in JSON: $email');
//           return email;
//         }
//       }
//       if (jsonData.containsKey('data') && jsonData['data'] is Map) {
//         final nestedData = jsonData['data'] as Map<String, dynamic>;
//         if (nestedData.containsKey('email')) {
//           final email = nestedData['email']?.toString();
//           if (email != null && email.isNotEmpty) {
//             print('✅ Found email in nested data: $email');
//             return email;
//           }
//         }
//       }
//       // Search for email in all string values
//       for (var value in jsonData.values) {
//         if (value is String && _isValidEmail(value)) {
//           print('✅ Found email in JSON value: $value');
//           return value;
//         }
//       }
//     } catch (e) {
//       // Not JSON, check if it's plain text with email
//       print('⚠️ [PROCESS] Not JSON or parse error: $e');
//     }

//     // Check if the entire data is an email
//     if (_isValidEmail(data)) {
//       print('✅ Data is valid email: $data');
//       return data;
//     }

//     // Extract email using regex
//     final emailMatch = RegExp(
//       r'[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
//     ).firstMatch(data);
//     if (emailMatch != null) {
//       final email = emailMatch.group(0);
//       print('✅ Extracted email using regex: $email');
//       return email;
//     }

//     print('❌ No email found in data');
//     return null;
//   }

//   bool _isValidEmail(String email) {
//     return RegExp(
//       r'^[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//     ).hasMatch(email);
//   }

//   void _handleProcessingError(String message) {
//   setState(() => isProcessingImage = false);
//   ScaffoldMessenger.of(context).showSnackBar(
//     SnackBar(content: Text(message), backgroundColor: Colors.red),
//   );
// }


// Future<void> _processQRImageFromFile(XFile image) async {
//   print('🖼️ [PROCESS] Processing QR image from file');

//   try {
//     final File imageFile = File(image.path);
    
//     // Use mobile_scanner to analyze the image directly
//     final mobile_scanner.BarcodeCapture? capture = 
//         await cameraController.analyzeImage(imageFile.path);

//     if (capture != null && capture.barcodes.isNotEmpty) {
//       print('✅ [PROCESS] QR Code found in image!');

//       for (final barcode in capture.barcodes) {
//         if (barcode.rawValue != null) {
//           final String data = barcode.rawValue!;
//           print('📊 [PROCESS] Scanned data: $data');

//           setState(() {
//             isProcessingImage = false;
//             isScanning = false;
//             scannedData = data;
//           });

//           HapticFeedback.vibrate();
//           await _processScannedData(data);
//           return;
//         }
//       }
//     }

//     // No QR code found
//     print('❌ [PROCESS] No QR code detected in the image');
//     setState(() => isProcessingImage = false);
//     _showInvalidQRDialog(null);

//   } catch (e) {
//     print('❌ [PROCESS] Error processing QR image: $e');
//     _handleProcessingError('Failed to scan QR code from image');
//   }
// }

//   // ============ GALLERY IMAGE PICKER ============

// Future<void> _pickImageFromGallery() async {
//   print('📸 [GALLERY] Opening gallery to pick QR code image');

//   try {
//     final XFile? image = await _imagePicker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 100,
//     );

//     if (image == null) {
//       print('⚠️ [GALLERY] No image selected');
//       return;
//     }

//     print('✅ [GALLERY] Image selected: ${image.path}');
//     setState(() => isProcessingImage = true);

//     await _processQRImageFromFile(image);
//   } catch (e) {
//     print('❌ [GALLERY] Error picking image: $e');
//     _handleProcessingError('Failed to pick image');
//   }
// }



//   // ============ DIALOGS ============

//   void _showInvalidQRDialog(String? qrData) {
//     print('💬 [DIALOG] Showing invalid QR dialog');
//     final TextEditingController emailController = TextEditingController();

//     if (qrData != null && qrData.isNotEmpty) {
//       print('📋 QR Data received: $qrData');
//     }

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.error_outline, color: Colors.orange.shade700),
//             const SizedBox(width: 8),
//             const Text('Invalid QR Code'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'The scanned QR code does not contain a valid email address.',
//               style: TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Please enter the recipient\'s email address manually:',
//               style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: emailController,
//               decoration: const InputDecoration(
//                 labelText: 'Email Address',
//                 hintText: 'Enter recipient email',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.email),
//               ),
//               keyboardType: TextInputType.emailAddress,
//               autofocus: true,
//             ),
//             if (qrData != null && qrData.isNotEmpty) ...[
//               const SizedBox(height: 12),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'QR Data:',
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       qrData,
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Colors.grey,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 3,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               print('❌ [DIALOG] User cancelled');
//               Navigator.pop(context);
//               _resumeScanning();
//             },
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xff0F67B1),
//             ),
//             onPressed: () {
//               final email = emailController.text.trim();
//               if (email.isNotEmpty && _isValidEmail(email)) {
//                 print('✅ [DIALOG] Valid email entered: $email');
//                 Navigator.pop(context);
//                 Future.microtask(() {
//                   _navigateToSendMoney(email);
//                 });
//               } else {
//                 print('⚠️ [DIALOG] Invalid email entered: $email');
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Please enter a valid email address'),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//               }
//             },
//             child: const Text('Continue'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showErrorDialog(String title, String message) {
//     print('❌ [ERROR] Showing error dialog: $title - $message');
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.red),
//             const SizedBox(width: 8),
//             Text(title),
//           ],
//         ),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () {
//               print('🔄 [ERROR] User chose to try again');
//               Navigator.pop(context);
//               _resumeScanning();
//             },
//             child: const Text('Try Again'),
//           ),
//           TextButton(
//             onPressed: () {
//               print('🏠 [ERROR] User chose to cancel');
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: const Text('Cancel'),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============ NAVIGATION ============

//   void _navigateToSendMoney(String recipientEmail) {
//     print(
//       '🚀 [NAVIGATE] Navigating to SendMoneyScreen with recipient: $recipientEmail',
//     );

//     Future.microtask(() {
//       if (mounted) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) =>
//                 SendMoneyScreen(recipientEmail: recipientEmail),
//           ),
//         ).then((_) {
//           print(
//             '🔄 [NAVIGATE] Returned from SendMoneyScreen, resuming scanning',
//           );
//           _resumeScanning();
//         });
//       }
//     });
//   }

//   void _resumeScanning() {
//     print('▶️ [RESUME] Resuming QR code scanning');
//     setState(() {
//       isScanning = true;
//       scannedData = null;
//     });
//   }

//   // ============ TORCH ============

//   void _toggleTorch() {
//     print('🔦 [TORCH] Toggling torch: ${!isTorchOn}');
//     setState(() {
//       isTorchOn = !isTorchOn;
//     });
//     cameraController.toggleTorch();
//   }
// }






// // qr_scanner_screen.dart
// import 'dart:io';
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:apay/model/profile_model.dart';
// import 'package:apay/service/api_service.dart';
// import 'package:apay/view/payment/my_qr.dart';
// import 'package:apay/view/payment/send_money.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:mobile_scanner/mobile_scanner.dart' as mobile_scanner;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:screenshot/screenshot.dart';
// import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart' as qr_scanner;

// class QRScannerScreen extends StatefulWidget {
//   const QRScannerScreen({super.key});

//   @override
//   State<QRScannerScreen> createState() => _QRScannerScreenState();
// }

// class _QRScannerScreenState extends State<QRScannerScreen>
//     with SingleTickerProviderStateMixin {
//   late mobile_scanner.MobileScannerController cameraController;

//   bool isScanning = true;
//   bool isTorchOn = false;
//   String? scannedData;
//   late AnimationController _animationController;
//   late Animation<double> _scanAnimation;

//   // For QR image upload
//   final ImagePicker _imagePicker = ImagePicker();
//   final ScreenshotController _screenshotController = ScreenshotController();
//   bool isProcessingImage = false;

//   // Profile data
//   AuthorModel? userProfile;
//   bool isLoadingProfile = true;

//   final ApiService _apiService = ApiService();

//   // QR Controller for image processing - FIXED: Use mobile_scanner for image analysis
//   mobile_scanner.MobileScannerController? _imageScannerController;

//   @override
//   void initState() {
//     super.initState();

//     // Initialize camera controller
//     cameraController = mobile_scanner.MobileScannerController(
//       facing: mobile_scanner.CameraFacing.back,
//       torchEnabled: false,
//       detectionSpeed: mobile_scanner.DetectionSpeed.normal,
//     );

//     // Initialize image scanner controller (but don't start it yet)
//     _imageScannerController = mobile_scanner.MobileScannerController(
//       facing: mobile_scanner.CameraFacing.back,
//       torchEnabled: false,
//       detectionSpeed: mobile_scanner.DetectionSpeed.normal,
//     );

//     print('🔵 [INIT] QRScannerScreen initialized');
//     _loadUserProfile();

//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     );
//     _scanAnimation = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.linear),
//     );
//     _animationController.repeat();
//   }

//   Future<void> _loadUserProfile() async {
//     print('📱 [PROFILE] Loading user profile...');
//     setState(() {
//       isLoadingProfile = true;
//     });

//     try {
//       final responseData = await _apiService.getProfile();
//       print('📦 [PROFILE] Full response data: $responseData');

//       final authorData = responseData['author'];

//       if (authorData == null) {
//         print('❌ [PROFILE] No author data found in response');
//         throw Exception('No author data found');
//       }

//       print('✅ [PROFILE] Author data extracted: ${authorData['email']}');

//       setState(() {
//         userProfile = AuthorModel.fromJson(authorData);
//         isLoadingProfile = false;
//       });

//       print(
//         '✅ [PROFILE] Profile loaded successfully for: ${userProfile?.email}',
//       );
//     } catch (e) {
//       print('❌ [PROFILE] Error loading profile: $e');
//       setState(() {
//         isLoadingProfile = false;
//       });

//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
//       }
//     }
//   }

//   @override
//   void dispose() {
//     print('🔴 [DISPOSE] QRScannerScreen disposed');
//     cameraController.dispose();
//     _imageScannerController?.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     print('🎨 [BUILD] Building QRScannerScreen UI');
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         title: const Text('Scan QR Code'),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.qr_code),
//             onPressed: _showMyQRCode,
//             tooltip: 'My QR Code',
//           ),
//           IconButton(
//             icon: Icon(isTorchOn ? Icons.flash_on : Icons.flash_off),
//             onPressed: _toggleTorch,
//             tooltip: 'Toggle Flash',
//           ),
//           IconButton(
//             icon: const Icon(Icons.photo_library),
//             onPressed: _pickImageFromGallery,
//             tooltip: 'Select from Gallery',
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           // QR Code Scanner - only camera scanner
//           mobile_scanner.MobileScanner(
//             controller: cameraController,
//             onDetect: _onDetect,
//           ),

//           // Scanning overlay with cutout
//           Container(
//             color: Colors.black.withOpacity(0.6),
//             child: Center(
//               child: Container(
//                 width: 280,
//                 height: 280,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: const Color(0xff0F67B1), width: 3),
//                 ),
//                 child: Stack(
//                   children: [
//                     _buildCornerDecoration(),
//                     if (isScanning)
//                       AnimatedBuilder(
//                         animation: _scanAnimation,
//                         builder: (context, child) {
//                           return Positioned(
//                             top: _scanAnimation.value * 280,
//                             left: 0,
//                             right: 0,
//                             child: Container(
//                               height: 3,
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     Colors.transparent,
//                                     const Color(0xff0F67B1),
//                                     const Color(0xff0F67B1),
//                                     Colors.transparent,
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Top instructions
//           Positioned(
//             top: 100,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.black.withOpacity(0.7),
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 child: const Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
//                     SizedBox(width: 8),
//                     Text(
//                       'Position QR code within frame',
//                       style: TextStyle(color: Colors.white, fontSize: 14),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           // Bottom instructions
//           Positioned(
//             bottom: 30,
//             left: 0,
//             right: 0,
//             child: Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 10,
//                   ),
//                   margin: const EdgeInsets.symmetric(horizontal: 40),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.7),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.center_focus_strong,
//                         color: Colors.white,
//                         size: 18,
//                       ),
//                       SizedBox(width: 8),
//                       Text(
//                         'Align QR code within frame',
//                         style: TextStyle(color: Colors.white, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   margin: const EdgeInsets.symmetric(horizontal: 40),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.7),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.photo_library, color: Colors.white, size: 16),
//                       SizedBox(width: 8),
//                       Text(
//                         'Or upload QR code from gallery',
//                         style: TextStyle(color: Colors.white, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Floating Action Button for My QR Code
//           Positioned(
//             bottom: 100,
//             right: 20,
//             child: FloatingActionButton(
//               onPressed: _showMyQRCode,
//               backgroundColor: const Color(0xff0F67B1),
//               child: const Icon(Icons.qr_code, size: 28),
//             ),
//           ),

//           // Processing overlay for image upload
//           if (isProcessingImage)
//             Container(
//               color: Colors.black.withOpacity(0.8),
//               child: const Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(
//                         Color(0xff0F67B1),
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                     Text(
//                       'Processing QR Code...',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   void _showMyQRCode() {
//     print('📱 [MY_QR] Showing My QR Code');
//     if (userProfile == null) {
//       print('⚠️ [MY_QR] User profile not loaded yet');
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Loading profile...')));
//       return;
//     }

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//       ),
//       builder: (context) {
//         return DraggableScrollableSheet(
//           initialChildSize: 0.9,
//           minChildSize: 0.6,
//           maxChildSize: 0.95,
//           expand: false,
//           builder: (context, scrollController) {
//             return MyQRCodeSheet(
//               userProfile: userProfile!,
//               screenshotController: _screenshotController,
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildCornerDecoration() {
//     return Stack(
//       children: [
//         Positioned(
//           top: -3,
//           left: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 top: BorderSide(color: const Color(0xff0F67B1), width: 3),
//                 left: BorderSide(color: const Color(0xff0F67B1), width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           top: -3,
//           right: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 top: BorderSide(color: const Color(0xff0F67B1), width: 3),
//                 right: BorderSide(color: const Color(0xff0F67B1), width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 topRight: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: -3,
//           left: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 bottom: BorderSide(color: const Color(0xff0F67B1), width: 3),
//                 left: BorderSide(color: const Color(0xff0F67B1), width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 bottomLeft: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: -3,
//           right: -3,
//           child: Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               border: Border(
//                 bottom: BorderSide(color: const Color(0xff0F67B1), width: 3),
//                 right: BorderSide(color: const Color(0xff0F67B1), width: 3),
//               ),
//               borderRadius: const BorderRadius.only(
//                 bottomRight: Radius.circular(20),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ============ QR CODE DETECTION ============

//   void _onDetect(mobile_scanner.BarcodeCapture capture) {
//     print('🔍 [SCAN] QR Code detected! Scanning: $isScanning');

//     if (!isScanning) {
//       print('⏸️ [SCAN] Scan is paused, ignoring detection');
//       return;
//     }

//     final List<mobile_scanner.Barcode> barcodes = capture.barcodes;
//     print('📊 [SCAN] Found ${barcodes.length} barcode(s)');

//     for (final barcode in barcodes) {
//       if (barcode.rawValue != null) {
//         print('✅ [SCAN] Valid QR Code found: ${barcode.rawValue}');
//         setState(() {
//           isScanning = false;
//           scannedData = barcode.rawValue;
//         });

//         HapticFeedback.vibrate();
//         print('📳 [SCAN] Haptic feedback triggered');

//         _processScannedData(barcode.rawValue!);
//         break;
//       } else {
//         print('⚠️ [SCAN] Barcode found but rawValue is null');
//       }
//     }
//   }

//   // ============ PROCESS SCANNED DATA ============

//   Future<void> _processScannedData(String data) async {
//     print('📝 [PROCESS] Processing scanned data: $data');

//     try {
//       // Try to extract email from QR data
//       String? email = _extractEmailFromQRData(data);

//       if (email != null && _isValidEmail(email)) {
//         print('✅ [PROCESS] Valid email found: $email');
//         _navigateToSendMoney(email);
//       } else {
//         print('❌ [PROCESS] No valid email found in QR code');
//         _showInvalidQRDialog(data);
//       }
//     } catch (e) {
//       print('❌ [PROCESS] Error processing scanned data: $e');
//       _showInvalidQRDialog(data);
//     }
//   }

//   String? _extractEmailFromQRData(String data) {
//     print('🔍 [EXTRACT] Extracting email from: $data');
    
//     // Try to parse as JSON first
//     try {
//       final jsonData = jsonDecode(data) as Map<String, dynamic>;
//       print('📦 [PROCESS] Parsed JSON QR data: $jsonData');

//       // Check for email in various fields
//       if (jsonData.containsKey('email')) {
//         final email = jsonData['email']?.toString();
//         if (email != null && email.isNotEmpty) {
//           print('✅ Found email in JSON: $email');
//           return email;
//         }
//       }
//       if (jsonData.containsKey('data') && jsonData['data'] is Map) {
//         final nestedData = jsonData['data'] as Map<String, dynamic>;
//         if (nestedData.containsKey('email')) {
//           final email = nestedData['email']?.toString();
//           if (email != null && email.isNotEmpty) {
//             print('✅ Found email in nested data: $email');
//             return email;
//           }
//         }
//       }
//       // Search for email in all string values
//       for (var value in jsonData.values) {
//         if (value is String && _isValidEmail(value)) {
//           print('✅ Found email in JSON value: $value');
//           return value;
//         }
//       }
//     } catch (e) {
//       // Not JSON, check if it's plain text with email
//       print('⚠️ [PROCESS] Not JSON or parse error: $e');
//     }

//     // Check if the entire data is an email
//     if (_isValidEmail(data)) {
//       print('✅ Data is valid email: $data');
//       return data;
//     }

//     // Extract email using regex
//     final emailMatch = RegExp(
//       r'[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
//     ).firstMatch(data);
//     if (emailMatch != null) {
//       final email = emailMatch.group(0);
//       print('✅ Extracted email using regex: $email');
//       return email;
//     }

//     print('❌ No email found in data');
//     return null;
//   }

//   bool _isValidEmail(String email) {
//     return RegExp(
//       r'^[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//     ).hasMatch(email);
//   }

//   void _handleProcessingError(String message) {
//     setState(() => isProcessingImage = false);
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message), backgroundColor: Colors.red),
//     );
//   }

//   // ============ FIXED: PROCESS QR IMAGE FROM GALLERY ============
  
//   Future<void> _processQRImageFromFile(XFile image) async {
//     print('🖼️ [PROCESS] Processing QR image from file');
    
//     try {
//       final File imageFile = File(image.path);
      
//       // Create a temporary scanner controller for processing the image
//       final tempController = mobile_scanner.MobileScannerController(
//         facing: mobile_scanner.CameraFacing.back,
//         torchEnabled: false,
//         detectionSpeed: mobile_scanner.DetectionSpeed.normal,
//       );

//       print('📱 [PROCESS] Created temporary scanner controller');
      
//       // Analyze the image
//       final capture = await tempController.analyzeImage(imageFile.path);
      
//       // Dispose the temporary controller immediately after use
//       await tempController.dispose();
//       print('🗑️ [PROCESS] Temporary scanner controller disposed');

//       if (capture != null && capture.barcodes.isNotEmpty) {
//         print('✅ [PROCESS] QR Code found in image!');
        
//         for (final barcode in capture.barcodes) {
//           if (barcode.rawValue != null) {
//             final String data = barcode.rawValue!;
//             print('📊 [PROCESS] Scanned data: $data');
            
//             setState(() {
//               isProcessingImage = false;
//               isScanning = false;
//               scannedData = data;
//             });
            
//             HapticFeedback.vibrate();
//             await _processScannedData(data);
//             return;
//           }
//         }
//       }
      
//       // No QR code found
//       print('❌ [PROCESS] No QR code detected in the image');
//       setState(() => isProcessingImage = false);
//       _showInvalidQRDialog(null);
      
//     } catch (e) {
//       print('❌ [PROCESS] Error processing QR image: $e');
//       setState(() => isProcessingImage = false);
//       _handleProcessingError('Failed to scan QR code from image: $e');
//     }
//   }

//   // ============ GALLERY IMAGE PICKER ============

//   Future<void> _pickImageFromGallery() async {
//     print('📸 [GALLERY] Opening gallery to pick QR code image');

//     try {
//       final XFile? image = await _imagePicker.pickImage(
//         source: ImageSource.gallery,
//         imageQuality: 100,
//       );

//       if (image == null) {
//         print('⚠️ [GALLERY] No image selected');
//         return;
//       }

//       print('✅ [GALLERY] Image selected: ${image.path}');
//       setState(() => isProcessingImage = true);

//       await _processQRImageFromFile(image);
//     } catch (e) {
//       print('❌ [GALLERY] Error picking image: $e');
//       _handleProcessingError('Failed to pick image');
//     }
//   }

//   // ============ DIALOGS ============

//   void _showInvalidQRDialog(String? qrData) {
//     print('💬 [DIALOG] Showing invalid QR dialog');
//     final TextEditingController emailController = TextEditingController();

//     if (qrData != null && qrData.isNotEmpty) {
//       print('📋 QR Data received: $qrData');
//     }

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.error_outline, color: Colors.orange.shade700),
//             const SizedBox(width: 8),
//             const Text('Invalid QR Code'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'The scanned QR code does not contain a valid email address.',
//               style: TextStyle(fontSize: 14),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Please enter the recipient\'s email address manually:',
//               style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: emailController,
//               decoration: const InputDecoration(
//                 labelText: 'Email Address',
//                 hintText: 'Enter recipient email',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.email),
//               ),
//               keyboardType: TextInputType.emailAddress,
//               autofocus: true,
//             ),
//             if (qrData != null && qrData.isNotEmpty) ...[
//               const SizedBox(height: 12),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'QR Data:',
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       qrData,
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Colors.grey,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 3,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               print('❌ [DIALOG] User cancelled');
//               Navigator.pop(context);
//               _resumeScanning();
//             },
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xff0F67B1),
//             ),
//             onPressed: () {
//               final email = emailController.text.trim();
//               if (email.isNotEmpty && _isValidEmail(email)) {
//                 print('✅ [DIALOG] Valid email entered: $email');
//                 Navigator.pop(context);
//                 Future.microtask(() {
//                   _navigateToSendMoney(email);
//                 });
//               } else {
//                 print('⚠️ [DIALOG] Invalid email entered: $email');
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Please enter a valid email address'),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//               }
//             },
//             child: const Text('Continue'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showErrorDialog(String title, String message) {
//     print('❌ [ERROR] Showing error dialog: $title - $message');
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.red),
//             const SizedBox(width: 8),
//             Text(title),
//           ],
//         ),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () {
//               print('🔄 [ERROR] User chose to try again');
//               Navigator.pop(context);
//               _resumeScanning();
//             },
//             child: const Text('Try Again'),
//           ),
//           TextButton(
//             onPressed: () {
//               print('🏠 [ERROR] User chose to cancel');
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: const Text('Cancel'),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============ NAVIGATION ============

//   void _navigateToSendMoney(String recipientEmail) {
//     print(
//       '🚀 [NAVIGATE] Navigating to SendMoneyScreen with recipient: $recipientEmail',
//     );

//     Future.microtask(() {
//       if (mounted) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) =>
//                 SendMoneyScreen(recipientEmail: recipientEmail),
//           ),
//         ).then((_) {
//           print(
//             '🔄 [NAVIGATE] Returned from SendMoneyScreen, resuming scanning',
//           );
//           _resumeScanning();
//         });
//       }
//     });
//   }

//   void _resumeScanning() {
//     print('▶️ [RESUME] Resuming QR code scanning');
//     setState(() {
//       isScanning = true;
//       scannedData = null;
//     });
//   }

//   // ============ TORCH ============

//   void _toggleTorch() {
//     print('🔦 [TORCH] Toggling torch: ${!isTorchOn}');
//     setState(() {
//       isTorchOn = !isTorchOn;
//     });
//     cameraController.toggleTorch();
//   }
// }



// qr_scanner_screen.dart
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:apay/model/profile_model.dart';
import 'package:apay/service/api_service.dart';
import 'package:apay/view/payment/my_qr.dart';
import 'package:apay/view/payment/send_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart' as mobile_scanner;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart' as qr_scanner;

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late mobile_scanner.MobileScannerController cameraController;

  bool isScanning = true;
  bool isTorchOn = false;
  String? scannedData;
  late AnimationController _animationController;
  late Animation<double> _scanAnimation;

  // For QR image upload
  final ImagePicker _imagePicker = ImagePicker();
  final ScreenshotController _screenshotController = ScreenshotController();
  bool isProcessingImage = false;

  // Profile data
  AuthorModel? userProfile;
  bool isLoadingProfile = true;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    
    // Add WidgetsBindingObserver for lifecycle management
    WidgetsBinding.instance.addObserver(this);

    // Initialize camera controller with proper settings
    cameraController = mobile_scanner.MobileScannerController(
      facing: mobile_scanner.CameraFacing.back,
      torchEnabled: false,
      detectionSpeed: mobile_scanner.DetectionSpeed.normal,
      autoStart: true,
    );

    print('🔵 [INIT] QRScannerScreen initialized');
    _loadUserProfile();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _scanAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );
    _animationController.repeat();
  }

  // Add lifecycle management
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    switch (state) {
      case AppLifecycleState.resumed:
        _restartCamera();
        break;
      case AppLifecycleState.paused:
        cameraController.stop();
        break;
      case AppLifecycleState.inactive:
        cameraController.stop();
        break;
      default:
        break;
    }
  }

  // Helper method to restart camera
  Future<void> _restartCamera() async {
    try {
      await cameraController.stop();
      await Future.delayed(const Duration(milliseconds: 300));
      await cameraController.start();
      print('✅ [CAMERA] Camera restarted successfully');
    } catch (e) {
      print('❌ [CAMERA] Failed to restart camera: $e');
    }
  }

  Future<void> _loadUserProfile() async {
    print('📱 [PROFILE] Loading user profile...');
    setState(() {
      isLoadingProfile = true;
    });

    try {
      final responseData = await _apiService.getProfile();
      print('📦 [PROFILE] Full response data: $responseData');

      final authorData = responseData['author'];

      if (authorData == null) {
        print('❌ [PROFILE] No author data found in response');
        throw Exception('No author data found');
      }

      print('✅ [PROFILE] Author data extracted: ${authorData['email']}');

      setState(() {
        userProfile = AuthorModel.fromJson(authorData);
        isLoadingProfile = false;
      });

      print(
        '✅ [PROFILE] Profile loaded successfully for: ${userProfile?.email}',
      );
    } catch (e) {
      print('❌ [PROFILE] Error loading profile: $e');
      setState(() {
        isLoadingProfile = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
      }
    }
  }

  @override
  void dispose() {
    print('🔴 [DISPOSE] QRScannerScreen disposed');
    WidgetsBinding.instance.removeObserver(this);
    cameraController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Error builder function with correct signature
  Widget _buildErrorWidget(BuildContext context, mobile_scanner.MobileScannerException error) {
    print('❌ [CAMERA] Error: $error');
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Camera Error',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please check camera permissions',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _restartCamera,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff0F67B1),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 [BUILD] Building QRScannerScreen UI');
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            onPressed: _showMyQRCode,
            tooltip: 'My QR Code',
          ),
          IconButton(
            icon: Icon(isTorchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
            tooltip: 'Toggle Flash',
          ),
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: _pickImageFromGallery,
            tooltip: 'Select from Gallery',
          ),
        ],
      ),
      body: Stack(
        children: [
          // QR Code Scanner - only camera scanner
          mobile_scanner.MobileScanner(
            controller: cameraController,
            onDetect: _onDetect,
            errorBuilder: _buildErrorWidget, // Use the function reference
          ),

          // Scanning overlay with cutout
          Container(
            color: Colors.black.withOpacity(0.6),
            child: Center(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xff0F67B1), width: 3),
                ),
                child: Stack(
                  children: [
                    _buildCornerDecoration(),
                    if (isScanning)
                      AnimatedBuilder(
                        animation: _scanAnimation,
                        builder: (context, child) {
                          return Positioned(
                            top: _scanAnimation.value * 280,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    const Color(0xff0F67B1),
                                    const Color(0xff0F67B1),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Top instructions
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Position QR code within frame',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom instructions
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.center_focus_strong,
                        color: Colors.white,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Align QR code within frame',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.photo_library, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Or upload QR code from gallery',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Floating Action Button for My QR Code
          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton(
              onPressed: _showMyQRCode,
              backgroundColor: const Color(0xff0F67B1),
              child: const Icon(Icons.qr_code, size: 28),
            ),
          ),

          // Processing overlay for image upload
          if (isProcessingImage)
            Container(
              color: Colors.black.withOpacity(0.8),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xff0F67B1),
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Processing QR Code...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showMyQRCode() {
    print('📱 [MY_QR] Showing My QR Code');
    if (userProfile == null) {
      print('⚠️ [MY_QR] User profile not loaded yet');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Loading profile...')));
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.6,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return MyQRCodeSheet(
              userProfile: userProfile!,
              screenshotController: _screenshotController,
            );
          },
        );
      },
    );
  }

  Widget _buildCornerDecoration() {
    return Stack(
      children: [
        Positioned(
          top: -3,
          left: -3,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: const Color(0xff0F67B1), width: 3),
                left: BorderSide(color: const Color(0xff0F67B1), width: 3),
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
              ),
            ),
          ),
        ),
        Positioned(
          top: -3,
          right: -3,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: const Color(0xff0F67B1), width: 3),
                right: BorderSide(color: const Color(0xff0F67B1), width: 3),
              ),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(20),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -3,
          left: -3,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: const Color(0xff0F67B1), width: 3),
                left: BorderSide(color: const Color(0xff0F67B1), width: 3),
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -3,
          right: -3,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: const Color(0xff0F67B1), width: 3),
                right: BorderSide(color: const Color(0xff0F67B1), width: 3),
              ),
              borderRadius: const BorderRadius.only(
                bottomRight: Radius.circular(20),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============ QR CODE DETECTION ============

  void _onDetect(mobile_scanner.BarcodeCapture capture) {
    print('🔍 [SCAN] QR Code detected! Scanning: $isScanning');

    if (!isScanning) {
      print('⏸️ [SCAN] Scan is paused, ignoring detection');
      return;
    }

    final List<mobile_scanner.Barcode> barcodes = capture.barcodes;
    print('📊 [SCAN] Found ${barcodes.length} barcode(s)');

    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        print('✅ [SCAN] Valid QR Code found: ${barcode.rawValue}');
        setState(() {
          isScanning = false;
          scannedData = barcode.rawValue;
        });

        HapticFeedback.vibrate();
        print('📳 [SCAN] Haptic feedback triggered');

        _processScannedData(barcode.rawValue!);
        break;
      } else {
        print('⚠️ [SCAN] Barcode found but rawValue is null');
      }
    }
  }

  // ============ PROCESS SCANNED DATA ============

  Future<void> _processScannedData(String data) async {
    print('📝 [PROCESS] Processing scanned data: $data');

    try {
      // Try to extract email from QR data
      String? email = _extractEmailFromQRData(data);

      if (email != null && _isValidEmail(email)) {
        print('✅ [PROCESS] Valid email found: $email');
        _navigateToSendMoney(email);
      } else {
        print('❌ [PROCESS] No valid email found in QR code');
        _showInvalidQRDialog(data);
      }
    } catch (e) {
      print('❌ [PROCESS] Error processing scanned data: $e');
      _showInvalidQRDialog(data);
    }
  }

  String? _extractEmailFromQRData(String data) {
    print('🔍 [EXTRACT] Extracting email from: $data');
    
    // Try to parse as JSON first
    try {
      final jsonData = jsonDecode(data) as Map<String, dynamic>;
      print('📦 [PROCESS] Parsed JSON QR data: $jsonData');

      // Check for email in various fields
      if (jsonData.containsKey('email')) {
        final email = jsonData['email']?.toString();
        if (email != null && email.isNotEmpty) {
          print('✅ Found email in JSON: $email');
          return email;
        }
      }
      if (jsonData.containsKey('data') && jsonData['data'] is Map) {
        final nestedData = jsonData['data'] as Map<String, dynamic>;
        if (nestedData.containsKey('email')) {
          final email = nestedData['email']?.toString();
          if (email != null && email.isNotEmpty) {
            print('✅ Found email in nested data: $email');
            return email;
          }
        }
      }
      // Search for email in all string values
      for (var value in jsonData.values) {
        if (value is String && _isValidEmail(value)) {
          print('✅ Found email in JSON value: $value');
          return value;
        }
      }
    } catch (e) {
      // Not JSON, check if it's plain text with email
      print('⚠️ [PROCESS] Not JSON or parse error: $e');
    }

    // Check if the entire data is an email
    if (_isValidEmail(data)) {
      print('✅ Data is valid email: $data');
      return data;
    }

    // Extract email using regex
    final emailMatch = RegExp(
      r'[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
    ).firstMatch(data);
    if (emailMatch != null) {
      final email = emailMatch.group(0);
      print('✅ Extracted email using regex: $email');
      return email;
    }

    print('❌ No email found in data');
    return null;
  }

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+(\+[a-zA-Z0-9._%+-]+)?@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
  }

  void _handleProcessingError(String message) {
    setState(() => isProcessingImage = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
    _restartCamera();
  }

  // ============ FIXED: PROCESS QR IMAGE FROM GALLERY ============
  
  Future<void> _processQRImageFromFile(XFile image) async {
    print('🖼️ [PROCESS] Processing QR image from file');
    
    try {
      final File imageFile = File(image.path);
      
      // Create a temporary scanner controller for processing the image
      final tempController = mobile_scanner.MobileScannerController(
        facing: mobile_scanner.CameraFacing.back,
        torchEnabled: false,
        detectionSpeed: mobile_scanner.DetectionSpeed.normal,
        autoStart: true,
      );

      print('📱 [PROCESS] Created temporary scanner controller');
      
      // Wait a moment for the controller to initialize
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Analyze the image
      final capture = await tempController.analyzeImage(imageFile.path);
      
      // Dispose the temporary controller immediately after use
      await tempController.dispose();
      print('🗑️ [PROCESS] Temporary scanner controller disposed');

      if (capture != null && capture.barcodes.isNotEmpty) {
        print('✅ [PROCESS] QR Code found in image!');
        
        for (final barcode in capture.barcodes) {
          if (barcode.rawValue != null) {
            final String data = barcode.rawValue!;
            print('📊 [PROCESS] Scanned data: $data');
            
            setState(() {
              isProcessingImage = false;
              isScanning = false;
              scannedData = data;
            });
            
            HapticFeedback.vibrate();
            await _processScannedData(data);
            
            // Restart camera after successful scan
            await _restartCamera();
            return;
          }
        }
      }
      
      // No QR code found
      print('❌ [PROCESS] No QR code detected in the image');
      setState(() => isProcessingImage = false);
      _showInvalidQRDialog(null);
      
      // Restart camera
      await _restartCamera();
      
    } catch (e) {
      print('❌ [PROCESS] Error processing QR image: $e');
      setState(() => isProcessingImage = false);
      _handleProcessingError('Failed to scan QR code from image: $e');
      await _restartCamera();
    }
  }

  // ============ GALLERY IMAGE PICKER ============

  Future<void> _pickImageFromGallery() async {
    print('📸 [GALLERY] Opening gallery to pick QR code image');

    try {
      // Stop camera while picking image to free resources
      await cameraController.stop();
      print('⏸️ [CAMERA] Camera stopped for gallery selection');

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );

      if (image == null) {
        print('⚠️ [GALLERY] No image selected');
        await _restartCamera();
        return;
      }

      print('✅ [GALLERY] Image selected: ${image.path}');
      setState(() => isProcessingImage = true);

      await _processQRImageFromFile(image);
      
      // Ensure camera is restarted after processing
      await _restartCamera();
      
    } catch (e) {
      print('❌ [GALLERY] Error picking image: $e');
      _handleProcessingError('Failed to pick image');
      await _restartCamera();
    }
  }

  // ============ DIALOGS ============

  void _showInvalidQRDialog(String? qrData) {
    print('💬 [DIALOG] Showing invalid QR dialog');
    final TextEditingController emailController = TextEditingController();

    if (qrData != null && qrData.isNotEmpty) {
      print('📋 QR Data received: $qrData');
    }

    // showDialog(
    //   context: context,
    //   barrierDismissible: false,
    //   builder: (context) => AlertDialog(
    //     title: Row(
    //       children: [
    //         Icon(Icons.error_outline, color: Colors.orange.shade700),
    //         const SizedBox(width: 8),
    //         const Text('Invalid QR Code'),
    //       ],
    //     ),
    //     content: Column(
    //       mainAxisSize: MainAxisSize.min,
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         const Text(
    //           'The scanned QR code does not contain a valid email address.',
    //           style: TextStyle(fontSize: 14),
    //         ),
    //         const SizedBox(height: 12),
    //         const Text(
    //           'Please enter the recipient\'s email address manually:',
    //           style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
    //         ),
    //         const SizedBox(height: 12),
    //         TextField(
    //           controller: emailController,
    //           decoration: const InputDecoration(
    //             labelText: 'Email Address',
    //             hintText: 'Enter recipient email',
    //             border: OutlineInputBorder(),
    //             prefixIcon: Icon(Icons.email),
    //           ),
    //           keyboardType: TextInputType.emailAddress,
    //           autofocus: true,
    //         ),
    //         if (qrData != null && qrData.isNotEmpty) ...[
    //           const SizedBox(height: 12),
    //           Container(
    //             padding: const EdgeInsets.all(8),
    //             decoration: BoxDecoration(
    //               color: Colors.grey.shade100,
    //               borderRadius: BorderRadius.circular(8),
    //             ),
    //             child: Column(
    //               crossAxisAlignment: CrossAxisAlignment.start,
    //               children: [
    //                 const Text(
    //                   'QR Data:',
    //                   style: TextStyle(
    //                     fontSize: 11,
    //                     fontWeight: FontWeight.bold,
    //                     color: Colors.grey,
    //                   ),
    //                 ),
    //                 const SizedBox(height: 4),
    //                 Text(
    //                   qrData,
    //                   style: const TextStyle(
    //                     fontSize: 11,
    //                     color: Colors.grey,
    //                   ),
    //                   overflow: TextOverflow.ellipsis,
    //                   maxLines: 3,
    //                 ),
    //               ],
    //             ),
    //           ),
    //         ],
    //       ],
    //     ),
    //     actions: [
    //       TextButton(
    //         onPressed: () {
    //           print('❌ [DIALOG] User cancelled');
    //           Navigator.pop(context);
    //           _resumeScanning();
    //         },
    //         child: const Text('Cancel'),
    //       ),
    //       ElevatedButton(
    //         style: ElevatedButton.styleFrom(
    //           backgroundColor: const Color(0xff0F67B1),
    //         ),
    //         onPressed: () {
    //           final email = emailController.text.trim();
    //           if (email.isNotEmpty && _isValidEmail(email)) {
    //             print('✅ [DIALOG] Valid email entered: $email');
    //             Navigator.pop(context);
    //             Future.microtask(() {
    //               _navigateToSendMoney(email);
    //             });
    //           } else {
    //             print('⚠️ [DIALOG] Invalid email entered: $email');
    //             ScaffoldMessenger.of(context).showSnackBar(
    //               const SnackBar(
    //                 content: Text('Please enter a valid email address'),
    //                 backgroundColor: Colors.red,
    //               ),
    //             );
    //           }
    //         },
    //         child: const Text('Continue'),
    //       ),
    //     ],
    //   ),
    // );


    showDialog(
  context: context,
  barrierDismissible: false,
  builder: (context) => AlertDialog(
    title: Row(
      children: [
        Icon(Icons.error_outline, color: Colors.orange.shade700),
        const SizedBox(width: 8),
        const Text('Invalid QR Code'),
      ],
    ),
    content: const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'The scanned QR code does not contain a valid email address.',
          style: TextStyle(fontSize: 14),
        ),
        // Removed: Email text field and QR data display
      ],
    ),
    actions: [
      TextButton(
        onPressed: () {
          print('❌ [DIALOG] User cancelled');
          Navigator.pop(context);
          _resumeScanning();
        },
        child: const Text('Cancel'),
      ),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff0F67B1),
        ),
        onPressed: () {
          // Since there's no email input, you might want to handle this differently
          // For example, just close the dialog or navigate without email
          print('❌ [DIALOG] Continue pressed without email');
          Navigator.pop(context);
          // Handle accordingly - maybe navigate to a different screen
          // or show another dialog
        },
        child: const Text('OK'),
      ),
    ],
  ),
);
  }

  void _showErrorDialog(String title, String message) {
    print('❌ [ERROR] Showing error dialog: $title - $message');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              print('🔄 [ERROR] User chose to try again');
              Navigator.pop(context);
              _resumeScanning();
              _restartCamera();
            },
            child: const Text('Try Again'),
          ),
          TextButton(
            onPressed: () {
              print('🏠 [ERROR] User chose to cancel');
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // ============ NAVIGATION ============

  void _navigateToSendMoney(String recipientEmail) {
    print(
      '🚀 [NAVIGATE] Navigating to SendMoneyScreen with recipient: $recipientEmail',
    );

    Future.microtask(() {
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                SendMoneyScreen(recipientEmail: recipientEmail),
          ),
        ).then((_) {
          print(
            '🔄 [NAVIGATE] Returned from SendMoneyScreen, resuming scanning',
          );
          _resumeScanning();
          _restartCamera();
        });
      }
    });
  }

  void _resumeScanning() {
    print('▶️ [RESUME] Resuming QR code scanning');
    setState(() {
      isScanning = true;
      scannedData = null;
    });
  }

  // ============ TORCH ============

  void _toggleTorch() {
    print('🔦 [TORCH] Toggling torch: ${!isTorchOn}');
    setState(() {
      isTorchOn = !isTorchOn;
    });
    cameraController.toggleTorch();
  }
}