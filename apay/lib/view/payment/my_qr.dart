// // My QR Code Sheet Widget
// import 'dart:convert';
// import 'dart:io';
// import 'dart:typed_data';

// import 'package:apay/model/profile_model.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:screenshot/screenshot.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class MyQRCodeSheet extends StatefulWidget {
//   final AuthorModel userProfile;
//   final ScreenshotController screenshotController;
//   final String? phoneNumber;

//   const MyQRCodeSheet({
//     Key? key,
//     required this.userProfile,
//     required this.screenshotController,
//     this.phoneNumber,
//   }) : super(key: key);

//   @override
//   State<MyQRCodeSheet> createState() => _MyQRCodeSheetState();
// }

// class _MyQRCodeSheetState extends State<MyQRCodeSheet> {
//   bool isGeneratingQR = false;
//   String qrData = '';
//   String? _userPhone;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserPhone();
//     _generateQRData();
//   }

//   Future<void> _loadUserPhone() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       setState(() {
//         _userPhone = prefs.getString('user_phone') ?? widget.phoneNumber;
//       });
//     } catch (e) {
//       print('❌ Error loading phone: $e');
//     }
//   }

//   void _generateQRData() {
//     setState(() {
//       isGeneratingQR = true;
//     });

//     final qrJson = {
//       'email': widget.userProfile.email,
//       'name': widget.userProfile.getDisplayName(),
//       'phone': _userPhone ?? widget.phoneNumber ?? '',
//       'type': 'payment_request',
//       'app': 'amejpay',
//       'version': '1.0',
//     };

//     qrData = jsonEncode(qrJson);

//     setState(() {
//       isGeneratingQR = false;
//     });
//   }

//   String _getInitials(String name) {
//     if (name.isEmpty) return '?';
//     final parts = name.trim().split(' ');
//     if (parts.isEmpty) return '?';
//     if (parts.length == 1) {
//       return parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '?';
//     }
//     final first = parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '';
//     final last = parts[1].isNotEmpty ? parts[1][0].toUpperCase() : '';
//     return first + last;
//   }

//   Future<void> _shareQRCode() async {
//     try {
//       final Uint8List? image = await widget.screenshotController.capture();

//       if (image != null) {
//         final directory = await getTemporaryDirectory();
//         final imagePath = await File(
//           '${directory.path}/amejpay_qr_${widget.userProfile.email}.png',
//         ).create();
//         await imagePath.writeAsBytes(image);

//         final shareText = _buildShareText();

//         await Share.shareXFiles(
//           [XFile(imagePath.path)],
//           text: shareText,
//           subject: 'Pay me with AmejPay',
//         );
//       } else {
//         await Share.share(_buildShareText(), subject: 'Pay me with AmejPay');
//       }
//     } catch (e) {
//       await Share.share(_buildShareText(), subject: 'Pay me with AmejPay');
//     }
//   }

//   //   String _buildShareText() {
//   //     final userName = widget.userProfile.getDisplayName();
//   //     final userEmail = widget.userProfile.email;
//   //     final userPhone = _userPhone ?? widget.phoneNumber ?? 'Not provided';
//   //     final appLink = 'https://amejpays.com';

//   //     return '''Pay $userName with AmejPay

//   // 📧 Email: $userEmail
//   // 📱 Phone: $userPhone

//   // 💰 Send money securely using the QR code or contact above.

//   // 📱 Get the AmejPay app: $appLink

//   // AmejPay - Fast, secure, and easy payments.
//   // ''';
//   //   }

//   String _buildShareText() {
//     final userName = widget.userProfile.getDisplayName();
//     final userEmail = widget.userProfile.email;
//     final userPhone = _userPhone ?? widget.phoneNumber ?? 'Not provided';
//     final appLink = 'https://amejpays.com';

//     return '''
//  AmejPay: $appLink
// ''';
//   }

//   // Build the complete QR card widget
//   Widget _buildQRCard() {
//     final userName = widget.userProfile.getDisplayName();
//     final userEmail = widget.userProfile.email;
//     final userPhone = _userPhone ?? widget.phoneNumber ?? '';
//     final initials = _getInitials(userName);

//     return Container(
//       width: 320,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 20,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Middle: User Info with Avatar
//           Row(
//             children: [
//               // Avatar
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(10),
//                 child: Container(
//                   width: 40,
//                   height: 40,
//                   padding: const EdgeInsets.all(4),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: Colors.grey.shade300, width: 1),
//                   ),
//                   child: Image.asset(
//                     'assets/images/logo.png',
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//               ),
// SizedBox(width: 12),
//               // User Details
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       userName,
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                       ),
//                     ),
// SizedBox(height: 2),
//                     Text(
//                       userEmail,
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Theme.of(context).textTheme.bodySmall?.color,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     if (userPhone.isNotEmpty) ...[
// SizedBox(height: 2),
//                       Text(
//                         userPhone,
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Theme.of(context).textTheme.bodySmall?.color,
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 20),

