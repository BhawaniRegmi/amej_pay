// // lib/screens/kyc/kyc_form_screen.dart
// import 'dart:io';
// import 'package:apay/features/kyc_form/model/kyc_model.dart';
// import 'package:apay/service/kyc_service.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:provider/provider.dart';
// import 'package:fluttertoast/fluttertoast.dart';


// class KycFormScreen extends StatefulWidget {
//   const KycFormScreen({super.key});

//   @override
//   State<KycFormScreen> createState() => _KycFormScreenState();
// }

// class _KycFormScreenState extends State<KycFormScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _kycService = KycService();
//   bool _isLoading = false;
//   bool _isSubmitting = false;

//   // Controllers
//   final _maritalStatusController = TextEditingController();
//   final _occupationController = TextEditingController();
//   final _documentNumberController = TextEditingController();

//   // Address controllers
//   final _permanentCountryController = TextEditingController(text: 'Nepal');
//   final _permanentProvinceController = TextEditingController();
//   final _permanentCityController = TextEditingController();
//   final _permanentWardController = TextEditingController();
//   final _permanentPostalCodeController = TextEditingController();
//   final _permanentStreetController = TextEditingController();

//   final _temporaryCountryController = TextEditingController();
//   final _temporaryProvinceController = TextEditingController();
//   final _temporaryCityController = TextEditingController();
//   final _temporaryWardController = TextEditingController();
//   final _temporaryPostalCodeController = TextEditingController();
//   final _temporaryStreetController = TextEditingController();

//   // Selection values
//   String _selectedMaritalStatus = 'single';
//   bool _noCriminalRecords = true;
//   bool _temporarySameAsPermanent = true;
//   KycDocumentType? _selectedDocumentType;
//   List<KycDocumentType> _documentTypes = [];

//   // File variables
//   File? _selfieFile;
//   File? _frontImageFile;
//   File? _backImageFile;

//   // KYC status
//   UserKyc? _currentKyc;
//   String _kycStatus = 'not_submitted';

//   @override
//   void initState() {
//     super.initState();
//     _loadKycData();
//     _loadDocumentTypes();
//   }

//   Future<void> _loadKycData() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await _kycService.getKycStatus();
//       if (response.statusCode == 200) {
//         final data = response.data;
//         if (data != null) {
//           setState(() {
//             _currentKyc = UserKyc.fromJson(data['kyc'] ?? {});
//             _kycStatus = _currentKyc?.status ?? 'not_submitted';
//           });
//         }
//       }
//     } catch (e) {
//       print('Error loading KYC data: $e');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _loadDocumentTypes() async {
//     try {
//       final response = await _kycService.getDocumentTypes();
//       if (response.statusCode == 200 && response.data != null) {
//         final List<dynamic> types = response.data['document_types'] ?? [];
//         setState(() {
//           _documentTypes = types
//               .map((json) => KycDocumentType.fromJson(json))
//               .where((type) => type.isActive)
//               .toList();
//           if (_documentTypes.isNotEmpty) {
//             _selectedDocumentType = _documentTypes.first;
//           }
//         });
//       }
//     } catch (e) {
//       print('Error loading document types: $e');
//     }
//   }

//   Future<void> _pickImage(ImageSource source, String type) async {
//     try {
//       final picker = ImagePicker();
//       final pickedFile = await picker.pickImage(
//         source: source,
//         maxWidth: 1024,
//         maxHeight: 1024,
//         imageQuality: 80,
//       );

//       if (pickedFile != null) {
//         setState(() {
//           final file = File(pickedFile.path);
//           switch (type) {
//             case 'selfie':
//               _selfieFile = file;
//               break;
//             case 'front':
//               _frontImageFile = file;
//               break;
//             case 'back':
//               _backImageFile = file;
//               break;
//           }
//         });
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: 'Error picking image: $e');
//     }
//   }

//   Future<void> _submitKyc() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     if (_selfieFile == null) {
//       Fluttertoast.showToast(msg: 'Please upload a selfie');
//       return;
//     }

//     if (_frontImageFile == null) {
//       Fluttertoast.showToast(msg: 'Please upload the front image of your document');
//       return;
//     }

//     if (_selectedDocumentType != null && _selectedDocumentType!.requiresBack && _backImageFile == null) {
//       Fluttertoast.showToast(msg: 'This document type requires a back image');
//       return;
//     }

//     if (!_noCriminalRecords) {
//       Fluttertoast.showToast(msg: 'You must declare no criminal records');
//       return;
//     }

//     setState(() => _isSubmitting = true);

//     try {
//       final response = await _kycService.submitKyc(
//         maritalStatus: _selectedMaritalStatus,
//         noCriminalRecords: _noCriminalRecords,
//         occupation: _occupationController.text.trim(),
//         permanentCountry: _permanentCountryController.text.trim(),
//         permanentProvince: _permanentProvinceController.text.trim(),
//         permanentCity: _permanentCityController.text.trim(),
//         permanentWard: _permanentWardController.text.trim(),
//         permanentPostalCode: _permanentPostalCodeController.text.trim(),
//         permanentStreet: _permanentStreetController.text.trim(),
//         temporarySameAsPermanent: _temporarySameAsPermanent,
//         temporaryCountry: _temporarySameAsPermanent ? null : _temporaryCountryController.text.trim(),
//         temporaryProvince: _temporarySameAsPermanent ? null : _temporaryProvinceController.text.trim(),
//         temporaryCity: _temporarySameAsPermanent ? null : _temporaryCityController.text.trim(),
//         temporaryWard: _temporarySameAsPermanent ? null : _temporaryWardController.text.trim(),
//         temporaryPostalCode: _temporarySameAsPermanent ? null : _temporaryPostalCodeController.text.trim(),
//         temporaryStreet: _temporarySameAsPermanent ? null : _temporaryStreetController.text.trim(),
//         selfieFile: _selfieFile!,
//         documentType: _selectedDocumentType?.code ?? 'citizenship',
//         documentNumber: _documentNumberController.text.trim(),
//         frontImage: _frontImageFile!,
//         backImage: _selectedDocumentType?.requiresBack == true ? _backImageFile : null,
//       );

//       if (response.statusCode == 201) {
//         Fluttertoast.showToast(
//           msg: 'KYC submitted successfully!',
//           backgroundColor: Colors.green,
//         );
//         Navigator.pop(context, true);
//       } else {
//         Fluttertoast.showToast(msg: 'Failed to submit KYC');
//       }
//     } catch (e) {
//       String errorMessage = 'Error submitting KYC: $e';
//       if (e is DioException && e.response != null) {
//         final data = e.response?.data;
//         if (data != null && data['error'] != null) {
//           errorMessage = data['error'];
//         } else if (data != null && data['message'] != null) {
//           errorMessage = data['message'];
//         }
//       }
//       Fluttertoast.showToast(msg: errorMessage);
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }

//     // Show status if already submitted
//     if (_kycStatus == 'pending') {
//       return _buildStatusScreen(
//         title: 'KYC Under Review',
//         message: 'Your KYC application is being reviewed by our team. You will be notified once it\'s verified.',
//         icon: Icons.pending_outlined,
//         color: Colors.orange,
//       );
//     }

//     if (_kycStatus == 'verified') {
//       return _buildStatusScreen(
//         title: 'KYC Verified',
//         message: 'Your identity has been successfully verified. You now have full access to all features.',
//         icon: Icons.verified,
//         color: Colors.green,
//       );
//     }

//     if (_kycStatus == 'rejected') {
//       return _buildStatusScreen(
//         title: 'KYC Rejected',
//         message: 'Your KYC application was rejected. Please resubmit with correct information.\n\nRemarks: ${_currentKyc?.remarks ?? ''}',
//         icon: Icons.error_outline,
//         color: Colors.red,
//         showResubmitButton: true,
//       );
//     }

//     // Show form for new submission or resubmission
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('KYC Verification'),
//         backgroundColor: Colors.blue.shade700,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Personal Information Section
//               _buildSectionTitle('Personal Information'),
//               const SizedBox(height: 16),

//               // Marital Status
//               DropdownButtonFormField<String>(
//                 value: _selectedMaritalStatus,
//                 decoration: const InputDecoration(
//                   labelText: 'Marital Status',
//                   border: OutlineInputBorder(),
//                 ),
//                 items: const [
//                   DropdownMenuItem(value: 'single', child: Text('Single')),
//                   DropdownMenuItem(value: 'married', child: Text('Married')),
//                   DropdownMenuItem(value: 'divorced', child: Text('Divorced')),
//                   DropdownMenuItem(value: 'widowed', child: Text('Widowed')),
//                   DropdownMenuItem(value: 'other', child: Text('Other')),
//                 ],
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedMaritalStatus = value!;
//                   });
//                 },
//                 validator: (value) => value == null ? 'Please select marital status' : null,
//               ),
//               const SizedBox(height: 16),

//               // Occupation
//               TextFormField(
//                 controller: _occupationController,
//                 decoration: const InputDecoration(
//                   labelText: 'Occupation',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) =>
//                     value!.isEmpty ? 'Please enter your occupation' : null,
//               ),
//               const SizedBox(height: 16),

//               // Criminal Records Checkbox
//               CheckboxListTile(
//                 title: const Text('I declare that I have no criminal records'),
//                 value: _noCriminalRecords,
//                 onChanged: (value) {
//                   setState(() {
//                     _noCriminalRecords = value!;
//                   });
//                 },
//                 controlAffinity: ListTileControlAffinity.leading,
//                 activeColor: Colors.blue,
//               ),
//               const SizedBox(height: 24),

//               // Address Section
//               _buildSectionTitle('Permanent Address'),
//               const SizedBox(height: 16),

//               TextFormField(
//                 controller: _permanentCountryController,
//                 decoration: const InputDecoration(
//                   labelText: 'Country',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) =>
//                     value!.isEmpty ? 'Please enter country' : null,
//               ),
//               const SizedBox(height: 16),

//               TextFormField(
//                 controller: _permanentProvinceController,
//                 decoration: const InputDecoration(
//                   labelText: 'Province',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) =>
//                     value!.isEmpty ? 'Please enter province' : null,
//               ),
//               const SizedBox(height: 16),

//               TextFormField(
//                 controller: _permanentCityController,
//                 decoration: const InputDecoration(
//                   labelText: 'City',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) =>
//                     value!.isEmpty ? 'Please enter city' : null,
//               ),
//               const SizedBox(height: 16),

