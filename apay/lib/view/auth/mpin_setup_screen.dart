// // lib/screens/mpin_setup_screen.dart
// import 'package:apay/service/mpin_service.dart';
// import 'package:apay/model/mpin_model.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class MpinSetupScreen extends StatefulWidget {
//   const MpinSetupScreen({super.key});

//   @override
//   State<MpinSetupScreen> createState() => _MpinSetupScreenState();
// }

// class _MpinSetupScreenState extends State<MpinSetupScreen> {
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

//   // Visibility toggles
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
//     final mpinError = validateMpin(_setMpinController.text);
//     if (mpinError != null) {
//       _showSnackBar(mpinError);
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
//         _passwordController.clear();
//         _setMpinController.clear();
//         _setConfirmMpinController.clear();
//         await _checkMpinStatus();

//         _showSuccessDialog(
//           'MPIN Set Successfully',
//           'Your MPIN has been set successfully. You can now use it to secure your account.',
//         );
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
//     if (_oldMpinController.text.isEmpty ||
//         _newMpinController.text.isEmpty ||
//         _confirmNewMpinController.text.isEmpty) {
//       _showSnackBar('Please fill all fields');
//       return;
//     }

//     final mpinError = validateMpin(_newMpinController.text);
//     if (mpinError != null) {
//       _showSnackBar(mpinError);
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
//         _oldMpinController.clear();
//         _newMpinController.clear();
//         _confirmNewMpinController.clear();
//         await _checkMpinStatus();

//         _showSuccessDialog(
//           'MPIN Changed Successfully',
//           'Your MPIN has been changed successfully. Remember your new MPIN for future logins.',
//         );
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
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }

//   void _showSuccessDialog(String title, String message) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           title: Column(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: const BoxDecoration(
//                   color: Colors.green,
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(Icons.check, color: Colors.white, size: 32),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//           content: Text(
//             message,
//             textAlign: TextAlign.center,
//             style: const TextStyle(fontSize: 16),
//           ),
//           actions: [
//             Center(
//               child: ElevatedButton(
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                 },
//                 style: ElevatedButton.styleFrom(
//                   minimumSize: const Size(200, 45),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: const Text('OK'),
//               ),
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
//         elevation: 0,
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
//             Text(
//               'Checking MPIN status...',
//               style: TextStyle(fontSize: 16, color: Colors.grey),
//             ),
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
//                 style: ElevatedButton.styleFrom(
//                   minimumSize: const Size(200, 45),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(20.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildHeader(),
//           const SizedBox(height: 24),
//           if (!_hasMpin) _buildSetMpinForm(),
//           if (_hasMpin) _buildChangeMpinForm(),
//           const SizedBox(height: 20),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             _hasMpin ? Colors.orange.shade400 : Colors.blue.shade400,
//             _hasMpin ? Colors.orange.shade600 : Colors.blue.shade600,
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: (_hasMpin ? Colors.orange : Colors.blue).withOpacity(0.3),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               _hasMpin ? Icons.lock : Icons.lock_outline,
//               color: _hasMpin ? Colors.orange : Colors.blue,
//               size: 28,
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   _hasMpin ? 'MPIN is Set' : 'MPIN Not Set',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   _hasMpin
//                       ? 'Your account is secured with MPIN'
//                       : 'Set up MPIN to secure your account',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.9),
//                     fontSize: 14,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Icon(
//             _hasMpin ? Icons.check_circle : Icons.warning,
//             color: Colors.white,
//             size: 30,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSetMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.lock_outline, color: Colors.blue),
//                 SizedBox(width: 10),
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
//             const SizedBox(height: 24),
//             _buildTextField(
//               controller: _passwordController,
//               label: 'Account Password',
//               hint: 'Enter your account password',
//               obscure: _obscurePassword,
//               onToggle: () {
//                 setState(() {
//                   _obscurePassword = !_obscurePassword;
//                 });
//               },
//               icon: Icons.lock,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _setMpinController,
//               label: 'New MPIN',
//               hint: 'Enter 6-digit MPIN',
//               obscure: _obscureSetMpin,
//               onToggle: () {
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
//               onToggle: () {
//                 setState(() {
//                   _obscureSetConfirmMpin = !_obscureSetConfirmMpin;
//                 });
//               },
//               icon: Icons.pin_outlined,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             _buildSubmitButton(
//               onPressed: _handleSetMpin,
//               label: 'Set MPIN Test',
//               isProcessing: _isProcessing,
//               color: Colors.blue,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildChangeMpinForm() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.change_circle, color: Colors.orange),
//                 SizedBox(width: 10),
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
//             const SizedBox(height: 24),
//             _buildMpinTextField(
//               controller: _oldMpinController,
//               label: 'Current MPIN',
//               hint: 'Enter your current MPIN',
//               obscure: _obscureOldMpin,
//               onToggle: () {
//                 setState(() {
//                   _obscureOldMpin = !_obscureOldMpin;
//                 });
//               },
//               icon: Icons.pin,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _newMpinController,
//               label: 'New MPIN',
//               hint: 'Enter new 6-digit MPIN',
//               obscure: _obscureNewMpin,
//               onToggle: () {
//                 setState(() {
//                   _obscureNewMpin = !_obscureNewMpin;
//                 });
//               },
//               icon: Icons.pin_outlined,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 16),
//             _buildMpinTextField(
//               controller: _confirmNewMpinController,
//               label: 'Confirm New MPIN',
//               hint: 'Re-enter new MPIN',
//               obscure: _obscureConfirmNewMpin,
//               onToggle: () {
//                 setState(() {
//                   _obscureConfirmNewMpin = !_obscureConfirmNewMpin;
//                 });
//               },
//               icon: Icons.pin_outlined,
//               enabled: !_isProcessing,
//             ),
//             const SizedBox(height: 24),
//             _buildSubmitButton(
//               onPressed: _handleChangeMpin,
//               label: 'Change MPIN',
//               isProcessing: _isProcessing,
//               color: Colors.orange,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required bool obscure,
//     required VoidCallback onToggle,
//     required IconData icon,
//     required bool enabled,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: obscure,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         prefixIcon: Icon(icon, color: Colors.blue),
//         suffixIcon: IconButton(
//           icon: Icon(
//             obscure ? Icons.visibility_off : Icons.visibility,
//             color: Colors.grey,
//           ),
//           onPressed: onToggle,
//         ),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 12,
//         ),
//       ),
//       enabled: enabled,
//     );
//   }

//   Widget _buildMpinTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required bool obscure,
//     required VoidCallback onToggle,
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
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         prefixIcon: Icon(icon, color: Colors.blue),
//         suffixIcon: IconButton(
//           icon: Icon(
//             obscure ? Icons.visibility_off : Icons.visibility,
//             color: Colors.grey,
//           ),
//           onPressed: onToggle,
//         ),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//         counterText: '',
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 12,
//         ),
//       ),
//       enabled: enabled,
//     );
//   }

//   Widget _buildSubmitButton({
//     required VoidCallback onPressed,
//     required String label,
//     required bool isProcessing,
//     required Color color,
//   }) {
//     return SizedBox(
//       width: double.infinity,
//       height: 50,
//       child: ElevatedButton(
//         onPressed: isProcessing ? null : onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           elevation: 2,
//         ),
//         child: isProcessing
//             ? const SizedBox(
//                 height: 22,
//                 width: 22,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   color: Colors.white,
//                 ),
//               )
//             : Text(
//                 label,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//       ),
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