//           // QR Code (without logo inside)
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
// border: Border.all(color: Color(0xffE2E8F0)),
//             ),
//             child: isGeneratingQR
// ? SizedBox(
//                     width: 180,
//                     height: 180,
//                     child: Center(
//                       child: CircularProgressIndicator(
//                         color: Theme.of(context).colorScheme.primary,
//                       ),
//                     ),
//                   )
//                 : QrImageView(
//                     data: qrData,
//                     version: QrVersions.auto,
//                     size: 180,
//                     gapless: false,
//                     errorStateBuilder: (cxt, err) {
//                       return const Center(
//                         child: Text(
//                           'Error generating QR code',
//                           style: TextStyle(color: Colors.red),
//                         ),
//                       );
//                     },
//                   ),
//           ),

//           const SizedBox(height: 16),

//           // Bottom: Scan instruction
//           Container(
//             padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//             decoration: BoxDecoration(
//               color: const Color(0xffF1F5F9),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Text(
//               'Scan QR code to receive money',
//               style: TextStyle(
//                 fontSize: 13,
//                 color: Color(0xff475569),
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),

//           const SizedBox(height: 12),

//           // Bottom: AmejPay tagline
//           const Text(
//             'AmejPay • Fast & Secure Payments',
//             style: TextStyle(
//               fontSize: 10,
//               color: Color(0xff94A3B8),
//               letterSpacing: 0.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final double screenHeight = MediaQuery.of(context).size.height;

//     return Container(
//       constraints: BoxConstraints(maxHeight: screenHeight * 0.92),
//       padding: const EdgeInsets.all(16),
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//       ),
//       child: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             // Handle bar
//             Container(
//               width: 40,
//               height: 4,
//               margin: const EdgeInsets.only(bottom: 16),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade300,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),

//             // Header
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
// SizedBox(width: 40),
// Text(
//                   'My QR Code',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                     color: Theme.of(context).textTheme.bodyMedium?.color,
//                   ),
//                 ),
//                 IconButton(
//                   icon: Icon(Icons.close, color: Theme.of(context).textTheme.bodySmall?.color),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 16),

//             // The QR Card (this will be captured in screenshot)
//             Screenshot(
//               controller: widget.screenshotController,
//               child: _buildQRCard(),
//             ),

// SizedBox(height: 24),

//             // Action Buttons
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: Theme.of(context).colorScheme.primary,
// side: BorderSide(color: Theme.of(context).colorScheme.primary),
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     onPressed: () => Navigator.pop(context),
// icon: Icon(Icons.close, size: 20),
// label: Text('Close'),
//                   ),
//                 ),
// SizedBox(width: 12),
//                 Expanded(
//                   child: ElevatedButton.icon(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Theme.of(context).colorScheme.primary,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     onPressed: _shareQRCode,
//                     icon: const Icon(Icons.share, size: 20),
//                     label: const Text('Share QR Code'),
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 12),