//               Row(
//                 children: [
//                   Expanded(
//                     child: TextFormField(
//                       controller: _permanentWardController,
//                       decoration: const InputDecoration(
//                         labelText: 'Ward',
//                         border: OutlineInputBorder(),
//                       ),
//                       keyboardType: TextInputType.number,
//                       validator: (value) =>
//                           value!.isEmpty ? 'Enter ward' : null,
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: TextFormField(
//                       controller: _permanentPostalCodeController,
//                       decoration: const InputDecoration(
//                         labelText: 'Postal Code',
//                         border: OutlineInputBorder(),
//                       ),
//                       keyboardType: TextInputType.number,
//                       validator: (value) =>
//                           value!.isEmpty ? 'Enter postal code' : null,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),

//               TextFormField(
//                 controller: _permanentStreetController,
//                 decoration: const InputDecoration(
//                   labelText: 'Street',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) =>
//                     value!.isEmpty ? 'Please enter street' : null,
//               ),
//               const SizedBox(height: 24),

//               // Temporary Address
//               CheckboxListTile(
//                 title: const Text('Same as permanent address'),
//                 value: _temporarySameAsPermanent,
//                 onChanged: (value) {
//                   setState(() {
//                     _temporarySameAsPermanent = value!;
//                     if (_temporarySameAsPermanent) {
//                       // Copy permanent address to temporary
//                       _temporaryCountryController.text =
//                           _permanentCountryController.text;
//                       _temporaryProvinceController.text =
//                           _permanentProvinceController.text;
//                       _temporaryCityController.text =
//                           _permanentCityController.text;
//                       _temporaryWardController.text =
//                           _permanentWardController.text;
//                       _temporaryPostalCodeController.text =
//                           _permanentPostalCodeController.text;
//                       _temporaryStreetController.text =
//                           _permanentStreetController.text;
//                     }
//                   });
//                 },
//                 controlAffinity: ListTileControlAffinity.leading,
//                 activeColor: Colors.blue,
//               ),

//               if (!_temporarySameAsPermanent) ...[
//                 const SizedBox(height: 16),
//                 _buildSectionTitle('Temporary Address'),
//                 const SizedBox(height: 16),

//                 TextFormField(
//                   controller: _temporaryCountryController,
//                   decoration: const InputDecoration(
//                     labelText: 'Country',
//                     border: OutlineInputBorder(),
//                   ),
//                   validator: (value) {
//                     if (!_temporarySameAsPermanent && value!.isEmpty) {
//                       return 'Please enter country';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 16),

//                 TextFormField(
//                   controller: _temporaryProvinceController,
//                   decoration: const InputDecoration(
//                     labelText: 'Province',
//                     border: OutlineInputBorder(),
//                   ),
//                   validator: (value) {
//                     if (!_temporarySameAsPermanent && value!.isEmpty) {
//                       return 'Please enter province';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 16),

//                 TextFormField(
//                   controller: _temporaryCityController,
//                   decoration: const InputDecoration(
//                     labelText: 'City',
//                     border: OutlineInputBorder(),
//                   ),
//                   validator: (value) {
//                     if (!_temporarySameAsPermanent && value!.isEmpty) {
//                       return 'Please enter city';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 16),

//                 Row(
//                   children: [
//                     Expanded(
//                       child: TextFormField(
//                         controller: _temporaryWardController,
//                         decoration: const InputDecoration(
//                           labelText: 'Ward',
//                           border: OutlineInputBorder(),
//                         ),
//                         keyboardType: TextInputType.number,
//                         validator: (value) {
//                           if (!_temporarySameAsPermanent && value!.isEmpty) {
//                             return 'Enter ward';
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: TextFormField(
//                         controller: _temporaryPostalCodeController,
//                         decoration: const InputDecoration(
//                           labelText: 'Postal Code',
//                           border: OutlineInputBorder(),
//                         ),
//                         keyboardType: TextInputType.number,
//                         validator: (value) {
//                           if (!_temporarySameAsPermanent && value!.isEmpty) {
//                             return 'Enter postal code';
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),

//                 TextFormField(
//                   controller: _temporaryStreetController,
//                   decoration: const InputDecoration(
//                     labelText: 'Street',
//                     border: OutlineInputBorder(),
//                   ),
//                   validator: (value) {
//                     if (!_temporarySameAsPermanent && value!.isEmpty) {
//                       return 'Please enter street';
//                     }
//                     return null;
//                   },
//                 ),
//               ],
//               const SizedBox(height: 24),

//               // Selfie Upload
//               _buildSectionTitle('Selfie'),
//               const SizedBox(height: 8),
//               _buildImagePickerButton(
//                 label: 'Upload Selfie',
//                 file: _selfieFile,
//                 onTap: () => _showImageSourceDialog('selfie'),
//               ),
//               const SizedBox(height: 24),

//               // Document Section
//               _buildSectionTitle('Document'),
//               const SizedBox(height: 16),

//               // Document Type Dropdown
//               DropdownButtonFormField<KycDocumentType>(
//                 value: _selectedDocumentType,
//                 decoration: const InputDecoration(
//                   labelText: 'Document Type',
//                   border: OutlineInputBorder(),
//                 ),
//                 items: _documentTypes.map((type) {
//                   return DropdownMenuItem(
//                     value: type,
//                     child: Text(type.name),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedDocumentType = value;
//                     // Clear back image if not required
//                     if (value != null && !value.requiresBack) {
//                       _backImageFile = null;
//                     }
//                   });
//                 },
//                 validator: (value) =>
//                     value == null ? 'Please select document type' : null,
//               ),
//               const SizedBox(height: 16),

//               // Document Number
//               TextFormField(
//                 controller: _documentNumberController,
//                 decoration: const InputDecoration(
//                   labelText: 'Document Number',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (value) =>
//                     value!.isEmpty ? 'Please enter document number' : null,
//               ),
//               const SizedBox(height: 16),

//               // Front Image
//               _buildImagePickerButton(
//                 label: 'Front Image',
//                 file: _frontImageFile,
//                 onTap: () => _showImageSourceDialog('front'),
//                 required: true,
//               ),
//               const SizedBox(height: 16),

//               // Back Image (if required)
//               if (_selectedDocumentType?.requiresBack == true) ...[
//                 _buildImagePickerButton(
//                   label: 'Back Image',
//                   file: _backImageFile,
//                   onTap: () => _showImageSourceDialog('back'),
//                   required: true,
//                 ),
//                 const SizedBox(height: 16),
//               ],

//               const SizedBox(height: 32),

//               // Submit Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: _isSubmitting ? null : _submitKyc,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade700,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     elevation: 2,
//                   ),
//                   child: _isSubmitting
//                       ? const SizedBox(
//                           height: 24,
//                           width: 24,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                           ),
//                         )
//                       : const Text(
//                           'Submit KYC',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Text(
//       title,
//       style: const TextStyle(
//         fontSize: 18,
//         fontWeight: FontWeight.bold,
//         color: Colors.blue,
//       ),
//     );
//   }

//   Widget _buildImagePickerButton({
//     required String label,
//     required File? file,
//     required VoidCallback onTap,
//     bool required = false,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.grey.shade300),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Row(
//           children: [
//             Icon(
//               file != null ? Icons.check_circle : Icons.cloud_upload,
//               color: file != null ? Colors.green : Colors.grey.shade600,
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     label,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   if (required)
//                     const Text(
//                       '* Required',
//                       style: TextStyle(
//                         color: Colors.red,
//                         fontSize: 12,
//                       ),
//                     ),
//                   if (file != null)
//                     Text(
//                       file.path.split('/').last,
//                       style: const TextStyle(
//                         color: Colors.green,
//                         fontSize: 12,
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//             if (file != null)
//               IconButton(
//                 icon: const Icon(Icons.close, size: 20),
//                 onPressed: () {
//                   setState(() {
//                     if (label.contains('Selfie')) _selfieFile = null;
//                     else if (label.contains('Front')) _frontImageFile = null;
//                     else if (label.contains('Back')) _backImageFile = null;
//                   });
//                 },
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showImageSourceDialog(String type) {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) => SafeArea(
//         child: Wrap(
//           children: [
//             ListTile(
//               leading: const Icon(Icons.photo_library),
//               title: const Text('Gallery'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickImage(ImageSource.gallery, type);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.photo_camera),
//               title: const Text('Camera'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickImage(ImageSource.camera, type);
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusScreen({
//     required String title,
//     required String message,
//     required IconData icon,
//     required Color color,
//     bool showResubmitButton = false,
//   }) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('KYC Status'),
//         backgroundColor: color,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 icon,
//                 size: 80,
//                 color: color,
//               ),
//               const SizedBox(height: 24),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 message,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   color: Colors.grey,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               if (showResubmitButton) ...[
//                 const SizedBox(height: 32),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       setState(() {
//                         _kycStatus = 'not_submitted';
//                       });
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue.shade700,
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: const Text(
//                       'Resubmit KYC',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _maritalStatusController.dispose();
//     _occupationController.dispose();
//     _documentNumberController.dispose();
//     _permanentCountryController.dispose();
//     _permanentProvinceController.dispose();
//     _permanentCityController.dispose();
//     _permanentWardController.dispose();
//     _permanentPostalCodeController.dispose();
//     _permanentStreetController.dispose();
//     _temporaryCountryController.dispose();
//     _temporaryProvinceController.dispose();
//     _temporaryCityController.dispose();
//     _temporaryWardController.dispose();
//     _temporaryPostalCodeController.dispose();
//     _temporaryStreetController.dispose();
//     super.dispose();
//   }
// }






// // lib/screens/kyc/kyc_form_screen.dart
// import 'dart:io';
// import 'package:apay/features/kyc_form/model/kyc_model.dart';
// import 'package:apay/service/api_service.dart';
// import 'package:apay/service/shared_preference.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:mime/mime.dart';
// import 'package:http_parser/http_parser.dart';


// class KycFormScreen extends StatefulWidget {
//   const KycFormScreen({super.key});

//   @override
//   State<KycFormScreen> createState() => _KycFormScreenState();
// }

// class _KycFormScreenState extends State<KycFormScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _apiService = ApiService();
//   final _prefsService = PreferencesService();
//   bool _isLoading = true;
//   bool _isSubmitting = false;

//   // Controllers
//   final _occupationController = TextEditingController();
//   final _documentNumberController = TextEditingController();

//   // Address controllers
//   final _permanentCountryController = TextEditingController(text: 'Nepal');
//   final _permanentProvinceController = TextEditingController();
//   final _permanentCityController = TextEditingController();
//   final _permanentWardController = TextEditingController();
//   final _permanentPostalCodeController = TextEditingController();
//   final _permanentStreetController = TextEditingController();

//   final _temporaryCountryController = TextEditingController();
//   final _temporaryProvinceController = TextEditingController();
//   final _temporaryCityController = TextEditingController();
//   final _temporaryWardController = TextEditingController();
//   final _temporaryPostalCodeController = TextEditingController();
//   final _temporaryStreetController = TextEditingController();

//   // Selection values
//   String? _selectedGender;
//   String _selectedMaritalStatus = 'single';
//   String _noCriminalRecords = 'yes'; // 'yes' or 'no'
//   bool _temporarySameAsPermanent = true;
//   KycDocumentType? _selectedDocumentType;
//   List<KycDocumentType> _documentTypes = [];

//   // File variables
//   File? _selfieFile;
//   File? _frontImageFile;
//   File? _backImageFile;

//   // KYC status
//   UserKyc? _currentKyc;
//   String _kycStatus = 'not_submitted';

//   // Profile data
//   Map<String, dynamic>? _profileData;
//   String _userFullName = '';

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//     try {
//       await Future.wait([
//         _loadProfile(),
//         _loadKycData(),
//         _loadDocumentTypes(),
//       ]);
//     } catch (e) {
//       print('Error loading data: $e');
//       Fluttertoast.showToast(msg: 'Error loading data: $e');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _loadProfile() async {
//     try {
//       final response = await _apiService.getProfile();
//       if (response['author'] != null) {
//         setState(() {
//           _profileData = response['author'];
//           final author = _profileData!;
//           _userFullName = author['full_name'] ?? '';
          
//           // Auto-fill address from profile if available
//           if (author['useraddress'] != null && author['useraddress'].isNotEmpty) {
//             final address = author['useraddress'][0];
//             _permanentCountryController.text = address['country'] ?? 'Nepal';
//             _permanentProvinceController.text = address['province'] ?? '';
//             _permanentCityController.text = address['city'] ?? '';
//             _permanentWardController.text = address['ward']?.toString() ?? '';
//             _permanentPostalCodeController.text = address['postal_code']?.toString() ?? '';
//             _permanentStreetController.text = address['street'] ?? '';
//           }
//         });
//       }
//     } catch (e) {
//       print('Error loading profile: $e');
//     }
//   }

//   Future<void> _loadKycData() async {
//     try {
//       final response = await _apiService.getProfile();
//       if (response['author'] != null) {
//         final author = response['author'];
//         setState(() {
//           _kycStatus = author['kyc_status'] ?? 'not_submitted';
//           if (author['is_kyc_verified'] == true) {
//             _kycStatus = 'verified';
//           }
//         });
//       }
//     } catch (e) {
//       print('Error loading KYC data: $e');
//     }
//   }

//   Future<void> _loadDocumentTypes() async {
//     try {
//       // Using a separate service or adding to ApiService
//       final token = await _prefsService.getAuthToken();
//       if (token == null) return;

//       final dio = Dio();
//       final response = await dio.get(
//         '${ApiService.baseUrl}/kyc/document-types',
//         options: Options(
//           headers: {'Authorization': 'Bearer $token'},
//         ),
//       );

//       if (response.statusCode == 200 && response.data != null) {
//         final List<dynamic> types = response.data['document_types'] ?? [];
//         setState(() {
//           _documentTypes = types
//               .map((json) => KycDocumentType.fromJson(json))
//               .where((type) => type.isActive)
//               .toList();
//           if (_documentTypes.isNotEmpty) {
//             _selectedDocumentType = _documentTypes.first;
//           }
//         });
//       }
//     } catch (e) {
//       print('Error loading document types: $e');
//       // Fallback to default types
//       setState(() {
//         _documentTypes = [
//           KycDocumentType(code: 'citizenship', name: 'Citizenship', requiresBack: true, isActive: true, order: 1),
//           KycDocumentType(code: 'passport', name: 'Passport', requiresBack: false, isActive: true, order: 2),
//           KycDocumentType(code: 'national_id', name: 'National ID', requiresBack: true, isActive: true, order: 3),
//           KycDocumentType(code: 'driving_license', name: 'Driving License', requiresBack: true, isActive: true, order: 4),
//         ];
//         _selectedDocumentType = _documentTypes.first;
//       });
//     }
//   }

//   Future<void> _pickImage(ImageSource source, String type) async {
//     try {
//       final picker = ImagePicker();
//       final pickedFile = await picker.pickImage(
//         source: source,
//         maxWidth: 1024,
//         maxHeight: 1024,
//         imageQuality: 80,
//       );

//       if (pickedFile != null) {
//         setState(() {
//           final file = File(pickedFile.path);
//           switch (type) {
//             case 'selfie':
//               _selfieFile = file;
//               break;
//             case 'front':
//               _frontImageFile = file;
//               break;
//             case 'back':
//               _backImageFile = file;
//               break;
//           }
//         });
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: 'Error picking image: $e');
//     }
//   }

// Future<void> _submitKyc() async {
//   print('🚀 [KYC] Starting KYC submission...');
//   print('📋 [KYC] Form validation check...');
  
//   if (!_formKey.currentState!.validate()) {
//     print('❌ [KYC] Form validation failed');
//     return;
//   }
//   print('✅ [KYC] Form validation passed');

//   if (_selfieFile == null) {
//     print('❌ [KYC] Selfie file is null');
//     Fluttertoast.showToast(msg: 'Please upload a selfie');
//     return;
//   }
//   print('✅ [KYC] Selfie file: ${_selfieFile!.path}');

//   if (_frontImageFile == null) {
//     print('❌ [KYC] Front image file is null');
//     Fluttertoast.showToast(msg: 'Please upload the front image of your document');
//     return;
//   }
//   print('✅ [KYC] Front image file: ${_frontImageFile!.path}');

//   if (_selectedDocumentType != null && _selectedDocumentType!.requiresBack && _backImageFile == null) {
//     print('❌ [KYC] Back image required but null');
//     Fluttertoast.showToast(msg: 'This document type requires a back image');
//     return;
//   }
//   print('✅ [KYC] Back image file: ${_backImageFile?.path ?? 'Not required'}');

//   if (_noCriminalRecords == 'no') {
//     print('❌ [KYC] Criminal records declaration is "no"');
//     Fluttertoast.showToast(msg: 'You must declare no criminal records');
//     return;
//   }
//   print('✅ [KYC] Criminal records declaration: $_noCriminalRecords');

//   setState(() => _isSubmitting = true);

//   try {
//     print('🔑 [KYC] Getting auth token...');
//     final token = await _prefsService.getAuthToken();
//     if (token == null) {
//       print('❌ [KYC] Auth token is null');
//       Fluttertoast.showToast(msg: 'Please login again');
//       return;
//     }
//     print('✅ [KYC] Auth token retrieved (length: ${token.length})');

//     print('🌐 [KYC] Creating Dio instance...');
//     final dio = Dio();
    
//     // Create FormData using fromMap for cleaner code
//     final Map<String, dynamic> dataMap = {};
    
//     // Add all text fields
//     dataMap['marital_status'] = _selectedMaritalStatus;
//     dataMap['no_criminal_records'] = 'true';
//     dataMap['occupation'] = _occupationController.text.trim();
//     dataMap['permanent_country'] = _permanentCountryController.text.trim();
//     dataMap['permanent_province'] = _permanentProvinceController.text.trim();
//     dataMap['permanent_city'] = _permanentCityController.text.trim();
//     dataMap['permanent_ward'] = _permanentWardController.text.trim();
//     dataMap['permanent_postal_code'] = _permanentPostalCodeController.text.trim();
//     dataMap['permanent_street'] = _permanentStreetController.text.trim();
//     dataMap['temporary_same_as_permanent'] = _temporarySameAsPermanent.toString();
//     dataMap['document_type'] = _selectedDocumentType?.code ?? 'citizenship';
//     dataMap['document_number'] = _documentNumberController.text.trim();

//     // Add temporary address fields if not same as permanent
//     if (!_temporarySameAsPermanent) {
//       if (_temporaryCountryController.text.trim().isNotEmpty) {
//         dataMap['temporary_country'] = _temporaryCountryController.text.trim();
//       }
//       if (_temporaryProvinceController.text.trim().isNotEmpty) {
//         dataMap['temporary_province'] = _temporaryProvinceController.text.trim();
//       }
//       if (_temporaryCityController.text.trim().isNotEmpty) {
//         dataMap['temporary_city'] = _temporaryCityController.text.trim();
//       }
//       if (_temporaryWardController.text.trim().isNotEmpty) {
//         dataMap['temporary_ward'] = _temporaryWardController.text.trim();
//       }
//       if (_temporaryPostalCodeController.text.trim().isNotEmpty) {
//         dataMap['temporary_postal_code'] = _temporaryPostalCodeController.text.trim();
//       }
//       if (_temporaryStreetController.text.trim().isNotEmpty) {
//         dataMap['temporary_street'] = _temporaryStreetController.text.trim();
//       }
//     }

//     // Add files to dataMap
//     print('📁 [KYC] Adding files to form data...');
    
//     // Selfie
//     print('  - selfie: ${_selfieFile!.path}');
//     final selfieMimeType = _getMimeType(_selfieFile!.path);
//     print('    MIME type: $selfieMimeType');
//     dataMap['selfie'] = await MultipartFile.fromFile(
//       _selfieFile!.path,
//       filename: _selfieFile!.path.split('/').last,
//       contentType: MediaType.parse(selfieMimeType),
//     );
//     print('  ✅ Selfie added successfully');

//     // Front Image
//     print('  - front_image: ${_frontImageFile!.path}');
//     final frontMimeType = _getMimeType(_frontImageFile!.path);
//     print('    MIME type: $frontMimeType');
//     dataMap['front_image'] = await MultipartFile.fromFile(
//       _frontImageFile!.path,
//       filename: _frontImageFile!.path.split('/').last,
//       contentType: MediaType.parse(frontMimeType),
//     );
//     print('  ✅ Front image added successfully');

//     // Add back image if provided
//     if (_backImageFile != null) {
//       print('  - back_image: ${_backImageFile!.path}');
//       final backMimeType = _getMimeType(_backImageFile!.path);
//       print('    MIME type: $backMimeType');
//       dataMap['back_image'] = await MultipartFile.fromFile(
//         _backImageFile!.path,
//         filename: _backImageFile!.path.split('/').last,
//         contentType: MediaType.parse(backMimeType),
//       );
//       print('  ✅ Back image added successfully');
//     }

//     // Create FormData from map
//     final formData = FormData.fromMap(dataMap);
    
//     print('📊 [KYC] FormData fields count: ${formData.fields.length}');
//     print('📊 [KYC] FormData files count: ${formData.files.length}');
    
//     // Print all fields for debugging
//     print('📝 [KYC] All form fields:');
//     for (var field in formData.fields) {
//       print('  - ${field.key}: ${field.value}');
//     }
    
//     print('📁 [KYC] All form files:');
//     for (var file in formData.files) {
//       print('  - ${file.key}: ${file.value.filename} (${file.value.contentType})');
//     }

//     print('🚀 [KYC] Sending POST request to ${ApiService.baseUrl}/v1/kyc');
    
//     final response = await dio.post(
//       '${ApiService.baseUrl}/kyc',
//       data: formData,
//       options: Options(
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Content-Type': 'multipart/form-data',
//         },
//         validateStatus: (status) => status != null && status < 500,
//       ),
//     );

//     print('📥 [KYC] Response received - Status Code: ${response.statusCode}');
//     print('📦 [KYC] Response Data: ${response.data}');

//     if (response.statusCode == 201) {
//       print('✅ [KYC] KYC submitted successfully!');
//       Fluttertoast.showToast(
//         msg: 'KYC submitted successfully!',
//         backgroundColor: Colors.green,
//         textColor: Colors.white,
//       );
//       if (mounted) {
//         Navigator.pop(context, true);
//       }
//     } else {
//       print('⚠️ [KYC] Unexpected status code: ${response.statusCode}');
//       String errorMsg = 'Failed to submit KYC';
//       if (response.data != null && response.data is Map) {
//         errorMsg = response.data['message'] ?? response.data['error'] ?? errorMsg;
//       }
//       Fluttertoast.showToast(msg: errorMsg);
//     }
    
//   } catch (e, stackTrace) {
//     print('❌ [KYC] Error occurred: $e');
//     print('📚 [KYC] Stack trace: $stackTrace');
    
//     // Check if it's a type error
//     if (e is TypeError) {
//       print('🔴 [KYC] TypeError details:');
//       print('  - Error: ${e.toString()}');
      
//       // Print all field values with their types to debug
//       print('🔍 [KYC] Checking field types:');
//       print('  - marital_status: ${_selectedMaritalStatus.runtimeType} - "$_selectedMaritalStatus"');
//       print('  - occupation: ${_occupationController.text.runtimeType} - "${_occupationController.text}"');
//       print('  - permanent_ward: ${_permanentWardController.text.runtimeType} - "${_permanentWardController.text}"');
//       print('  - permanent_postal_code: ${_permanentPostalCodeController.text.runtimeType} - "${_permanentPostalCodeController.text}"');
//       print('  - document_number: ${_documentNumberController.text.runtimeType} - "${_documentNumberController.text}"');
      
//       if (!_temporarySameAsPermanent) {
//         print('  - temporary_ward: ${_temporaryWardController.text.runtimeType} - "${_temporaryWardController.text}"');
//         print('  - temporary_postal_code: ${_temporaryPostalCodeController.text.runtimeType} - "${_temporaryPostalCodeController.text}"');
//       }
      
//       // Check file paths
//       print('🔍 [KYC] File paths:');
//       print('  - selfie: ${_selfieFile?.path ?? "null"}');
//       print('  - front_image: ${_frontImageFile?.path ?? "null"}');
//       print('  - back_image: ${_backImageFile?.path ?? "null"}');
//     }
    
//     String errorMessage = 'Error submitting KYC';
//     if (e is DioException) {
//       print('🔴 [KYC] DioException details:');
//       print('  - Type: ${e.type}');
//       print('  - Message: ${e.message}');
      
//       if (e.response != null) {
//         print('  - Status Code: ${e.response?.statusCode}');
//         print('  - Response Data: ${e.response?.data}');
        
//         final data = e.response?.data;
//         if (data != null) {
//           if (data is Map) {
//             errorMessage = data['message'] ?? data['error'] ?? data['detail'] ?? errorMessage;
//           } else if (data is String) {
//             errorMessage = data;
//           }
//         }
//       }
//     } else if (e is TypeError) {
//       // Try to parse the error message to give more specific feedback
//       final errorStr = e.toString();
//       if (errorStr.contains('permanent_ward') || errorStr.contains('temporary_ward')) {
//         errorMessage = 'Ward must be a valid number';
//       } else if (errorStr.contains('permanent_postal_code') || errorStr.contains('temporary_postal_code')) {
//         errorMessage = 'Postal code must be a valid number';
//       } else if (errorStr.contains('document_number')) {
//         errorMessage = 'Document number must be a valid value';
//       } else {
//         errorMessage = 'Data type error: Please check all fields';
//       }
//     } else {
//       errorMessage = e.toString();
//     }
    
//     Fluttertoast.showToast(msg: errorMessage);
//   } finally {
//     if (mounted) {
//       setState(() => _isSubmitting = false);
//     }
//     print('🏁 [KYC] Submission process completed');
//   }
// }

// // Helper method to get MIME type
// String _getMimeType(String filePath) {
//   print('🔍 [MIME] Getting MIME type for: $filePath');
//   final extension = filePath.split('.').last.toLowerCase();
//   print('🔍 [MIME] Extension: $extension');
  
//   String mimeType;
//   switch (extension) {
//     case 'jpg':
//     case 'jpeg':
//       mimeType = 'image/jpeg';
//       break;
//     case 'png':
//       mimeType = 'image/png';
//       break;
//     case 'gif':
//       mimeType = 'image/gif';
//       break;
//     case 'webp':
//       mimeType = 'image/webp';
//       break;
//     default:
//       mimeType = 'image/jpeg';
//       break;
//   }
//   print('🔍 [MIME] MIME type: $mimeType');
//   return mimeType;
// }

//   void _showImageSourceDialog(String type) {
//     showModalBottomSheet(
//       context: context,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) => SafeArea(
//         child: Wrap(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(16),
//               width: double.infinity,
//               child: const Text(
//                 'Choose Image Source',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//             ),
//             const Divider(height: 0),
//             ListTile(
//               leading: const Icon(Icons.photo_library, color: Colors.blue),
//               title: const Text('Gallery'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickImage(ImageSource.gallery, type);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.photo_camera, color: Colors.blue),
//               title: const Text('Camera'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickImage(ImageSource.camera, type);
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('KYC Verification'),
//           backgroundColor: Colors.blue.shade700,
//           foregroundColor: Colors.white,
//         ),
//         body: const Center(child: CircularProgressIndicator()),
//       );
//     }

//     if (_kycStatus == 'pending') {
//       return _buildStatusScreen(
//         title: 'KYC Under Review',
//         message: 'Your KYC application is being reviewed by our team.\nYou will be notified once it\'s verified.',
//         icon: Icons.pending_outlined,
//         color: Colors.orange,
//       );
//     }

//     if (_kycStatus == 'verified') {
//       return _buildStatusScreen(
//         title: 'KYC Verified ✅',
//         message: 'Your identity has been successfully verified.\nYou now have full access to all features.',
//         icon: Icons.verified,
//         color: Colors.green,
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('KYC Verification'),
//         backgroundColor: Colors.blue.shade700,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         actions: [
//           if (_kycStatus == 'rejected')
//             IconButton(
//               icon: const Icon(Icons.refresh),
//               onPressed: () {
//                 setState(() => _kycStatus = 'not_submitted');
//               },
//               tooltip: 'Resubmit',
//             ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // User info card
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [Colors.blue.shade700, Colors.blue.shade500],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         CircleAvatar(
//                           radius: 30,
//                           backgroundColor: Colors.white,
//                           child: Text(
//                             _userFullName.isNotEmpty ? _userFullName[0].toUpperCase() : 'U',
//                             style: const TextStyle(
//                               fontSize: 24,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.blue,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 16),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 _userFullName,
//                                 style: const TextStyle(
//                                   fontSize: 20,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                               const Text(
//                                 'Complete your verification',
//                                 style: TextStyle(
//                                   color: Colors.white70,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     if (_kycStatus == 'rejected')
//                       Container(
//                         margin: const EdgeInsets.only(top: 12),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.red.shade100,
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: const Row(
//                           children: [
//                             Icon(Icons.error_outline, color: Colors.red),
//                             SizedBox(width: 8),
//                             Expanded(
//                               child: Text(
//                                 'Your previous KYC was rejected. Please resubmit with correct information.',
//                                 style: TextStyle(color: Colors.red),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // Personal Information Section
//               _buildSectionTitle('Personal Information', Icons.person),
//               const SizedBox(height: 16),

//               // Gender
//               DropdownButtonFormField<String>(
//                 value: _selectedGender,
//                 decoration: InputDecoration(
//                   labelText: 'Gender',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   prefixIcon: const Icon(Icons.person_outline),
//                 ),
//                 items: const [
//                   DropdownMenuItem(value: 'male', child: Text('Male')),
//                   DropdownMenuItem(value: 'female', child: Text('Female')),
//                   DropdownMenuItem(value: 'other', child: Text('Other')),
//                   DropdownMenuItem(value: 'prefer_not_to_say', child: Text('Prefer not to say')),
//                 ],
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedGender = value;
//                   });
//                 },
//                 validator: (value) => value == null ? 'Please select gender' : null,
//               ),
//               const SizedBox(height: 16),

//               // Marital Status
//               DropdownButtonFormField<String>(
//                 value: _selectedMaritalStatus,
//                 decoration: InputDecoration(
//                   labelText: 'Marital Status',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   prefixIcon: const Icon(Icons.family_restroom),
//                 ),
//                 items: const [
//                   DropdownMenuItem(value: 'single', child: Text('Single')),
//                   DropdownMenuItem(value: 'married', child: Text('Married')),
//                   DropdownMenuItem(value: 'divorced', child: Text('Divorced')),
//                   DropdownMenuItem(value: 'widowed', child: Text('Widowed')),
//                   DropdownMenuItem(value: 'other', child: Text('Other')),
//                 ],
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedMaritalStatus = value!;
//                   });
//                 },
//                 validator: (value) => value == null ? 'Please select marital status' : null,
//               ),
//               const SizedBox(height: 16),

//               // Occupation
//               TextFormField(
//                 controller: _occupationController,
//                 decoration: InputDecoration(
//                   labelText: 'Occupation',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   prefixIcon: const Icon(Icons.work_outline),
//                 ),
//                 validator: (value) => value!.isEmpty ? 'Please enter your occupation' : null,
//               ),
//               const SizedBox(height: 16),

//               // Criminal Records
//               _buildSectionTitle('Criminal Record Declaration', Icons.gavel),
//               const SizedBox(height: 8),
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   children: [
//                     const Expanded(
//                       child: Text(
//                         'Do you have any criminal records?',
//                         style: TextStyle(fontWeight: FontWeight.w500),
//                       ),
//                     ),
//                     Row(
//                       children: [
//                         _buildRadioOption('No', 'yes'),
//                         const SizedBox(width: 8),
//                         _buildRadioOption('Yes', 'no'),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               if (_noCriminalRecords == 'no')
//                 Padding(
//                   padding: const EdgeInsets.only(top: 8),
//                   child: Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.red.shade50,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: Colors.red.shade200),
//                     ),
//                     child: const Row(
//                       children: [
//                         Icon(Icons.warning, color: Colors.red),
//                         SizedBox(width: 8),
//                         Expanded(
//                           child: Text(
//                             'You must declare no criminal records to proceed.',
//                             style: TextStyle(color: Colors.red),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               const SizedBox(height: 24),

//               // Address Section
//               _buildSectionTitle('Permanent Address', Icons.home),
//               const SizedBox(height: 16),

//               _buildAddressForm(
//                 countryController: _permanentCountryController,
//                 provinceController: _permanentProvinceController,
//                 cityController: _permanentCityController,
//                 wardController: _permanentWardController,
//                 postalCodeController: _permanentPostalCodeController,
//                 streetController: _permanentStreetController,
//                 required: true,
//               ),
//               const SizedBox(height: 16),

//               // Temporary Address
//               Container(
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Column(
//                   children: [
//                     CheckboxListTile(
//                       title: const Text(
//                         'Same as permanent address',
//                         style: TextStyle(fontWeight: FontWeight.w500),
//                       ),
//                       value: _temporarySameAsPermanent,
//                       onChanged: (value) {
//                         setState(() {
//                           _temporarySameAsPermanent = value!;
//                           if (_temporarySameAsPermanent) {
//                             _temporaryCountryController.text = _permanentCountryController.text;
//                             _temporaryProvinceController.text = _permanentProvinceController.text;
//                             _temporaryCityController.text = _permanentCityController.text;
//                             _temporaryWardController.text = _permanentWardController.text;
//                             _temporaryPostalCodeController.text = _permanentPostalCodeController.text;
//                             _temporaryStreetController.text = _permanentStreetController.text;
//                           }
//                         });
//                       },
//                       controlAffinity: ListTileControlAffinity.leading,
//                       activeColor: Colors.blue,
//                     ),
//                     if (!_temporarySameAsPermanent) ...[
//                       const Divider(height: 0),
//                       Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: _buildAddressForm(
//                           countryController: _temporaryCountryController,
//                           provinceController: _temporaryProvinceController,
//                           cityController: _temporaryCityController,
//                           wardController: _temporaryWardController,
//                           postalCodeController: _temporaryPostalCodeController,
//                           streetController: _temporaryStreetController,
//                           required: !_temporarySameAsPermanent,
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // Selfie Upload
//               _buildSectionTitle('Selfie', Icons.camera_alt),
//               const SizedBox(height: 8),
//               _buildImageUploadCard(
//                 label: 'Upload Selfie',
//                 file: _selfieFile,
//                 onTap: () => _showImageSourceDialog('selfie'),
//                 required: true,
//               ),
//               const SizedBox(height: 24),

//               // Document Section
//               _buildSectionTitle('Identity Document', Icons.assignment),
//               const SizedBox(height: 16),

//               // Document Type Dropdown
//               Container(
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: DropdownButtonHideUnderline(
//                   child: DropdownButtonFormField<KycDocumentType>(
//                     value: _selectedDocumentType,
//                     decoration: InputDecoration(
//                       labelText: 'Document Type',
//                       border: InputBorder.none,
//                       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                       prefixIcon: const Icon(Icons.assignment_outlined),
//                     ),
//                     items: _documentTypes.map((type) {
//                       return DropdownMenuItem(
//                         value: type,
//                         child: Row(
//                           children: [
//                             Icon(
//                               type.requiresBack ? Icons.article : Icons.article_outlined,
//                               size: 18,
//                               color: Colors.blue,
//                             ),
//                             const SizedBox(width: 8),
//                             Text(type.name),
//                             if (type.requiresBack) ...[
//                               const SizedBox(width: 8),
//                               Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                                 decoration: BoxDecoration(
//                                   color: Colors.orange.shade100,
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                                 child: Text(
//                                   'Back required',
//                                   style: TextStyle(
//                                     fontSize: 10,
//                                     color: Colors.orange.shade800,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                       );
//                     }).toList(),
//                     onChanged: (value) {
//                       setState(() {
//                         _selectedDocumentType = value;
//                         if (value != null && !value.requiresBack) {
//                           _backImageFile = null;
//                         }
//                       });
//                     },
//                     validator: (value) => value == null ? 'Please select document type' : null,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Document Number
//               TextFormField(
//                 controller: _documentNumberController,
//                 decoration: InputDecoration(
//                   labelText: 'Document Number',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   prefixIcon: const Icon(Icons.numbers),
//                 ),
//                 validator: (value) => value!.isEmpty ? 'Please enter document number' : null,
//               ),
//               const SizedBox(height: 16),

//               // Front Image
//               _buildImageUploadCard(
//                 label: 'Front Image',
//                 file: _frontImageFile,
//                 onTap: () => _showImageSourceDialog('front'),
//                 required: true,
//               ),
//               const SizedBox(height: 16),

//               // Back Image (if required)
//               if (_selectedDocumentType?.requiresBack == true) ...[
//                 _buildImageUploadCard(
//                   label: 'Back Image',
//                   file: _backImageFile,
//                   onTap: () => _showImageSourceDialog('back'),
//                   required: true,
//                 ),
//                 const SizedBox(height: 16),
//               ],

//               const SizedBox(height: 32),

//               // Submit Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: _isSubmitting ? null : _submitKyc,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade700,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     elevation: 2,
//                   ),
//                   child: _isSubmitting
//                       ? const SizedBox(
//                           height: 24,
//                           width: 24,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                           ),
//                         )
//                       : Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(_kycStatus == 'rejected' ? Icons.refresh : Icons.send),
//                             const SizedBox(width: 8),
//                             Text(
//                               _kycStatus == 'rejected' ? 'Resubmit KYC' : 'Submit KYC',
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title, IconData icon) {
//     return Row(
//       children: [
//         Icon(icon, color: Colors.blue.shade700),
//         const SizedBox(width: 8),
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: Colors.blue.shade700,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildRadioOption(String label, String value) {
//     return Row(
//       children: [
//         Radio<String>(
//           value: value,
//           groupValue: _noCriminalRecords,
//           onChanged: (val) {
//             setState(() {
//               _noCriminalRecords = val!;
//             });
//           },
//           activeColor: Colors.blue,
//         ),
//         Text(label),
//       ],
//     );
//   }

//   Widget _buildAddressForm({
//     required TextEditingController countryController,
//     required TextEditingController provinceController,
//     required TextEditingController cityController,
//     required TextEditingController wardController,
//     required TextEditingController postalCodeController,
//     required TextEditingController streetController,
//     required bool required,
//   }) {
//     return Column(
//       children: [
//         TextFormField(
//           controller: countryController,
//           decoration: InputDecoration(
//             labelText: 'Country',
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             prefixIcon: const Icon(Icons.public),
//           ),
//           validator: (value) {
//             if (required && value!.isEmpty) return 'Please enter country';
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),
//         TextFormField(
//           controller: provinceController,
//           decoration: InputDecoration(
//             labelText: 'Province',
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             prefixIcon: const Icon(Icons.map),
//           ),
//           validator: (value) {
//             if (required && value!.isEmpty) return 'Please enter province';
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),
//         TextFormField(
//           controller: cityController,
//           decoration: InputDecoration(
//             labelText: 'City',
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             prefixIcon: const Icon(Icons.location_city),
//           ),
//           validator: (value) {
//             if (required && value!.isEmpty) return 'Please enter city';
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: TextFormField(
//                 controller: wardController,
//                 decoration: InputDecoration(
//                   labelText: 'Ward',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   prefixIcon: const Icon(Icons.numbers),
//                 ),
//                 keyboardType: TextInputType.number,
//                 validator: (value) {
//                   if (required && value!.isEmpty) return 'Enter ward';
//                   return null;
//                 },
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: TextFormField(
//                 controller: postalCodeController,
//                 decoration: InputDecoration(
//                   labelText: 'Postal Code',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   prefixIcon: const Icon(Icons.pin_drop),
//                 ),
//                 keyboardType: TextInputType.number,
//                 validator: (value) {
//                   if (required && value!.isEmpty) return 'Enter postal code';
//                   return null;
//                 },
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         TextFormField(
//           controller: streetController,
//           decoration: InputDecoration(
//             labelText: 'Street',
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             prefixIcon: const Icon(Icons.streetview),
//           ),
//           validator: (value) {
//             if (required && value!.isEmpty) return 'Please enter street';
//             return null;
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildImageUploadCard({
//     required String label,
//     required File? file,
//     required VoidCallback onTap,
//     bool required = false,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           border: Border.all(
//             color: file != null ? Colors.green : Colors.grey.shade300,
//             width: file != null ? 2 : 1,
//           ),
//           borderRadius: BorderRadius.circular(12),
//           color: file != null ? Colors.green.shade50 : Colors.grey.shade50,
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: file != null ? Colors.green : Colors.blue.shade100,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(
//                 file != null ? Icons.check_circle : Icons.cloud_upload,
//                 color: file != null ? Colors.green : Colors.blue.shade700,
//               ),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Text(
//                         label,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w500,
//                           fontSize: 16,
//                         ),
//                       ),
//                       if (required) ...[
//                         const SizedBox(width: 4),
//                         const Text(
//                           '*',
//                           style: TextStyle(color: Colors.red, fontSize: 16),
//                         ),
//                       ],
//                     ],
//                   ),
//                   if (file != null) ...[
//                     const SizedBox(height: 4),
//                     Text(
//                       file.path.split('/').last,
//                       style: TextStyle(
//                         color: Colors.green.shade700,
//                         fontSize: 12,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ] else ...[
//                     const SizedBox(height: 4),
//                     const Text(
//                       'Tap to upload',
//                       style: TextStyle(
//                         color: Colors.grey,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             if (file != null)
//               IconButton(
//                 icon: const Icon(Icons.close, color: Colors.red, size: 20),
//                 onPressed: () {
//                   setState(() {
//                     if (label.contains('Selfie')) _selfieFile = null;
//                     else if (label.contains('Front')) _frontImageFile = null;
//                     else if (label.contains('Back')) _backImageFile = null;
//                   });
//                 },
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusScreen({
//     required String title,
//     required String message,
//     required IconData icon,
//     required Color color,
//   }) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('KYC Status'),
//         backgroundColor: color,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(32),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   icon,
//                   size: 80,
//                   color: color,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 message,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   color: Colors.grey,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 32),
//               if (_kycStatus == 'rejected')
//                 SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       setState(() {
//                         _kycStatus = 'not_submitted';
//                       });
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue.shade700,
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: const Text(
//                       'Resubmit KYC',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _occupationController.dispose();
//     _documentNumberController.dispose();
//     _permanentCountryController.dispose();
//     _permanentProvinceController.dispose();
//     _permanentCityController.dispose();
//     _permanentWardController.dispose();
//     _permanentPostalCodeController.dispose();
//     _permanentStreetController.dispose();
//     _temporaryCountryController.dispose();
//     _temporaryProvinceController.dispose();
//     _temporaryCityController.dispose();
//     _temporaryWardController.dispose();
//     _temporaryPostalCodeController.dispose();
//     _temporaryStreetController.dispose();
//     super.dispose();
//   }
// }













// lib/screens/kyc/kyc_form_screen.dart
import 'dart:io';
import 'package:apay/features/kyc_form/model/kyc_model.dart';
import 'package:apay/features/kyc_form/view/kyc_addtional_docs.dart';
import 'package:apay/service/api_service.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';

class KycFormScreen extends StatefulWidget {
  const KycFormScreen({super.key});

  @override
  State<KycFormScreen> createState() => _KycFormScreenState();
}

class _KycFormScreenState extends State<KycFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  final _prefsService = PreferencesService();
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isEditing = false;

  // Controllers
  final _occupationController = TextEditingController();
  final _documentNumberController = TextEditingController();

  // Address controllers
  final _permanentCountryController = TextEditingController(text: 'Nepal');
  final _permanentProvinceController = TextEditingController();
  final _permanentCityController = TextEditingController();
  final _permanentWardController = TextEditingController();
  final _permanentPostalCodeController = TextEditingController();
  final _permanentStreetController = TextEditingController();

  final _temporaryCountryController = TextEditingController();
  final _temporaryProvinceController = TextEditingController();
  final _temporaryCityController = TextEditingController();
  final _temporaryWardController = TextEditingController();
  final _temporaryPostalCodeController = TextEditingController();
  final _temporaryStreetController = TextEditingController();

  // Selection values
  String? _selectedGender;
  String _selectedMaritalStatus = 'single';
  String _noCriminalRecords = 'yes'; // 'yes' or 'no'
  bool _temporarySameAsPermanent = true;
  KycDocumentType? _selectedDocumentType;
  List<KycDocumentType> _documentTypes = [];

  // File variables
  File? _selfieFile;
  File? _frontImageFile;
  File? _backImageFile;

  // Existing file URLs (for editing)
  String? _existingSelfieUrl;
  String? _existingFrontImageUrl;
  String? _existingBackImageUrl;

  // KYC data
  Map<String, dynamic>? _kycData;
  String _kycId = '';
  String _kycStatus = 'not_submitted';
  bool _isKycVerified = false;
  List<Map<String, dynamic>> _documents = [];

  // Profile data
  Map<String, dynamic>? _profileData;
  String _userFullName = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        _loadProfile(),
        _loadKycData(),
        _loadDocumentTypes(),
      ]);
    } catch (e) {
      print('Error loading data: $e');
      Fluttertoast.showToast(msg: 'Error loading data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadProfile() async {
    try {
      final response = await _apiService.getProfile();
      if (response['author'] != null) {
        setState(() {
          _profileData = response['author'];
          final author = _profileData!;
          _userFullName = author['full_name'] ?? '';
          
          // Auto-fill address from profile if available
          if (author['useraddress'] != null && author['useraddress'].isNotEmpty) {
            final address = author['useraddress'][0];
            _permanentCountryController.text = address['country'] ?? 'Nepal';
            _permanentProvinceController.text = address['province'] ?? '';
            _permanentCityController.text = address['city'] ?? '';
            _permanentWardController.text = address['ward']?.toString() ?? '';
            _permanentPostalCodeController.text = address['postal_code']?.toString() ?? '';
            _permanentStreetController.text = address['street'] ?? '';
          }
        });
      }
    } catch (e) {
      print('Error loading profile: $e');
    }
  }

  Future<void> _loadKycData() async {
    try {
      final token = await _prefsService.getAuthToken();
      if (token == null) return;

      final dio = Dio();
      final response = await dio.get(
        '${ApiService.baseUrl}/kyc',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        print('📥 KYC Response: $data');

        setState(() {
          _isKycVerified = data['is_kyc_verified'] ?? false;
          
          if (data['kyc'] != null) {
            _kycData = data['kyc'];
            _kycId = _kycData?['id'] ?? '';
            _kycStatus = _kycData?['status'] ?? 'not_submitted';
            
            // Populate form with existing data
            _selectedMaritalStatus = _kycData?['marital_status'] ?? 'single';
            _occupationController.text = _kycData?['occupation'] ?? '';
            
            // Set criminal records
            _noCriminalRecords = _kycData?['no_criminal_records'] == true ? 'yes' : 'no';
            
            // Permanent address
            _permanentCountryController.text = _kycData?['permanent_country'] ?? 'Nepal';
            _permanentProvinceController.text = _kycData?['permanent_province'] ?? '';
            _permanentCityController.text = _kycData?['permanent_city'] ?? '';
            _permanentWardController.text = _kycData?['permanent_ward']?.toString() ?? '';
            _permanentPostalCodeController.text = _kycData?['permanent_postal_code']?.toString() ?? '';
            _permanentStreetController.text = _kycData?['permanent_street'] ?? '';
            
            // Temporary address
            _temporarySameAsPermanent = _kycData?['temporary_same_as_permanent'] ?? true;
            if (!_temporarySameAsPermanent) {
              _temporaryCountryController.text = _kycData?['temporary_country'] ?? '';
              _temporaryProvinceController.text = _kycData?['temporary_province'] ?? '';
              _temporaryCityController.text = _kycData?['temporary_city'] ?? '';
              _temporaryWardController.text = _kycData?['temporary_ward']?.toString() ?? '';
              _temporaryPostalCodeController.text = _kycData?['temporary_postal_code']?.toString() ?? '';
              _temporaryStreetController.text = _kycData?['temporary_street'] ?? '';
            }
            
            // Existing images
            _existingSelfieUrl = _kycData?['selfie'];
            
            // Documents
            _documents = List<Map<String, dynamic>>.from(_kycData?['documents'] ?? []);
            if (_documents.isNotEmpty) {
              final firstDoc = _documents.first;
              _existingFrontImageUrl = firstDoc['front_image'];
              _existingBackImageUrl = firstDoc['back_image'];
              _documentNumberController.text = firstDoc['document_number'] ?? '';
              
              // Find matching document type
              final docTypeCode = firstDoc['document_type_code'];
              if (docTypeCode != null) {
                final matchingType = _documentTypes.firstWhere(
                  (type) => type.code == docTypeCode,
                  orElse: () => _documentTypes.first,
                );
                _selectedDocumentType = matchingType;
              }
            }
            
            _isEditing = _kycStatus == 'pending' || _kycStatus == 'rejected';
          }
        });
      }
    } catch (e) {
      print('Error loading KYC data: $e');
    }
  }

  Future<void> _loadDocumentTypes() async {
    try {
      final token = await _prefsService.getAuthToken();
      if (token == null) return;

      final dio = Dio();
      final response = await dio.get(
        '${ApiService.baseUrl}/kyc/document-types',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> types = response.data['document_types'] ?? [];
        setState(() {
          _documentTypes = types
              .map((json) => KycDocumentType.fromJson(json))
              .where((type) => type.isActive)
              .toList();
          if (_documentTypes.isNotEmpty && _selectedDocumentType == null) {
            _selectedDocumentType = _documentTypes.first;
          }
        });
      }
    } catch (e) {
      print('Error loading document types: $e');
      setState(() {
        _documentTypes = [
          KycDocumentType(code: 'citizenship', name: 'Citizenship', requiresBack: true, isActive: true, order: 1),
          KycDocumentType(code: 'passport', name: 'Passport', requiresBack: false, isActive: true, order: 2),
          KycDocumentType(code: 'national_id', name: 'National ID', requiresBack: true, isActive: true, order: 3),
          KycDocumentType(code: 'driving_license', name: 'Driving License', requiresBack: true, isActive: true, order: 4),
        ];
        if (_selectedDocumentType == null && _documentTypes.isNotEmpty) {
          _selectedDocumentType = _documentTypes.first;
        }
      });
    }
  }

  Future<void> _pickImage(ImageSource source, String type) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          final file = File(pickedFile.path);
          switch (type) {
            case 'selfie':
              _selfieFile = file;
              _existingSelfieUrl = null;
              break;
            case 'front':
              _frontImageFile = file;
              _existingFrontImageUrl = null;
              break;
            case 'back':
              _backImageFile = file;
              _existingBackImageUrl = null;
              break;
          }
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error picking image: $e');
    }
  }

  Future<void> _submitKyc() async {
    print('🚀 [KYC] Starting KYC submission...');
    print('📋 [KYC] Form validation check...');
    
    if (!_formKey.currentState!.validate()) {
      print('❌ [KYC] Form validation failed');
      return;
    }
    print('✅ [KYC] Form validation passed');

    if (_selfieFile == null && _existingSelfieUrl == null) {
      print('❌ [KYC] No selfie provided');
      Fluttertoast.showToast(msg: 'Please upload a selfie');
      return;
    }

    if (_frontImageFile == null && _existingFrontImageUrl == null) {
      print('❌ [KYC] No front image provided');
      Fluttertoast.showToast(msg: 'Please upload the front image of your document');
      return;
    }

    if (_selectedDocumentType != null && _selectedDocumentType!.requiresBack && 
        _backImageFile == null && _existingBackImageUrl == null) {
      print('❌ [KYC] Back image required but not provided');
      Fluttertoast.showToast(msg: 'This document type requires a back image');
      return;
    }

    if (_noCriminalRecords == 'no') {
      print('❌ [KYC] Criminal records declaration is "no"');
      Fluttertoast.showToast(msg: 'You must declare no criminal records');
      return;
    }
    print('✅ [KYC] Criminal records declaration: $_noCriminalRecords');

    setState(() => _isSubmitting = true);

    try {
      print('🔑 [KYC] Getting auth token...');
      final token = await _prefsService.getAuthToken();
      if (token == null) {
        print('❌ [KYC] Auth token is null');
        Fluttertoast.showToast(msg: 'Please login again');
        return;
      }
      print('✅ [KYC] Auth token retrieved');

      print('🌐 [KYC] Creating Dio instance...');
      final dio = Dio();
      
      final Map<String, dynamic> dataMap = {};
      
      // Add all text fields
      dataMap['marital_status'] = _selectedMaritalStatus;
      dataMap['no_criminal_records'] = 'true';
      dataMap['occupation'] = _occupationController.text.trim();
      dataMap['permanent_country'] = _permanentCountryController.text.trim();
      dataMap['permanent_province'] = _permanentProvinceController.text.trim();
      dataMap['permanent_city'] = _permanentCityController.text.trim();
      dataMap['permanent_ward'] = _permanentWardController.text.trim();
      dataMap['permanent_postal_code'] = _permanentPostalCodeController.text.trim();
      dataMap['permanent_street'] = _permanentStreetController.text.trim();
      dataMap['temporary_same_as_permanent'] = _temporarySameAsPermanent.toString();
      dataMap['document_type'] = _selectedDocumentType?.code ?? 'citizenship';
      dataMap['document_number'] = _documentNumberController.text.trim();

      // Add temporary address fields if not same as permanent
      if (!_temporarySameAsPermanent) {
        if (_temporaryCountryController.text.trim().isNotEmpty) {
          dataMap['temporary_country'] = _temporaryCountryController.text.trim();
        }
        if (_temporaryProvinceController.text.trim().isNotEmpty) {
          dataMap['temporary_province'] = _temporaryProvinceController.text.trim();
        }
        if (_temporaryCityController.text.trim().isNotEmpty) {
          dataMap['temporary_city'] = _temporaryCityController.text.trim();
        }
        if (_temporaryWardController.text.trim().isNotEmpty) {
          dataMap['temporary_ward'] = _temporaryWardController.text.trim();
        }
        if (_temporaryPostalCodeController.text.trim().isNotEmpty) {
          dataMap['temporary_postal_code'] = _temporaryPostalCodeController.text.trim();
        }
        if (_temporaryStreetController.text.trim().isNotEmpty) {
          dataMap['temporary_street'] = _temporaryStreetController.text.trim();
        }
      }

      // Add files to dataMap (only if new files are selected)
      if (_selfieFile != null) {
        print('📁 [KYC] Adding selfie...');
        final selfieMimeType = _getMimeType(_selfieFile!.path);
        dataMap['selfie'] = await MultipartFile.fromFile(
          _selfieFile!.path,
          filename: _selfieFile!.path.split('/').last,
          contentType: MediaType.parse(selfieMimeType),
        );
        print('  ✅ Selfie added');
      }

      if (_frontImageFile != null) {
        print('📁 [KYC] Adding front image...');
        final frontMimeType = _getMimeType(_frontImageFile!.path);
        dataMap['front_image'] = await MultipartFile.fromFile(
          _frontImageFile!.path,
          filename: _frontImageFile!.path.split('/').last,
          contentType: MediaType.parse(frontMimeType),
        );
        print('  ✅ Front image added');
      }

      if (_backImageFile != null) {
        print('📁 [KYC] Adding back image...');
        final backMimeType = _getMimeType(_backImageFile!.path);
        dataMap['back_image'] = await MultipartFile.fromFile(
          _backImageFile!.path,
          filename: _backImageFile!.path.split('/').last,
          contentType: MediaType.parse(backMimeType),
        );
        print('  ✅ Back image added');
      }

      // If editing, add the KYC ID
      if (_isEditing && _kycId.isNotEmpty) {
        dataMap['kyc_id'] = _kycId;
      }

      final formData = FormData.fromMap(dataMap);
      
      print('📊 [KYC] FormData fields count: ${formData.fields.length}');
      print('📊 [KYC] FormData files count: ${formData.files.length}');

      final url = _isEditing ? '${ApiService.baseUrl}/kyc/$_kycId' : '${ApiService.baseUrl}/kyc';
      final method = _isEditing ? 'PUT' : 'POST';
      
      print('🚀 [KYC] Sending $method request to $url');
      
      final response = await dio.request(
        url,
        data: formData,
        options: Options(
          method: method,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      print('📥 [KYC] Response received - Status Code: ${response.statusCode}');
      print('📦 [KYC] Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ [KYC] KYC ${_isEditing ? "updated" : "submitted"} successfully!');
        Fluttertoast.showToast(
          msg: _isEditing ? 'KYC updated successfully!' : 'KYC submitted successfully!',
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        print('⚠️ [KYC] Unexpected status code: ${response.statusCode}');
        String errorMsg = _isEditing ? 'Failed to update KYC' : 'Failed to submit KYC';
        if (response.data != null && response.data is Map) {
          errorMsg = response.data['message'] ?? response.data['error'] ?? errorMsg;
        }
        Fluttertoast.showToast(msg: errorMsg);
      }
      
    } catch (e, stackTrace) {
      print('❌ [KYC] Error occurred: $e');
      print('📚 [KYC] Stack trace: $stackTrace');
      
      String errorMessage = _isEditing ? 'Error updating KYC' : 'Error submitting KYC';
      if (e is DioException) {
        print('🔴 [KYC] DioException details:');
        print('  - Type: ${e.type}');
        print('  - Message: ${e.message}');
        
        if (e.response != null) {
          print('  - Status Code: ${e.response?.statusCode}');
          print('  - Response Data: ${e.response?.data}');
          
          final data = e.response?.data;
          if (data != null) {
            if (data is Map) {
              errorMessage = data['message'] ?? data['error'] ?? data['detail'] ?? errorMessage;
            } else if (data is String) {
              errorMessage = data;
            }
          }
        }
      }
      
      Fluttertoast.showToast(msg: errorMessage);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
      print('🏁 [KYC] Submission process completed');
    }
  }

  // Delete a document
  Future<void> _deleteDocument(Map<String, dynamic> document) async {
    final docId = document['id']?.toString();
    if (docId == null) {
      Fluttertoast.showToast(msg: 'Invalid document ID');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you sure you want to delete this document?',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Document: ${document['document_type_name'] ?? 'Unknown'}',
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              'Number: ${document['document_number'] ?? 'N/A'}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'This action cannot be undone.',
              style: TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final token = await _prefsService.getAuthToken();
      if (token == null) {
        Fluttertoast.showToast(msg: 'Please login again');
        return;
      }

      final dio = Dio();
      final response = await dio.delete(
        '${ApiService.baseUrl}/kyc/documents/$docId',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        Fluttertoast.showToast(
          msg: 'Document deleted successfully',
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        // Refresh KYC data
        await _loadKycData();
      } else {
        Fluttertoast.showToast(msg: 'Failed to delete document');
      }
    } catch (e) {
      print('Error deleting document: $e');
      String errorMsg = 'Failed to delete document';
      if (e is DioException && e.response?.data != null) {
        final data = e.response?.data;
        if (data is Map) {
          errorMsg = data['message'] ?? data['error'] ?? errorMsg;
        }
      }
      Fluttertoast.showToast(msg: errorMsg);
    }
  }

  // Helper method to get MIME type
  String _getMimeType(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  void _showImageSourceDialog(String type) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              child: const Text(
                'Choose Image Source',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 0),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery, type);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera, color: Colors.blue),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera, type);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToAdditionalDocuments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdditionalDocumentsScreen(),
      ),
    ).then((result) {
      if (result == true) {
        _loadKycData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('KYC Verification'),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_kycStatus == 'pending' && !_isEditing) {
      return _buildStatusScreen(
        title: 'KYC Under Review',
        message: 'Your KYC application is being reviewed by our team.\nYou will be notified once it\'s verified.',
        icon: Icons.pending_outlined,
        color: Colors.orange,
        showAdditionalDocs: true,
      );
    }

    if (_kycStatus == 'verified') {
      return _buildStatusScreen(
        title: 'KYC Verified ✅',
        message: 'Your identity has been successfully verified.\nYou now have full access to all features.',
        icon: Icons.verified,
        color: Colors.green,
        showAdditionalDocs: false,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit KYC' : 'KYC Verification'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
              tooltip: 'Cancel',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade700, Colors.blue.shade500],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: Text(
                            _userFullName.isNotEmpty ? _userFullName[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userFullName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                _isEditing ? 'Edit your KYC information' : 'Complete your verification',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_isEditing)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _kycStatus.toUpperCase(),
                              style: TextStyle(
                                color: _kycStatus == 'pending' ? Colors.orange : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (_kycStatus == 'rejected')
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Your previous KYC was rejected. Please update your information.',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Personal Information Section
              _buildSectionTitle('Personal Information', Icons.person),
              const SizedBox(height: 16),

              // Gender
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                  DropdownMenuItem(value: 'prefer_not_to_say', child: Text('Prefer not to say')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value;
                  });
                },
                validator: (value) => value == null ? 'Please select gender' : null,
              ),
              const SizedBox(height: 16),

              // Marital Status
              DropdownButtonFormField<String>(
                value: _selectedMaritalStatus,
                decoration: InputDecoration(
                  labelText: 'Marital Status',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.family_restroom),
                ),
                items: const [
                  DropdownMenuItem(value: 'single', child: Text('Single')),
                  DropdownMenuItem(value: 'married', child: Text('Married')),
                  DropdownMenuItem(value: 'divorced', child: Text('Divorced')),
                  DropdownMenuItem(value: 'widowed', child: Text('Widowed')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedMaritalStatus = value!;
                  });
                },
                validator: (value) => value == null ? 'Please select marital status' : null,
              ),
              const SizedBox(height: 16),

              // Occupation
              TextFormField(
                controller: _occupationController,
                decoration: InputDecoration(
                  labelText: 'Occupation',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.work_outline),
                ),
                validator: (value) => value!.isEmpty ? 'Please enter your occupation' : null,
              ),
              const SizedBox(height: 16),

              // Criminal Records
              _buildSectionTitle('Criminal Record Declaration', Icons.gavel),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Do you have any criminal records?',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Row(
                      children: [
                        _buildRadioOption('No', 'yes'),
                        const SizedBox(width: 8),
                        _buildRadioOption('Yes', 'no'),
                      ],
                    ),
                  ],
                ),
              ),
              if (_noCriminalRecords == 'no')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'You must declare no criminal records to proceed.',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // Address Section
              _buildSectionTitle('Permanent Address', Icons.home),
              const SizedBox(height: 16),

              _buildAddressForm(
                countryController: _permanentCountryController,
                provinceController: _permanentProvinceController,
                cityController: _permanentCityController,
                wardController: _permanentWardController,
                postalCodeController: _permanentPostalCodeController,
                streetController: _permanentStreetController,
                required: true,
              ),
              const SizedBox(height: 16),

              // Temporary Address
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    CheckboxListTile(
                      title: const Text(
                        'Same as permanent address',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      value: _temporarySameAsPermanent,
                      onChanged: (value) {
                        setState(() {
                          _temporarySameAsPermanent = value!;
                          if (_temporarySameAsPermanent) {
                            _temporaryCountryController.text = _permanentCountryController.text;
                            _temporaryProvinceController.text = _permanentProvinceController.text;
                            _temporaryCityController.text = _permanentCityController.text;
                            _temporaryWardController.text = _permanentWardController.text;
                            _temporaryPostalCodeController.text = _permanentPostalCodeController.text;
                            _temporaryStreetController.text = _permanentStreetController.text;
                          }
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Colors.blue,
                    ),
                    if (!_temporarySameAsPermanent) ...[
                      const Divider(height: 0),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildAddressForm(
                          countryController: _temporaryCountryController,
                          provinceController: _temporaryProvinceController,
                          cityController: _temporaryCityController,
                          wardController: _temporaryWardController,
                          postalCodeController: _temporaryPostalCodeController,
                          streetController: _temporaryStreetController,
                          required: !_temporarySameAsPermanent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Selfie Upload
              _buildSectionTitle('Selfie', Icons.camera_alt),
              const SizedBox(height: 8),
              _buildImageUploadCard(
                label: 'Upload Selfie',
                file: _selfieFile,
                existingUrl: _existingSelfieUrl,
                onTap: () => _showImageSourceDialog('selfie'),
                required: true,
              ),
              const SizedBox(height: 24),

              // Document Section
              _buildSectionTitle('Identity Document', Icons.assignment),
              const SizedBox(height: 16),

              // Document Type Dropdown
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField<KycDocumentType>(
                    value: _selectedDocumentType,
                    decoration: InputDecoration(
                      labelText: 'Document Type',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      prefixIcon: const Icon(Icons.assignment_outlined),
                    ),
                    items: _documentTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Icon(
                              type.requiresBack ? Icons.article : Icons.article_outlined,
                              size: 18,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Text(type.name),
                            if (type.requiresBack) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Back required',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.orange.shade800,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedDocumentType = value;
                        if (value != null && !value.requiresBack) {
                          _backImageFile = null;
                          _existingBackImageUrl = null;
                        }
                      });
                    },
                    validator: (value) => value == null ? 'Please select document type' : null,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Document Number
              TextFormField(
                controller: _documentNumberController,
                decoration: InputDecoration(
                  labelText: 'Document Number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.numbers),
                ),
                validator: (value) => value!.isEmpty ? 'Please enter document number' : null,
              ),
              const SizedBox(height: 16),

              // Front Image
              _buildImageUploadCard(
                label: 'Front Image',
                file: _frontImageFile,
                existingUrl: _existingFrontImageUrl,
                onTap: () => _showImageSourceDialog('front'),
                required: true,
              ),
              const SizedBox(height: 16),

              // Back Image (if required)
              if (_selectedDocumentType?.requiresBack == true) ...[
                _buildImageUploadCard(
                  label: 'Back Image',
                  file: _backImageFile,
                  existingUrl: _existingBackImageUrl,
                  onTap: () => _showImageSourceDialog('back'),
                  required: true,
                ),
                const SizedBox(height: 16),
              ],

              const SizedBox(height: 16),

              // Additional Documents Button
              if (_kycStatus == 'pending' || _kycStatus == 'rejected')
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _navigateToAdditionalDocuments,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Additional Documents'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: Colors.blue.shade700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // Existing Documents List (for editing)
              if (_documents.isNotEmpty && _isEditing) ...[
                _buildSectionTitle('Uploaded Documents', Icons.folder),
                const SizedBox(height: 8),
                ..._documents.map((doc) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Icon(
                        Icons.assignment,
                        color: Colors.blue.shade700,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      doc['document_type_name'] ?? 'Document',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text('Number: ${doc['document_number'] ?? 'N/A'}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _deleteDocument(doc),
                    ),
                  ),
                )),
                const SizedBox(height: 16),
              ],

              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitKyc,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_isEditing ? Icons.edit : Icons.send),
                            const SizedBox(width: 8),
                            Text(
                              _isEditing ? 'Update KYC' : 'Submit KYC',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue.shade700),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildRadioOption(String label, String value) {
    return Row(
      children: [
        Radio<String>(
          value: value,
          groupValue: _noCriminalRecords,
          onChanged: (val) {
            setState(() {
              _noCriminalRecords = val!;
            });
          },
          activeColor: Colors.blue,
        ),
        Text(label),
      ],
    );
  }

  Widget _buildAddressForm({
    required TextEditingController countryController,
    required TextEditingController provinceController,
    required TextEditingController cityController,
    required TextEditingController wardController,
    required TextEditingController postalCodeController,
    required TextEditingController streetController,
    required bool required,
  }) {
    return Column(
      children: [
        TextFormField(
          controller: countryController,
          decoration: InputDecoration(
            labelText: 'Country',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: const Icon(Icons.public),
          ),
          validator: (value) {
            if (required && value!.isEmpty) return 'Please enter country';
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: provinceController,
          decoration: InputDecoration(
            labelText: 'Province',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: const Icon(Icons.map),
          ),
          validator: (value) {
            if (required && value!.isEmpty) return 'Please enter province';
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: cityController,
          decoration: InputDecoration(
            labelText: 'City',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: const Icon(Icons.location_city),
          ),
          validator: (value) {
            if (required && value!.isEmpty) return 'Please enter city';
            return null;
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: wardController,
                decoration: InputDecoration(
                  labelText: 'Ward',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (required && value!.isEmpty) return 'Enter ward';
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: postalCodeController,
                decoration: InputDecoration(
                  labelText: 'Postal Code',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.pin_drop),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (required && value!.isEmpty) return 'Enter postal code';
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: streetController,
          decoration: InputDecoration(
            labelText: 'Street',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: const Icon(Icons.streetview),
          ),
          validator: (value) {
            if (required && value!.isEmpty) return 'Please enter street';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildImageUploadCard({
    required String label,
    required File? file,
    required String? existingUrl,
    required VoidCallback onTap,
    bool required = false,
  }) {
    final hasFile = file != null;
    final hasExisting = existingUrl != null && existingUrl.isNotEmpty;
    final isUploaded = hasFile || hasExisting;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isUploaded ? Colors.green : Colors.grey.shade300,
            width: isUploaded ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isUploaded ? Colors.green.shade50 : Colors.grey.shade50,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isUploaded ? Colors.green : Colors.blue.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isUploaded ? Icons.check_circle : Icons.cloud_upload,
                color: isUploaded ? Colors.green : Colors.blue.shade700,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                      if (required) ...[
                        const SizedBox(width: 4),
                        const Text(
                          '*',
                          style: TextStyle(color: Colors.red, fontSize: 16),
                        ),
                      ],
                    ],
                  ),
                  if (hasFile) ...[
                    const SizedBox(height: 4),
                    Text(
                      file!.path.split('/').last,
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ] else if (hasExisting) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green.shade700, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          'Existing file uploaded',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 4),
                    const Text(
                      'Tap to upload',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isUploaded)
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red, size: 20),
                onPressed: () {
                  setState(() {
                    if (label.contains('Selfie')) {
                      _selfieFile = null;
                      _existingSelfieUrl = null;
                    } else if (label.contains('Front')) {
                      _frontImageFile = null;
                      _existingFrontImageUrl = null;
                    } else if (label.contains('Back')) {
                      _backImageFile = null;
                      _existingBackImageUrl = null;
                    }
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusScreen({
    required String title,
    required String message,
    required IconData icon,
    required Color color,
    bool showAdditionalDocs = false,
  }) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KYC Status'),
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (showAdditionalDocs)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _navigateToAdditionalDocuments,
              tooltip: 'Add Additional Documents',
            ),
          if (_kycStatus == 'pending')
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              tooltip: 'Edit KYC',
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 80,
                  color: color,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (showAdditionalDocs)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _navigateToAdditionalDocuments,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Additional Documents'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue.shade700,
                      side: BorderSide(color: Colors.blue.shade700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (_kycStatus == 'pending')
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isEditing = true;
                      });
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit KYC'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue.shade700,
                      side: BorderSide(color: Colors.blue.shade700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              if (_kycStatus == 'rejected')
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _kycStatus = 'not_submitted';
                        _isEditing = false;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey.shade700,
                      side: BorderSide(color: Colors.grey.shade700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Resubmit KYC',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _occupationController.dispose();
    _documentNumberController.dispose();
    _permanentCountryController.dispose();
    _permanentProvinceController.dispose();
    _permanentCityController.dispose();
    _permanentWardController.dispose();
    _permanentPostalCodeController.dispose();
    _permanentStreetController.dispose();
    _temporaryCountryController.dispose();
    _temporaryProvinceController.dispose();
    _temporaryCityController.dispose();
    _temporaryWardController.dispose();
    _temporaryPostalCodeController.dispose();
    _temporaryStreetController.dispose();
    super.dispose();
  }
}