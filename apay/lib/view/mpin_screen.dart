// // lib/screens/mpin_management_screen.dart
// import 'package:apay/service/mpin_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class MpinManagementScreen extends StatefulWidget {
//   const MpinManagementScreen({super.key});

//   @override
//   State<MpinManagementScreen> createState() => _MpinManagementScreenState();
// }

// class _MpinManagementScreenState extends State<MpinManagementScreen> {
//   final MpinService _mpinService = MpinService();

//   bool _hasMpin = false;
//   bool _isLoading = true;
//   String? _errorMessage;

//   // For setting MPIN
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _setMpinController = TextEditingController();
//   final TextEditingController _setConfirmMpinController =
//       TextEditingController();

//   // For changing MPIN
//   final TextEditingController _oldMpinController = TextEditingController();
//   final TextEditingController _newMpinController = TextEditingController();
//   final TextEditingController _confirmNewMpinController =
//       TextEditingController();

//   bool _isProcessing = false;

//   // Visibility toggles for MPIN fields
//   bool _obscurePassword = true;
//   bool _obscureSetMpin = true;
//   bool _obscureSetConfirmMpin = true;
//   bool _obscureOldMpin = true;
//   bool _obscureNewMpin = true;
//   bool _obscureConfirmNewMpin = true;

//   @override
//   void initState() {
//     super.initState();
//     _checkMpinStatus();
//   }

//   Future<void> _checkMpinStatus() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final response = await _mpinService.checkMpinStatus();
//       setState(() {
//         _hasMpin = response.hasMpin;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _handleSetMpin() async {
//     // Validate inputs
//     if (_passwordController.text.isEmpty ||
//         _setMpinController.text.isEmpty ||
//         _setConfirmMpinController.text.isEmpty) {
//       _showSnackBar('Please fill all fields');
//       return;
//     }

//     if (_setMpinController.text.length != 4) {
//       _showSnackBar('MPIN must be exactly 4 digits');
//       return;
//     }

//     if (_setMpinController.text != _setConfirmMpinController.text) {
//       _showSnackBar('MPIN and confirm MPIN do not match');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final response = await _mpinService.setMpin(
//         password: _passwordController.text,
//         mpin: _setMpinController.text,
//         confirmMpin: _setConfirmMpinController.text,
//       );

//       if (response.success) {
//         _showSnackBar(response.message, isSuccess: true);
//         // Reset form and refresh status
//         _passwordController.clear();
//         _setMpinController.clear();
//         _setConfirmMpinController.clear();
//         await _checkMpinStatus();