//             // Copy buttons
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 TextButton.icon(
//                   onPressed: () {
//                     Clipboard.setData(
//                       ClipboardData(text: widget.userProfile.email),
//                     );
//                     ScaffoldMessenger.of(context).showSnackBar(
// SnackBar(
//                         content: Text('Email copied to clipboard'),
//                       ),
//                     );
//                   },
// icon: Icon(
//                     Icons.copy,
//                     size: 16,
//                     color: Theme.of(context).textTheme.bodySmall?.color,
//                   ),
// label: Text(
//                     'Copy Email',
//                     style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 13),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 if (_userPhone != null && _userPhone!.isNotEmpty)
//                   TextButton.icon(
//                     onPressed: () {
//                       Clipboard.setData(ClipboardData(text: _userPhone!));
//                       ScaffoldMessenger.of(context).showSnackBar(
// SnackBar(
//                           content: Text('Phone copied to clipboard'),
//                         ),
//                       );
//                     },
// icon: Icon(
//                       Icons.copy,
//                       size: 16,
//                       color: Theme.of(context).textTheme.bodySmall?.color,
//                     ),
// label: Text(
//                       'Copy Phone',
//                       style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 13),
//                     ),
//                   ),
//               ],
//             ),

//             SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
//           ],
//         ),
//       ),
//     );
//   }
// }

// My QR Code Sheet Widget
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:apay/model/profile_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyQRCodeSheet extends StatefulWidget {
  final AuthorModel userProfile;
  final ScreenshotController screenshotController;
  final String? phoneNumber;

  MyQRCodeSheet({
    Key? key,
    required this.userProfile,
    required this.screenshotController,
    this.phoneNumber,
  }) : super(key: key);

  @override
  State<MyQRCodeSheet> createState() => _MyQRCodeSheetState();
}

class _MyQRCodeSheetState extends State<MyQRCodeSheet> {
  bool isGeneratingQR = false;
  String qrData = '';
  String? _userPhone;

  @override
  void initState() {
    super.initState();
    _loadUserPhone();
    _generateQRData();
  }

  Future<void> _loadUserPhone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _userPhone = prefs.getString('user_phone') ?? widget.phoneNumber;
      });
    } catch (e) {
      print('❌ Error loading phone: $e');
    }
  }

  void _generateQRData() {
    setState(() {
      isGeneratingQR = true;
    });

    final qrJson = {
      'email': widget.userProfile.email,
      'name': widget.userProfile.getDisplayName(),
      'phone': _userPhone ?? widget.phoneNumber ?? '',
      'type': 'payment_request',
      'app': 'amejpay',
      'version': '1.0',
    };

    qrData = jsonEncode(qrJson);

    setState(() {
      isGeneratingQR = false;
    });
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '?';
    }
    final first = parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '';
    final last = parts[1].isNotEmpty ? parts[1][0].toUpperCase() : '';
    return first + last;
  }

  Future<void> _shareQRCode() async {
    try {
      final Uint8List? image = await widget.screenshotController.capture();

      if (image != null) {
        final directory = await getTemporaryDirectory();
        final imagePath = await File(
          '${directory.path}/amejpay_qr_${widget.userProfile.email}.png',
        ).create();
        await imagePath.writeAsBytes(image);

        final shareText = _buildShareText();

        await Share.shareXFiles(
          [XFile(imagePath.path)],
          text: shareText,
          subject: 'Pay me with AmejPay',
        );
      } else {
        await Share.share(_buildShareText(), subject: 'Pay me with AmejPay');
      }
    } catch (e) {
      await Share.share(_buildShareText(), subject: 'Pay me with AmejPay');
    }
  }

  String _buildShareText() {
    final userName = widget.userProfile.getDisplayName();
    final userEmail = widget.userProfile.email;
    final userPhone = _userPhone ?? widget.phoneNumber ?? 'Not provided';
    final appLink = 'https://amejpays.com';

    return '''
AmejPay: $appLink
''';
  }

  // Build the complete QR card widget
  Widget _buildQRCard() {
    final userName = widget.userProfile.getDisplayName();
    final userEmail = widget.userProfile.email;
    final userPhone = _userPhone ?? widget.phoneNumber ?? '';

    return Container(
      width: 320,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top: Logo (Bigger Size)
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Color(0xff1D4ED8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 20),

          // QR Code
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: isGeneratingQR
                ? SizedBox(
                    width: 180,
                    height: 180,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  )
                : QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 180,
                    gapless: false,
                    errorStateBuilder: (cxt, err) {
                      return const Center(
                        child: Text(
                          'Error generating QR code',
                          style: TextStyle(color: Colors.red),
                        ),
                      );
                    },
                  ),
          ),

          SizedBox(height: 20),

          // User Name (Below QR)
          Text(
            userName,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),

          SizedBox(height: 4),

          // User Email
          Text(
            userEmail,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),

          if (userPhone.isNotEmpty) ...[
            SizedBox(height: 2),
            Text(
              userPhone,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],

          SizedBox(height: 16),

          // Divider
          Container(
            width: 60,
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),

          SizedBox(height: 16),

          // Scan instruction
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Scan QR code to receive money',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xff475569),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Tagline
          const Text(
            'AmejPay • Fast & Secure Payments',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xff94A3B8),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Container(
      constraints: BoxConstraints(maxHeight: screenHeight * 0.92),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(width: 40),
                Text(
                  'My QR Code',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),

            SizedBox(height: 16),

            // The QR Card (this will be captured in screenshot)
            Screenshot(
              controller: widget.screenshotController,
              child: _buildQRCard(),
            ),

            SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, size: 20),
                    label: Text('Close'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _shareQRCode,
                    icon: const Icon(Icons.share, size: 20),
                    label: const Text('Share QR Code'),
                  ),
                ),
              ],
            ),

            SizedBox(height: 12),

            // Copy buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: widget.userProfile.email),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Email copied to clipboard')),
                    );
                  },
                  icon: Icon(
                    Icons.copy,
                    size: 16,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                  label: Text(
                    'Copy Email',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontSize: 13,
                    ),
                  ),
                ),
                SizedBox(width: 16),
                if (_userPhone != null && _userPhone!.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _userPhone!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Phone copied to clipboard')),
                      );
                    },
                    icon: Icon(
                      Icons.copy,
                      size: 16,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                    label: Text(
                      'Copy Phone',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
          ],
        ),
      ),
    );
  }
}