//         // Show success dialog
//         _showSuccessDialog('MPIN Set Successfully', response.message);
//       } else {
//         _showSnackBar(response.message);
//       }
//     } catch (e) {
//       _showSnackBar(e.toString());
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   Future<void> _handleChangeMpin() async {
//     // Validate inputs
//     if (_oldMpinController.text.isEmpty ||
//         _newMpinController.text.isEmpty ||
//         _confirmNewMpinController.text.isEmpty) {
//       _showSnackBar('Please fill all fields');
//       return;
//     }

//     if (_oldMpinController.text.length != 4 ||
//         _newMpinController.text.length != 4) {
//       _showSnackBar('MPIN must be exactly 4 digits');
//       return;
//     }

//     if (_newMpinController.text != _confirmNewMpinController.text) {
//       _showSnackBar('New MPIN and confirm MPIN do not match');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final response = await _mpinService.changeMpin(
//         oldMpin: _oldMpinController.text,
//         newMpin: _newMpinController.text,
//         confirmMpin: _confirmNewMpinController.text,
//       );

//       if (response.success) {
//         _showSnackBar(response.message, isSuccess: true);
//         // Reset form
//         _oldMpinController.clear();
//         _newMpinController.clear();
//         _confirmNewMpinController.clear();
//         await _checkMpinStatus();

//         // Show success dialog
//         _showSuccessDialog('MPIN Changed Successfully', response.message);
//       } else {
//         _showSnackBar(response.message);
//       }
//     } catch (e) {
//       _showSnackBar(e.toString());
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   void _showSnackBar(String message, {bool isSuccess = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isSuccess ? Colors.green : Colors.red,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   void _showSuccessDialog(String title, String message) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Row(
//             children: [
//               const Icon(Icons.check_circle, color: Colors.green),
//               const SizedBox(width: 8),
//               Text(title),
//             ],
//           ),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(_hasMpin ? 'Change MPIN' : 'Set MPIN'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _checkMpinStatus,
//           ),
//         ],
//       ),
//       body: _buildBody(),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(),
//             SizedBox(height: 16),
//             Text('Checking MPIN status...'),
//           ],
//         ),
//       );
//     }

//     if (_errorMessage != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
//               const SizedBox(height: 16),
//               Text(
//                 'Error: $_errorMessage',
//                 style: const TextStyle(fontSize: 16),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 24),
//               ElevatedButton.icon(
//                 onPressed: _checkMpinStatus,
//                 icon: const Icon(Icons.refresh),
//                 label: const Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildStatusCard(),
//           const SizedBox(height: 24),
//           if (!_hasMpin) _buildSetMpinForm(),
//           if (_hasMpin) _buildChangeMpinForm(),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusCard() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'MPIN Status',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Icon(
//                   _hasMpin ? Icons.check_circle : Icons.cancel,
//                   color: _hasMpin ? Colors.green : Colors.red,
//                   size: 28,
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         _hasMpin ? 'MPIN is Set' : 'MPIN Not Set',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w500,
//                           color: _hasMpin ? Colors.green : Colors.red,
//                         ),
//                       ),
//                       Text(
//                         _hasMpin
//                             ? 'You can change your MPIN below'
//                             : 'Please set your MPIN to secure your account',
//                         style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSetMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.lock_outline, color: Colors.blue),
//                 SizedBox(width: 8),
//                 Text(
//                   'Set New MPIN',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Create a 4-digit MPIN to secure your account',
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: _passwordController,
//               obscureText: _obscurePassword,
//               decoration: InputDecoration(
//                 labelText: 'Account Password',
//                 hintText: 'Enter your account password',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 prefixIcon: const Icon(Icons.lock),
//                 suffixIcon: IconButton(
//                   icon: Icon(
//                     _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                     color: Colors.grey,
//                   ),
//                   onPressed: () {
//                     setState(() {
//                       _obscurePassword = !_obscurePassword;
//                     });
//                   },
//                 ),
//                 filled: true,
//                 fillColor: Colors.grey[50],
//               ),
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _setMpinController,
//               label: 'New MPIN',
//               hint: 'Enter 4-digit MPIN',
//               obscure: _obscureSetMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureSetMpin = !_obscureSetMpin;
//                 });
//               },
//               icon: Icons.pin,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _setConfirmMpinController,
//               label: 'Confirm MPIN',
//               hint: 'Re-enter 4-digit MPIN',
//               obscure: _obscureSetConfirmMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureSetConfirmMpin = !_obscureSetConfirmMpin;
//                 });
//               },
//               icon: Icons.pin_outlined,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isProcessing ? null : _handleSetMpin,
//                 style: ElevatedButton.styleFrom(
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Set MPIN',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildChangeMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.change_circle, color: Colors.orange),
//                 SizedBox(width: 8),
//                 Text(
//                   'Change MPIN',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Update your 4-digit MPIN for better security',
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             _buildMpinTextField(
//               controller: _oldMpinController,
//               label: 'Current MPIN',
//               hint: 'Enter your current MPIN',
//               obscure: _obscureOldMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureOldMpin = !_obscureOldMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _newMpinController,
//               label: 'New MPIN',
//               hint: 'Enter new 4-digit MPIN',
//               obscure: _obscureNewMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureNewMpin = !_obscureNewMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _newMpinController,
//               label: 'Confirm New MPIN',
//               hint: 'Re-enter new MPIN',
//               obscure: _obscureConfirmNewMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureConfirmNewMpin = !_obscureConfirmNewMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isProcessing ? null : _handleChangeMpin,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Change MPIN',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMpinTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required bool obscure,
//     required VoidCallback onToggleVisibility,
//     required IconData icon,
//     required bool enabled,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: obscure,
//       maxLength: 4,
//       keyboardType: TextInputType.number,
//       inputFormatters: [
//         FilteringTextInputFormatter.digitsOnly,
//         LengthLimitingTextInputFormatter(4),
//       ],
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//         prefixIcon: Icon(icon, color: Colors.blue),
//         suffixIcon: IconButton(
//           icon: Icon(
//             obscure ? Icons.visibility_off : Icons.visibility,
//             color: Colors.grey,
//           ),
//           onPressed: onToggleVisibility,
//         ),
//         filled: true,
//         fillColor: Colors.grey[50],
//         counterText: '',
//       ),
//       enabled: enabled,
//     );
//   }

//   @override
//   void dispose() {
//     _passwordController.dispose();
//     _setMpinController.dispose();
//     _setConfirmMpinController.dispose();
//     _oldMpinController.dispose();
//     _newMpinController.dispose();
//     _confirmNewMpinController.dispose();
//     super.dispose();
//   }
// }

// // lib/screens/mpin_management_screen.dart
// import 'package:apay/model/mpin_model.dart';
// import 'package:apay/service/mpin_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class MpinManagementScreen extends StatefulWidget {
//   const MpinManagementScreen({super.key});

//   @override
//   State<MpinManagementScreen> createState() => _MpinManagementScreenState();
// }

// class _MpinManagementScreenState extends State<MpinManagementScreen> {
//   final MpinService _mpinService = MpinService();

//   bool _hasMpin = false;
//   bool _isLoading = true;
//   String? _errorMessage;

//   // For setting MPIN
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _setMpinController = TextEditingController();
//   final TextEditingController _setConfirmMpinController =
//       TextEditingController();

//   // For changing MPIN
//   final TextEditingController _oldMpinController = TextEditingController();
//   final TextEditingController _newMpinController = TextEditingController();
//   final TextEditingController _confirmNewMpinController =
//       TextEditingController();

//   // For verifying MPIN
//   final TextEditingController _verifyMpinController = TextEditingController();

//   bool _isProcessing = false;

//   // Visibility toggles for MPIN fields
//   bool _obscurePassword = true;
//   bool _obscureSetMpin = true;
//   bool _obscureSetConfirmMpin = true;
//   bool _obscureOldMpin = true;
//   bool _obscureNewMpin = true;
//   bool _obscureConfirmNewMpin = true;
//   bool _obscureVerifyMpin = true;

//   @override
//   void initState() {
//     super.initState();
//     _checkMpinStatus();
//   }

//   Future<void> _checkMpinStatus() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final response = await _mpinService.checkMpinStatus();
//       setState(() {
//         _hasMpin = response.hasMpin;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _handleSetMpin() async {
//     // Validate inputs
//     if (_passwordController.text.isEmpty ||
//         _setMpinController.text.isEmpty ||
//         _setConfirmMpinController.text.isEmpty) {
//       _showSnackBar('Please fill all fields');
//       return;
//     }

//     if (_setMpinController.text.length != 6) {
//       _showSnackBar('MPIN must be exactly 6 digits');
//       return;
//     }

//     if (_setMpinController.text != _setConfirmMpinController.text) {
//       _showSnackBar('MPIN and confirm MPIN do not match');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final response = await _mpinService.setMpin(
//         password: _passwordController.text,
//         mpin: _setMpinController.text,
//         confirmMpin: _setConfirmMpinController.text,
//       );

//       if (response.success) {
//         _showSnackBar(response.message, isSuccess: true);
//         // Reset form and refresh status
//         _passwordController.clear();
//         _setMpinController.clear();
//         _setConfirmMpinController.clear();
//         await _checkMpinStatus();

//         // Show success dialog
//         _showSuccessDialog('MPIN Set Successfully', response.message);
//       } else {
//         _showSnackBar(response.message);
//       }
//     } catch (e) {
//       _showSnackBar(e.toString());
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   Future<void> _handleChangeMpin() async {
//     // Validate inputs
//     if (_oldMpinController.text.isEmpty ||
//         _newMpinController.text.isEmpty ||
//         _confirmNewMpinController.text.isEmpty) {
//       _showSnackBar('Please fill all fields');
//       return;
//     }

//     if (_oldMpinController.text.length != 6 ||
//         _newMpinController.text.length != 6) {
//       _showSnackBar('MPIN must be exactly 6 digits');
//       return;
//     }

//     if (_newMpinController.text != _confirmNewMpinController.text) {
//       _showSnackBar('New MPIN and confirm MPIN do not match');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final response = await _mpinService.changeMpin(
//         oldMpin: _oldMpinController.text,
//         newMpin: _newMpinController.text,
//         confirmMpin: _confirmNewMpinController.text,
//       );

//       if (response.success) {
//         _showSnackBar(response.message, isSuccess: true);
//         // Reset form
//         _oldMpinController.clear();
//         _newMpinController.clear();
//         _confirmNewMpinController.clear();
//         await _checkMpinStatus();

//         // Show success dialog
//         _showSuccessDialog('MPIN Changed Successfully', response.message);
//       } else {
//         _showSnackBar(response.message);
//       }
//     } catch (e) {
//       _showSnackBar(e.toString());
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   Future<void> _handleVerifyMpin() async {
//     if (_verifyMpinController.text.isEmpty) {
//       _showSnackBar('Please enter your MPIN');
//       return;
//     }

//     if (_verifyMpinController.text.length != 6) {
//       _showSnackBar('MPIN must be exactly 6 digits');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final response = await _mpinService.verifyMpin(
//         mpin: _verifyMpinController.text,
//       );

//       if (response.valid) {
//         _showSnackBar('✅ MPIN is correct!', isSuccess: true);
//         _verifyMpinController.clear();
//       } else {
//         _showSnackBar('❌ MPIN is incorrect. Please try again.');
//       }
//     } catch (e) {
//       _showSnackBar(e.toString());
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   void _showSnackBar(String message, {bool isSuccess = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isSuccess ? Colors.green : Colors.red,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   void _showSuccessDialog(String title, String message) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Row(
//             children: [
//               const Icon(Icons.check_circle, color: Colors.green),
//               const SizedBox(width: 8),
//               Text(title),
//             ],
//           ),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(_hasMpin ? 'Change MPIN' : 'Set MPIN'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _checkMpinStatus,
//           ),
//         ],
//       ),
//       body: _buildBody(),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(),
//             SizedBox(height: 16),
//             Text('Checking MPIN status...'),
//           ],
//         ),
//       );
//     }

//     if (_errorMessage != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
//               const SizedBox(height: 16),
//               Text(
//                 'Error: $_errorMessage',
//                 style: const TextStyle(fontSize: 16),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 24),
//               ElevatedButton.icon(
//                 onPressed: _checkMpinStatus,
//                 icon: const Icon(Icons.refresh),
//                 label: const Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildStatusCard(),
//           const SizedBox(height: 24),
//           if (!_hasMpin) _buildSetMpinForm(),
//           if (_hasMpin) _buildChangeMpinForm(),
//           if (_hasMpin) const SizedBox(height: 24),
//           if (_hasMpin) _buildVerifyMpinForm(),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusCard() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'MPIN Status',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Icon(
//                   _hasMpin ? Icons.check_circle : Icons.cancel,
//                   color: _hasMpin ? Colors.green : Colors.red,
//                   size: 28,
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         _hasMpin ? 'MPIN is Set' : 'MPIN Not Set',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w500,
//                           color: _hasMpin ? Colors.green : Colors.red,
//                         ),
//                       ),
//                       Text(
//                         _hasMpin
//                             ? 'You can change or verify your MPIN below'
//                             : 'Please set your MPIN to secure your account',
//                         style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSetMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.lock_outline, color: Colors.blue),
//                 SizedBox(width: 8),
//                 Text(
//                   'Set New MPIN',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Create a 6-digit MPIN to secure your account',
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: _passwordController,
//               obscureText: _obscurePassword,
//               decoration: InputDecoration(
//                 labelText: 'Account Password',
//                 hintText: 'Enter your account password',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 prefixIcon: const Icon(Icons.lock),
//                 suffixIcon: IconButton(
//                   icon: Icon(
//                     _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                     color: Colors.grey,
//                   ),
//                   onPressed: () {
//                     setState(() {
//                       _obscurePassword = !_obscurePassword;
//                     });
//                   },
//                 ),
//                 filled: true,
//                 fillColor: Colors.grey[50],
//               ),
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _setMpinController,
//               label: 'New MPIN',
//               hint: 'Enter 6-digit MPIN',
//               obscure: _obscureSetMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureSetMpin = !_obscureSetMpin;
//                 });
//               },
//               icon: Icons.pin,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _setConfirmMpinController,
//               label: 'Confirm MPIN',
//               hint: 'Re-enter 6-digit MPIN',
//               obscure: _obscureSetConfirmMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureSetConfirmMpin = !_obscureSetConfirmMpin;
//                 });
//               },
//               icon: Icons.pin_outlined,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isProcessing ? null : _handleSetMpin,
//                 style: ElevatedButton.styleFrom(
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Set MPIN',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildChangeMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.change_circle, color: Colors.orange),
//                 SizedBox(width: 8),
//                 Text(
//                   'Change MPIN',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Update your 6-digit MPIN for better security',
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             _buildMpinTextField(
//               controller: _oldMpinController,
//               label: 'Current MPIN',
//               hint: 'Enter your current MPIN',
//               obscure: _obscureOldMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureOldMpin = !_obscureOldMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _newMpinController,
//               label: 'New MPIN',
//               hint: 'Enter new 6-digit MPIN',
//               obscure: _obscureNewMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureNewMpin = !_obscureNewMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _confirmNewMpinController,
//               label: 'Confirm New MPIN',
//               hint: 'Re-enter new MPIN',
//               obscure: _obscureConfirmNewMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureConfirmNewMpin = !_obscureConfirmNewMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isProcessing ? null : _handleChangeMpin,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Change MPIN',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildVerifyMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.verified, color: Colors.purple),
//                 SizedBox(width: 8),
//                 Text(
//                   'Verify MPIN',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Check if your MPIN is correct without changing anything',
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             _buildMpinTextField(
//               controller: _verifyMpinController,
//               label: 'Enter MPIN to Verify',
//               hint: 'Enter your 6-digit MPIN',
//               obscure: _obscureVerifyMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureVerifyMpin = !_obscureVerifyMpin;
//                 });
//               },
//               icon: Icons.verified,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isProcessing ? null : _handleVerifyMpin,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.purple,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Verify MPIN',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMpinTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required bool obscure,
//     required VoidCallback onToggleVisibility,
//     required IconData icon,
//     required bool enabled,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: obscure,
//       maxLength: 6,
//       keyboardType: TextInputType.number,
//       inputFormatters: [
//         FilteringTextInputFormatter.digitsOnly,
//         LengthLimitingTextInputFormatter(6),
//       ],
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//         prefixIcon: Icon(icon, color: Colors.blue),
//         suffixIcon: IconButton(
//           icon: Icon(
//             obscure ? Icons.visibility_off : Icons.visibility,
//             color: Colors.grey,
//           ),
//           onPressed: onToggleVisibility,
//         ),
//         filled: true,
//         fillColor: Colors.grey[50],
//         counterText: '',
//       ),
//       enabled: enabled,
//     );
//   }

//   @override
//   void dispose() {
//     _passwordController.dispose();
//     _setMpinController.dispose();
//     _setConfirmMpinController.dispose();
//     _oldMpinController.dispose();
//     _newMpinController.dispose();
//     _confirmNewMpinController.dispose();
//     _verifyMpinController.dispose();
//     super.dispose();
//   }
// }













// // lib/screens/mpin_management_screen.dart
// import 'package:apay/model/mpin_model.dart';
// import 'package:apay/service/mpin_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class MpinManagementScreen extends StatefulWidget {
//   const MpinManagementScreen({super.key});

//   @override
//   State<MpinManagementScreen> createState() => _MpinManagementScreenState();
// }

// class _MpinManagementScreenState extends State<MpinManagementScreen> {
//   final MpinService _mpinService = MpinService();

//   bool _hasMpin = false;
//   bool _isLoading = true;
//   String? _errorMessage;

//   // For setting MPIN
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _setMpinController = TextEditingController();
//   final TextEditingController _setConfirmMpinController =
//       TextEditingController();

//   // For changing MPIN
//   final TextEditingController _oldMpinController = TextEditingController();
//   final TextEditingController _newMpinController = TextEditingController();
//   final TextEditingController _confirmNewMpinController =
//       TextEditingController();

//   // For verifying MPIN
//   final TextEditingController _verifyMpinController = TextEditingController();

//   bool _isProcessing = false;

//   // Visibility toggles for MPIN fields
//   bool _obscurePassword = true;
//   bool _obscureSetMpin = true;
//   bool _obscureSetConfirmMpin = true;
//   bool _obscureOldMpin = true;
//   bool _obscureNewMpin = true;
//   bool _obscureConfirmNewMpin = true;
//   bool _obscureVerifyMpin = true;

//   @override
//   void initState() {
//     super.initState();
//     _checkTokenAndStatus();
//   }

//   Future<void> _checkTokenAndStatus() async {
//     // First check if token exists
//     final hasToken = await _mpinService.hasToken();
//     // developer.log('🔑 Has token: $hasToken');

//     if (hasToken) {
//       // Test token
//       await _mpinService.testToken();
//     } else {
//       //  developer.log('⚠️ No token found - user may need to login');
//       // Optionally redirect to login
//       // _showLoginRequiredDialog();
//     }

//     // Then check MPIN status
//     await _checkMpinStatus();
//   }

//   Future<void> _checkMpinStatus() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final response = await _mpinService.checkMpinStatus();
//       setState(() {
//         _hasMpin = response.hasMpin;
//         _isLoading = false;
//       });
//     } catch (e) {
//       final errorMsg = e.toString();
//       setState(() {
//         _errorMessage = errorMsg;
//         _isLoading = false;
//       });

//       // Handle unauthorized errors
//       if (errorMsg.contains('Unauthorized')) {
//         _handleUnauthorized();
//       }
//     }
//   }

//   void _handleUnauthorized() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Session Expired'),
//           content: const Text(
//             'Your session has expired. Please login again to continue.',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () async {
//                 // Clear the invalid token
//                 await _mpinService.clearToken();
//                 // Navigate to login screen
//                 if (mounted) {
//                   Navigator.of(context).pushReplacementNamed('/login');
//                 }
//               },
//               child: const Text('Login'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showLoginRequiredDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Login Required'),
//           content: const Text('Please login to manage your MPIN.'),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 if (mounted) {
//                   Navigator.of(context).pushReplacementNamed('/login');
//                 }
//               },
//               child: const Text('Login'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _handleSetMpin() async {
//     // Validate inputs
//     if (_passwordController.text.isEmpty ||
//         _setMpinController.text.isEmpty ||
//         _setConfirmMpinController.text.isEmpty) {
//       _showSnackBar('Please fill all fields');
//       return;
//     }

//     if (_setMpinController.text.length != 6) {
//       _showSnackBar('MPIN must be exactly 6 digits');
//       return;
//     }

//     if (_setMpinController.text != _setConfirmMpinController.text) {
//       _showSnackBar('MPIN and confirm MPIN do not match');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final response = await _mpinService.setMpin(
//         password: _passwordController.text,
//         mpin: _setMpinController.text,
//         confirmMpin: _setConfirmMpinController.text,
//       );

//       if (response.success) {
//         _showSnackBar(response.message, isSuccess: true);
//         // Reset form and refresh status
//         _passwordController.clear();
//         _setMpinController.clear();
//         _setConfirmMpinController.clear();
//         await _checkMpinStatus();

//         // Show success dialog
//         _showSuccessDialog('MPIN Set Successfully', response.message);
//       } else {
//         _showSnackBar(response.message);
//       }
//     } catch (e) {
//       final errorMsg = e.toString();
//       if (errorMsg.contains('Unauthorized')) {
//         _handleUnauthorized();
//       } else {
//         _showSnackBar(errorMsg);
//       }
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   Future<void> _handleChangeMpin() async {
//     // Validate inputs
//     if (_oldMpinController.text.isEmpty ||
//         _newMpinController.text.isEmpty ||
//         _confirmNewMpinController.text.isEmpty) {
//       _showSnackBar('Please fill all fields');
//       return;
//     }

//     if (_oldMpinController.text.length != 6 ||
//         _newMpinController.text.length != 6) {
//       _showSnackBar('MPIN must be exactly 6 digits');
//       return;
//     }

//     if (_newMpinController.text != _confirmNewMpinController.text) {
//       _showSnackBar('New MPIN and confirm MPIN do not match');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final response = await _mpinService.changeMpin(
//         oldMpin: _oldMpinController.text,
//         newMpin: _newMpinController.text,
//         confirmMpin: _confirmNewMpinController.text,
//       );

//       if (response.success) {
//         _showSnackBar(response.message, isSuccess: true);
//         // Reset form
//         _oldMpinController.clear();
//         _newMpinController.clear();
//         _confirmNewMpinController.clear();
//         await _checkMpinStatus();

//         // Show success dialog
//         _showSuccessDialog('MPIN Changed Successfully', response.message);
//       } else {
//         _showSnackBar(response.message);
//       }
//     } catch (e) {
//       final errorMsg = e.toString();
//       if (errorMsg.contains('Unauthorized')) {
//         _handleUnauthorized();
//       } else {
//         _showSnackBar(errorMsg);
//       }
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   Future<void> _handleVerifyMpin() async {
//     if (_verifyMpinController.text.isEmpty) {
//       _showSnackBar('Please enter your MPIN');
//       return;
//     }

//     if (_verifyMpinController.text.length != 6) {
//       _showSnackBar('MPIN must be exactly 6 digits');
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//     });

//     try {
//       final response = await _mpinService.verifyMpin(
//         mpin: _verifyMpinController.text,
//       );

//       if (response.valid) {
//         _showSnackBar('✅ MPIN is correct!', isSuccess: true);
//         _verifyMpinController.clear();
//       } else {
//         _showSnackBar('❌ MPIN is incorrect. Please try again.');
//       }
//     } catch (e) {
//       final errorMsg = e.toString();
//       if (errorMsg.contains('Unauthorized')) {
//         _handleUnauthorized();
//       } else {
//         _showSnackBar(errorMsg);
//       }
//     } finally {
//       setState(() {
//         _isProcessing = false;
//       });
//     }
//   }

//   void _showSnackBar(String message, {bool isSuccess = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isSuccess ? Colors.green : Colors.red,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   void _showSuccessDialog(String title, String message) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Row(
//             children: [
//               const Icon(Icons.check_circle, color: Colors.green),
//               const SizedBox(width: 8),
//               Text(title),
//             ],
//           ),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('OK'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(_hasMpin ? 'Change MPIN' : 'Set MPIN'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _checkTokenAndStatus,
//           ),
//         ],
//       ),
//       body: _buildBody(),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(),
//             SizedBox(height: 16),
//             Text('Checking MPIN status...'),
//           ],
//         ),
//       );
//     }

//     if (_errorMessage != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
//               const SizedBox(height: 16),
//               Text(
//                 'Error: $_errorMessage',
//                 style: const TextStyle(fontSize: 16),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 24),
//               ElevatedButton.icon(
//                 onPressed: _checkTokenAndStatus,
//                 icon: const Icon(Icons.refresh),
//                 label: const Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildStatusCard(),
//           const SizedBox(height: 24),
//           if (!_hasMpin) _buildSetMpinForm(),
//           if (_hasMpin) _buildChangeMpinForm(),
//           if (_hasMpin) const SizedBox(height: 24),
//           if (_hasMpin) _buildVerifyMpinForm(),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusCard() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'MPIN Status',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Icon(
//                   _hasMpin ? Icons.check_circle : Icons.cancel,
//                   color: _hasMpin ? Colors.green : Colors.red,
//                   size: 28,
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         _hasMpin ? 'MPIN is Set' : 'MPIN Not Set',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w500,
//                           color: _hasMpin ? Colors.green : Colors.red,
//                         ),
//                       ),
//                       Text(
//                         _hasMpin
//                             ? 'You can change or verify your MPIN below'
//                             : 'Please set your MPIN to secure your account',
//                         style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSetMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.lock_outline, color: Colors.blue),
//                 SizedBox(width: 8),
//                 Text(
//                   'Set New MPIN',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Create a 6-digit MPIN to secure your account',
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: _passwordController,
//               obscureText: _obscurePassword,
//               decoration: InputDecoration(
//                 labelText: 'Account Password',
//                 hintText: 'Enter your account password',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 prefixIcon: const Icon(Icons.lock),
//                 suffixIcon: IconButton(
//                   icon: Icon(
//                     _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                     color: Colors.grey,
//                   ),
//                   onPressed: () {
//                     setState(() {
//                       _obscurePassword = !_obscurePassword;
//                     });
//                   },
//                 ),
//                 filled: true,
//                 fillColor: Colors.grey[50],
//               ),
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _setMpinController,
//               label: 'New MPIN',
//               hint: 'Enter 6-digit MPIN',
//               obscure: _obscureSetMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureSetMpin = !_obscureSetMpin;
//                 });
//               },
//               icon: Icons.pin,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _setConfirmMpinController,
//               label: 'Confirm MPIN',
//               hint: 'Re-enter 6-digit MPIN',
//               obscure: _obscureSetConfirmMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureSetConfirmMpin = !_obscureSetConfirmMpin;
//                 });
//               },
//               icon: Icons.pin_outlined,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isProcessing ? null : _handleSetMpin,
//                 style: ElevatedButton.styleFrom(
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Set MPIN',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildChangeMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.change_circle, color: Colors.orange),
//                 SizedBox(width: 8),
//                 Text(
//                   'Change MPIN',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Update your 6-digit MPIN for better security',
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             _buildMpinTextField(
//               controller: _oldMpinController,
//               label: 'Current MPIN',
//               hint: 'Enter your current MPIN',
//               obscure: _obscureOldMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureOldMpin = !_obscureOldMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _newMpinController,
//               label: 'New MPIN',
//               hint: 'Enter new 6-digit MPIN',
//               obscure: _obscureNewMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureNewMpin = !_obscureNewMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _confirmNewMpinController,
//               label: 'Confirm New MPIN',
//               hint: 'Re-enter new MPIN',
//               obscure: _obscureConfirmNewMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureConfirmNewMpin = !_obscureConfirmNewMpin;
//                 });
//               },
//               icon: Icons.lock_outline,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isProcessing ? null : _handleChangeMpin,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Change MPIN',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildVerifyMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.verified, color: Colors.purple),
//                 SizedBox(width: 8),
//                 Text(
//                   'Verify MPIN',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Check if your MPIN is correct without changing anything',
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             _buildMpinTextField(
//               controller: _verifyMpinController,
//               label: 'Enter MPIN to Verify',
//               hint: 'Enter your 6-digit MPIN',
//               obscure: _obscureVerifyMpin,
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureVerifyMpin = !_obscureVerifyMpin;
//                 });
//               },
//               icon: Icons.verified,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed: _isProcessing ? null : _handleVerifyMpin,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.purple,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: _isProcessing
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Verify MPIN',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMpinTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required bool obscure,
//     required VoidCallback onToggleVisibility,
//     required IconData icon,
//     required bool enabled,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: obscure,
//       maxLength: 6,
//       keyboardType: TextInputType.number,
//       inputFormatters: [
//         FilteringTextInputFormatter.digitsOnly,
//         LengthLimitingTextInputFormatter(6),
//       ],
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//         prefixIcon: Icon(icon, color: Colors.blue),
//         suffixIcon: IconButton(
//           icon: Icon(
//             obscure ? Icons.visibility_off : Icons.visibility,
//             color: Colors.grey,
//           ),
//           onPressed: onToggleVisibility,
//         ),
//         filled: true,
//         fillColor: Colors.grey[50],
//         counterText: '',
//       ),
//       enabled: enabled,
//     );
//   }

//   @override
//   void dispose() {
//     _passwordController.dispose();
//     _setMpinController.dispose();
//     _setConfirmMpinController.dispose();
//     _oldMpinController.dispose();
//     _newMpinController.dispose();
//     _confirmNewMpinController.dispose();
//     _verifyMpinController.dispose();
//     super.dispose();
//   }
// }





// lib/screens/mpin_management_screen.dart
import 'package:apay/model/mpin_model.dart';
import 'package:apay/service/mpin_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MpinManagementScreen extends StatefulWidget {
  const MpinManagementScreen({super.key});

  @override
  State<MpinManagementScreen> createState() => _MpinManagementScreenState();
}

class _MpinManagementScreenState extends State<MpinManagementScreen> {
  final MpinService _mpinService = MpinService();

  bool _hasMpin = false;
  bool _isLoading = true;
  String? _errorMessage;

  // For setting MPIN
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _setMpinController = TextEditingController();
  final TextEditingController _setConfirmMpinController =
      TextEditingController();

  // For changing MPIN
  final TextEditingController _oldMpinController = TextEditingController();
  final TextEditingController _newMpinController = TextEditingController();
  final TextEditingController _confirmNewMpinController =
      TextEditingController();

  bool _isProcessing = false;

  // Visibility toggles for MPIN fields
  bool _obscurePassword = true;
  bool _obscureSetMpin = true;
  bool _obscureSetConfirmMpin = true;
  bool _obscureOldMpin = true;
  bool _obscureNewMpin = true;
  bool _obscureConfirmNewMpin = true;

  @override
  void initState() {
    super.initState();
    _checkMpinStatus();
  }

  Future<void> _checkMpinStatus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _mpinService.checkMpinStatus();
      setState(() {
        _hasMpin = response.hasMpin;
        _isLoading = false;
      });
    } catch (e) {
      final errorMsg = e.toString();
      setState(() {
        _errorMessage = errorMsg;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSetMpin() async {
    // Validate inputs
    if (_passwordController.text.isEmpty ||
        _setMpinController.text.isEmpty ||
        _setConfirmMpinController.text.isEmpty) {
      _showSnackBar('Please fill all fields');
      return;
    }

    if (_setMpinController.text.length != 6) {
      _showSnackBar('MPIN must be exactly 6 digits');
      return;
    }

    if (_setMpinController.text != _setConfirmMpinController.text) {
      _showSnackBar('MPIN and confirm MPIN do not match');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final response = await _mpinService.setMpin(
        password: _passwordController.text,
        mpin: _setMpinController.text,
        confirmMpin: _setConfirmMpinController.text,
      );

      if (response.success) {
        _showSnackBar(response.message, isSuccess: true);
        // Reset form and refresh status
        _passwordController.clear();
        _setMpinController.clear();
        _setConfirmMpinController.clear();
        await _checkMpinStatus();

        // Show success dialog
        _showSuccessDialog('MPIN Set Successfully', response.message);
      } else {
        _showSnackBar(response.message);
      }
    } catch (e) {
      _showSnackBar(e.toString());
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _handleChangeMpin() async {
    // Validate inputs
    if (_oldMpinController.text.isEmpty ||
        _newMpinController.text.isEmpty ||
        _confirmNewMpinController.text.isEmpty) {
      _showSnackBar('Please fill all fields');
      return;
    }

    if (_oldMpinController.text.length != 6 ||
        _newMpinController.text.length != 6) {
      _showSnackBar('MPIN must be exactly 6 digits');
      return;
    }

    if (_newMpinController.text != _confirmNewMpinController.text) {
      _showSnackBar('New MPIN and confirm MPIN do not match');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final response = await _mpinService.changeMpin(
        oldMpin: _oldMpinController.text,
        newMpin: _newMpinController.text,
        confirmMpin: _confirmNewMpinController.text,
      );

      if (response.success) {
        _showSnackBar(response.message, isSuccess: true);
        // Reset form
        _oldMpinController.clear();
        _newMpinController.clear();
        _confirmNewMpinController.clear();
        await _checkMpinStatus();

        // Show success dialog
        _showSuccessDialog('MPIN Changed Successfully', response.message);
      } else {
        _showSnackBar(response.message);
      }
    } catch (e) {
      // Just show the error message - don't handle unauthorized specially
      _showSnackBar(e.toString());
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 8),
              Text(title),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_hasMpin ? 'Change MPIN' : 'Set MPIN'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _checkMpinStatus,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Checking MPIN status...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                'Error: $_errorMessage',
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _checkMpinStatus,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_hasMpin) _buildSetMpinForm(),
          if (_hasMpin) _buildChangeMpinForm(),
        ],
      ),
    );
  }

  Widget _buildSetMpinForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lock_outline, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Set New MPIN',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Create a 6-digit MPIN to secure your account',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Account Password',
                hintText: 'Enter your account password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              enabled: !_isProcessing,
            ),
            const SizedBox(height: 16),
            _buildMpinTextField(
              controller: _setMpinController,
              label: 'New MPIN',
              hint: 'Enter 6-digit MPIN',
              obscure: _obscureSetMpin,
              onToggleVisibility: () {
                setState(() {
                  _obscureSetMpin = !_obscureSetMpin;
                });
              },
              icon: Icons.pin,
              enabled: !_isProcessing,
            ),
            const SizedBox(height: 16),
            _buildMpinTextField(
              controller: _setConfirmMpinController,
              label: 'Confirm MPIN',
              hint: 'Re-enter 6-digit MPIN',
              obscure: _obscureSetConfirmMpin,
              onToggleVisibility: () {
                setState(() {
                  _obscureSetConfirmMpin = !_obscureSetConfirmMpin;
                });
              },
              icon: Icons.pin_outlined,
              enabled: !_isProcessing,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _handleSetMpin,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Set MPIN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChangeMpinForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.change_circle, color: Colors.orange),
                SizedBox(width: 8),
                Text(
                  'Change MPIN',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Update your 6-digit MPIN for better security',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            _buildMpinTextField(
              controller: _oldMpinController,
              label: 'Current MPIN',
              hint: 'Enter your current MPIN',
              obscure: _obscureOldMpin,
              onToggleVisibility: () {
                setState(() {
                  _obscureOldMpin = !_obscureOldMpin;
                });
              },
              icon: Icons.lock_outline,
              enabled: !_isProcessing,
            ),
            const SizedBox(height: 16),
            _buildMpinTextField(
              controller: _newMpinController,
              label: 'New MPIN',
              hint: 'Enter new 6-digit MPIN',
              obscure: _obscureNewMpin,
              onToggleVisibility: () {
                setState(() {
                  _obscureNewMpin = !_obscureNewMpin;
                });
              },
              icon: Icons.lock_outline,
              enabled: !_isProcessing,
            ),
            const SizedBox(height: 16),
            _buildMpinTextField(
              controller: _confirmNewMpinController,
              label: 'Confirm New MPIN',
              hint: 'Re-enter new MPIN',
              obscure: _obscureConfirmNewMpin,
              onToggleVisibility: () {
                setState(() {
                  _obscureConfirmNewMpin = !_obscureConfirmNewMpin;
                });
              },
              icon: Icons.lock_outline,
              enabled: !_isProcessing,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _handleChangeMpin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Change MPIN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMpinTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool obscure,
    required VoidCallback onToggleVisibility,
    required IconData icon,
    required bool enabled,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      maxLength: 6,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        prefixIcon: Icon(icon, color: Colors.blue),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: onToggleVisibility,
        ),
        filled: true,
        fillColor: Colors.grey[50],
        counterText: '',
      ),
      enabled: enabled,
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _setMpinController.dispose();
    _setConfirmMpinController.dispose();
    _oldMpinController.dispose();
    _newMpinController.dispose();
    _confirmNewMpinController.dispose();
    super.dispose();
  }
}