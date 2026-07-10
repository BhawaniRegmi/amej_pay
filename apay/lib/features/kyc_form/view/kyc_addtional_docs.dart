// // lib/screens/kyc/additional_documents_screen.dart
// import 'dart:io';
// import 'package:apay/features/kyc_form/model/kyc_model.dart';
// import 'package:apay/service/kyc_service.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:dio/dio.dart';


// class AdditionalDocumentsScreen extends StatefulWidget {
//   const AdditionalDocumentsScreen({super.key});

//   @override
//   State<AdditionalDocumentsScreen> createState() =>
//       _AdditionalDocumentsScreenState();
// }

// class _AdditionalDocumentsScreenState
//     extends State<AdditionalDocumentsScreen> {
//   final KycService _kycService = KycService();
//   bool _isLoading = true;
//   bool _isAddingDocument = false;
//   bool _isDeleting = false;

//   List<KycDocument> _documents = [];
//   List<KycDocumentType> _documentTypes = [];
//   UserKyc? _currentKyc;

//   // Document form controllers
//   final _documentNumberController = TextEditingController();
//   KycDocumentType? _selectedDocumentType;
//   File? _frontImageFile;
//   File? _backImageFile;

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//     try {
//       await Future.wait([
//         _loadKycStatus(),
//         _loadDocumentTypes(),
//       ]);
//     } catch (e) {
//       print('Error loading data: $e');
//       Fluttertoast.showToast(msg: 'Error loading data');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _loadKycStatus() async {
//     try {
//       _currentKyc = await _kycService.getKycStatus();
//       setState(() {
//         _documents = _currentKyc?.documents ?? [];
//       });
//     } catch (e) {
//       print('Error loading KYC status: $e');
//     }
//   }

//   Future<void> _loadDocumentTypes() async {
//     try {
//       final types = await _kycService.getDocumentTypes();
//       setState(() {
//         _documentTypes = types;
//         if (_documentTypes.isNotEmpty) {
//           _selectedDocumentType = _documentTypes.first;
//         }
//       });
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
//           if (type == 'front') {
//             _frontImageFile = file;
//           } else if (type == 'back') {
//             _backImageFile = file;
//           }
//         });
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: 'Error picking image: $e');
//     }
//   }

//   Future<void> _addDocument() async {
//     if (_selectedDocumentType == null) {
//       Fluttertoast.showToast(msg: 'Please select document type');
//       return;
//     }

//     if (_documentNumberController.text.trim().isEmpty) {
//       Fluttertoast.showToast(msg: 'Please enter document number');
//       return;
//     }

//     if (_frontImageFile == null) {
//       Fluttertoast.showToast(msg: 'Please upload the front image');
//       return;
//     }

//     if (_selectedDocumentType!.requiresBack && _backImageFile == null) {
//       Fluttertoast.showToast(
//         msg: 'This document type requires a back image',
//       );
//       return;
//     }

//     setState(() => _isAddingDocument = true);

//     try {
//       final response = await _kycService.addDocument(
//         documentType: _selectedDocumentType!.code,
//         documentNumber: _documentNumberController.text.trim(),
//         frontImage: _frontImageFile!,
//         backImage: _selectedDocumentType!.requiresBack ? _backImageFile : null,
//       );

//       if (response['success'] == true) {
//         Fluttertoast.showToast(
//           msg: 'Document added successfully!',
//           backgroundColor: Colors.green,
//           textColor: Colors.white,
//         );
        
//         // Reset form
//         setState(() {
//           _documentNumberController.clear();
//           _frontImageFile = null;
//           _backImageFile = null;
//           if (_documentTypes.isNotEmpty) {
//             _selectedDocumentType = _documentTypes.first;
//           }
//         });
        
//         // Refresh document list
//         await _loadKycStatus();
//         Navigator.pop(context, true);
//       } else {
//         Fluttertoast.showToast(
//           msg: response['message'] ?? 'Failed to add document',
//         );
//       }
//     } catch (e) {
//       String errorMsg = 'Error adding document';
//       if (e is DioException && e.response != null) {
//         final data = e.response?.data;
//         if (data != null) {
//           if (data is Map) {
//             errorMsg = data['message'] ?? data['error'] ?? errorMsg;
//           }
//         }
//       }
//       Fluttertoast.showToast(msg: errorMsg);
//     } finally {
//       setState(() => _isAddingDocument = false);
//     }
//   }

//   Future<void> _deleteDocument(KycDocument document) async {
//     // Show confirmation dialog
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Document'),
//         content: const Text(
//           'Are you sure you want to delete this document? This action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: TextButton.styleFrom(
//               foregroundColor: Colors.red,
//             ),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );

//     if (confirm != true) return;

//     setState(() => _isDeleting = true);

//     try {
//       await _kycService.deleteDocument(document.id);
//       Fluttertoast.showToast(
//         msg: 'Document deleted successfully',
//         backgroundColor: Colors.green,
//         textColor: Colors.white,
//       );
//       await _loadKycStatus();
//       Navigator.pop(context, true);
//     } catch (e) {
//       String errorMsg = 'Error deleting document';
//       if (e is DioException && e.response != null) {
//         final data = e.response?.data;
//         if (data != null && data is Map) {
//           errorMsg = data['message'] ?? data['error'] ?? errorMsg;
//         }
//       }
//       Fluttertoast.showToast(msg: errorMsg);
//     } finally {
//       setState(() => _isDeleting = false);
//     }
//   }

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
//       return const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }

//     // Check if KYC is pending or rejected - only then can add documents
//     if (_currentKyc == null ||
//         (_currentKyc!.status != 'pending' && _currentKyc!.status != 'rejected')) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('Additional Documents'),
//           backgroundColor: Colors.blue.shade700,
//           foregroundColor: Colors.white,
//         ),
//         body: Center(
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.info_outline,
//                   size: 80,
//                   color: Colors.grey.shade400,
//                 ),
//                 const SizedBox(height: 16),
//                 const Text(
//                   'No KYC Submission',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 const Text(
//                   'You need to submit your KYC application first before adding additional documents.',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: Colors.grey,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.pushNamed(context, '/kyc');
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade700,
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 32,
//                       vertical: 12,
//                     ),
//                   ),
//                   child: const Text('Go to KYC Form'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Additional Documents'),
//         backgroundColor: Colors.blue.shade700,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         actions: [
//           if (_currentKyc?.status == 'pending')
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               margin: const EdgeInsets.only(right: 8),
//               decoration: BoxDecoration(
//                 color: Colors.orange.shade100,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Row(
//                 children: [
//                   Icon(Icons.pending, size: 16, color: Colors.orange.shade800),
//                   const SizedBox(width: 4),
//                   Text(
//                     'Pending',
//                     style: TextStyle(
//                       color: Colors.orange.shade800,
//                       fontWeight: FontWeight.w500,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // KYC Status Banner
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: _currentKyc?.status == 'pending'
//                   ? Colors.orange.shade50
//                   : Colors.red.shade50,
//               border: Border(
//                 bottom: BorderSide(
//                   color: _currentKyc?.status == 'pending'
//                       ? Colors.orange.shade200
//                       : Colors.red.shade200,
//                 ),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Icon(
//                   _currentKyc?.status == 'pending'
//                       ? Icons.info_outline
//                       : Icons.error_outline,
//                   color: _currentKyc?.status == 'pending'
//                       ? Colors.orange
//                       : Colors.red,
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Text(
//                     _currentKyc?.status == 'pending'
//                         ? 'Your KYC is under review. You can still add additional documents.'
//                         : 'Your KYC was rejected. Add more documents to strengthen your application.',
//                     style: TextStyle(
//                       color: _currentKyc?.status == 'pending'
//                           ? Colors.orange.shade800
//                           : Colors.red.shade800,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Documents List
//           Expanded(
//             flex: 2,
//             child: _documents.isEmpty
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.assignment_outlined,
//                           size: 80,
//                           color: Colors.grey.shade400,
//                         ),
//                         const SizedBox(height: 16),
//                         const Text(
//                           'No Additional Documents',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           'Add supporting documents below',
//                           style: TextStyle(
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: _documents.length,
//                     itemBuilder: (context, index) {
//                       final doc = _documents[index];
//                       return Card(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         elevation: 2,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: ListTile(
//                           leading: CircleAvatar(
//                             backgroundColor: Colors.blue.shade100,
//                             child: Icon(
//                               Icons.assignment,
//                               color: Colors.blue.shade700,
//                             ),
//                           ),
//                           title: Text(
//                             doc.documentType.toUpperCase(),
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           subtitle: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text('Number: ${doc.documentNumber}'),
//                               if (doc.backImage != null)
//                                 const Text(
//                                   'Has back image',
//                                   style: TextStyle(
//                                     color: Colors.green,
//                                     fontSize: 12,
//                                   ),
//                                 ),
//                             ],
//                           ),
//                           trailing: IconButton(
//                             icon: const Icon(
//                               Icons.delete_outline,
//                               color: Colors.red,
//                             ),
//                             onPressed: _isDeleting
//                                 ? null
//                                 : () => _deleteDocument(doc),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//           ),

//           // Add Document Form
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.1),
//                   blurRadius: 8,
//                   offset: const Offset(0, -4),
//                 ),
//               ],
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Add Additional Document',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 16),

//                 // Document Type
//                 Container(
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Colors.grey.shade300),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: DropdownButtonHideUnderline(
//                     child: DropdownButtonFormField<KycDocumentType>(
//                       value: _selectedDocumentType,
//                       decoration: const InputDecoration(
//                         labelText: 'Document Type',
//                         border: InputBorder.none,
//                         contentPadding: EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 8,
//                         ),
//                       ),
//                       items: _documentTypes.map((type) {
//                         return DropdownMenuItem(
//                           value: type,
//                           child: Row(
//                             children: [
//                               Icon(
//                                 type.requiresBack
//                                     ? Icons.article
//                                     : Icons.article_outlined,
//                                 size: 18,
//                                 color: Colors.blue,
//                               ),
//                               const SizedBox(width: 8),
//                               Text(type.name),
//                               if (type.requiresBack) ...[
//                                 const SizedBox(width: 8),
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 8,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: Colors.orange.shade100,
//                                     borderRadius: BorderRadius.circular(4),
//                                   ),
//                                   child: Text(
//                                     'Back required',
//                                     style: TextStyle(
//                                       fontSize: 10,
//                                       color: Colors.orange.shade800,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ],
//                           ),
//                         );
//                       }).toList(),
//                       onChanged: (value) {
//                         setState(() {
//                           _selectedDocumentType = value;
//                           if (value != null && !value.requiresBack) {
//                             _backImageFile = null;
//                           }
//                         });
//                       },
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),

//                 // Document Number
//                 TextFormField(
//                   controller: _documentNumberController,
//                   decoration: const InputDecoration(
//                     labelText: 'Document Number',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.all(Radius.circular(12)),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),

//                 // Front Image
//                 _buildImageUploadButton(
//                   label: 'Front Image',
//                   file: _frontImageFile,
//                   onTap: () => _showImageSourceDialog('front'),
//                   required: true,
//                 ),
//                 const SizedBox(height: 12),

//                 // Back Image (if required)
//                 if (_selectedDocumentType?.requiresBack == true)
//                   _buildImageUploadButton(
//                     label: 'Back Image',
//                     file: _backImageFile,
//                     onTap: () => _showImageSourceDialog('back'),
//                     required: true,
//                   ),
//                 const SizedBox(height: 16),

//                 // Add Button
//                 SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: ElevatedButton(
//                     onPressed: _isAddingDocument ? null : _addDocument,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue.shade700,
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: _isAddingDocument
//                         ? const SizedBox(
//                             height: 20,
//                             width: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               valueColor:
//                                   AlwaysStoppedAnimation<Color>(Colors.white),
//                             ),
//                           )
//                         : const Text(
//                             'Add Document',
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 16,
//                             ),
//                           ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildImageUploadButton({
//     required String label,
//     required File? file,
//     required VoidCallback onTap,
//     bool required = false,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(12),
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
//             Icon(
//               file != null ? Icons.check_circle : Icons.cloud_upload,
//               color: file != null ? Colors.green : Colors.blue.shade700,
//             ),
//             const SizedBox(width: 12),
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
//                         ),
//                       ),
//                       if (required) ...[
//                         const SizedBox(width: 4),
//                         const Text(
//                           '*',
//                           style: TextStyle(
//                             color: Colors.red,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                   if (file != null)
//                     Text(
//                       file.path.split('/').last,
//                       style: TextStyle(
//                         color: Colors.green.shade700,
//                         fontSize: 12,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                 ],
//               ),
//             ),
//             if (file != null)
//               IconButton(
//                 icon: const Icon(Icons.close, color: Colors.red, size: 20),
//                 onPressed: () {
//                   setState(() {
//                     if (label.contains('Front')) {
//                       _frontImageFile = null;
//                     } else if (label.contains('Back')) {
//                       _backImageFile = null;
//                     }
//                   });
//                 },
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _documentNumberController.dispose();
//     super.dispose();
//   }
// }





// lib/screens/kyc/additional_documents_screen.dart
import 'dart:io';
import 'package:apay/features/kyc_form/model/kyc_model.dart';
import 'package:apay/service/kyc_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:dio/dio.dart';


class AdditionalDocumentsScreen extends StatefulWidget {
  const AdditionalDocumentsScreen({super.key});

  @override
  State<AdditionalDocumentsScreen> createState() =>
      _AdditionalDocumentsScreenState();
}

class _AdditionalDocumentsScreenState
    extends State<AdditionalDocumentsScreen> {
  final KycService _kycService = KycService();
  bool _isLoading = true;
  bool _isAddingDocument = false;
  bool _isDeleting = false;
  String? _deletingDocumentId;

  List<KycDocument> _documents = [];
  List<KycDocumentType> _documentTypes = [];
  UserKyc? _currentKyc;

  // Document form controllers
  final _documentNumberController = TextEditingController();
  KycDocumentType? _selectedDocumentType;
  File? _frontImageFile;
  File? _backImageFile;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        _loadKycStatus(),
        _loadDocumentTypes(),
      ]);
    } catch (e) {
      print('Error loading data: $e');
      Fluttertoast.showToast(msg: 'Error loading data');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadKycStatus() async {
    try {
      _currentKyc = await _kycService.getKycStatus();
      setState(() {
        _documents = _currentKyc?.documents ?? [];
      });
    } catch (e) {
      print('Error loading KYC status: $e');
    }
  }

  Future<void> _loadDocumentTypes() async {
    try {
      final types = await _kycService.getDocumentTypes();
      setState(() {
        _documentTypes = types;
        if (_documentTypes.isNotEmpty) {
          _selectedDocumentType = _documentTypes.first;
        }
      });
    } catch (e) {
      print('Error loading document types: $e');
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
          if (type == 'front') {
            _frontImageFile = file;
          } else if (type == 'back') {
            _backImageFile = file;
          }
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error picking image: $e');
    }
  }

  Future<void> _addDocument() async {
    if (_selectedDocumentType == null) {
      Fluttertoast.showToast(msg: 'Please select document type');
      return;
    }

    if (_documentNumberController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter document number');
      return;
    }

    if (_frontImageFile == null) {
      Fluttertoast.showToast(msg: 'Please upload the front image');
      return;
    }

    if (_selectedDocumentType!.requiresBack && _backImageFile == null) {
      Fluttertoast.showToast(
        msg: 'This document type requires a back image',
      );
      return;
    }

    setState(() => _isAddingDocument = true);

    try {
      final response = await _kycService.addDocument(
        documentType: _selectedDocumentType!.code,
        documentNumber: _documentNumberController.text.trim(),
        frontImage: _frontImageFile!,
        backImage: _selectedDocumentType!.requiresBack ? _backImageFile : null,
      );

      if (response['success'] == true) {
        Fluttertoast.showToast(
          msg: 'Document added successfully!',
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        
        setState(() {
          _documentNumberController.clear();
          _frontImageFile = null;
          _backImageFile = null;
          if (_documentTypes.isNotEmpty) {
            _selectedDocumentType = _documentTypes.first;
          }
        });
        
        await _loadKycStatus();
      } else {
        Fluttertoast.showToast(
          msg: response['message'] ?? 'Failed to add document',
        );
      }
    } catch (e) {
      String errorMsg = 'Error adding document';
      if (e is DioException && e.response != null) {
        final data = e.response?.data;
        if (data != null && data is Map) {
          errorMsg = data['message'] ?? data['error'] ?? errorMsg;
        }
      }
      Fluttertoast.showToast(msg: errorMsg);
    } finally {
      setState(() => _isAddingDocument = false);
    }
  }

  // Updated delete method with proper error handling
  Future<void> _deleteDocument(KycDocument document) async {
    // Show confirmation dialog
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
              'Document: ${document.documentType.toUpperCase()}',
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              'Number: ${document.documentNumber}',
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

    setState(() {
      _isDeleting = true;
      _deletingDocumentId = document.id;
    });

    try {
      // Call the delete API
      final response = await _kycService.deleteDocument(document.id);
      
      Fluttertoast.showToast(
        msg: 'Document deleted successfully',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
      
      // Refresh the document list
      await _loadKycStatus();
      
      // Show success message
      print('✅ Document deleted: ${response['message'] ?? 'Success'}');
      
    } catch (e) {
      print('❌ Error deleting document: $e');
      
      String errorMsg = 'Failed to delete document';
      if (e is DioException) {
        if (e.response != null) {
          final data = e.response?.data;
          if (data != null && data is Map) {
            errorMsg = data['message'] ?? data['error'] ?? errorMsg;
          }
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.connectionError) {
          errorMsg = 'Network error. Please check your connection.';
        }
      }
      
      Fluttertoast.showToast(
        msg: errorMsg,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
          _deletingDocumentId = null;
        });
      }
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentKyc == null ||
        (_currentKyc!.status != 'pending' && _currentKyc!.status != 'rejected')) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Additional Documents'),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 80,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                const Text(
                  'No KYC Submission',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'You need to submit your KYC application first before adding additional documents.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/kyc');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Go to KYC Form'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Additional Documents'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_currentKyc?.status == 'pending')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.pending, size: 16, color: Colors.orange.shade800),
                  const SizedBox(width: 4),
                  Text(
                    'Pending',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // KYC Status Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _currentKyc?.status == 'pending'
                  ? Colors.orange.shade50
                  : Colors.red.shade50,
              border: Border(
                bottom: BorderSide(
                  color: _currentKyc?.status == 'pending'
                      ? Colors.orange.shade200
                      : Colors.red.shade200,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _currentKyc?.status == 'pending'
                      ? Icons.info_outline
                      : Icons.error_outline,
                  color: _currentKyc?.status == 'pending'
                      ? Colors.orange
                      : Colors.red,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _currentKyc?.status == 'pending'
                        ? 'Your KYC is under review. You can still add additional documents.'
                        : 'Your KYC was rejected. Add more documents to strengthen your application.',
                    style: TextStyle(
                      color: _currentKyc?.status == 'pending'
                          ? Colors.orange.shade800
                          : Colors.red.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Documents List
          Expanded(
            flex: 2,
            child: _documents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Additional Documents',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add supporting documents below',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _documents.length,
                    itemBuilder: (context, index) {
                      final doc = _documents[index];
                      final isDeleting = _isDeleting && _deletingDocumentId == doc.id;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Icon(
                              Icons.assignment,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          title: Text(
                            doc.documentType.toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Number: ${doc.documentNumber}'),
                              if (doc.backImage != null)
                                const Text(
                                  'Has back image',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                          trailing: isDeleting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _deleteDocument(doc),
                                  tooltip: 'Delete document',
                                ),
                        ),
                      );
                    },
                  ),
          ),

          // Add Document Form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add Additional Document',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Document Type
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButtonFormField<KycDocumentType>(
                      value: _selectedDocumentType,
                      decoration: const InputDecoration(
                        labelText: 'Document Type',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      items: _documentTypes.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Row(
                            children: [
                              Icon(
                                type.requiresBack
                                    ? Icons.article
                                    : Icons.article_outlined,
                                size: 18,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              Text(type.name),
                              if (type.requiresBack) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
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
                          }
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Document Number
                TextFormField(
                  controller: _documentNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Document Number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Front Image
                _buildImageUploadButton(
                  label: 'Front Image',
                  file: _frontImageFile,
                  onTap: () => _showImageSourceDialog('front'),
                  required: true,
                ),
                const SizedBox(height: 12),

                // Back Image (if required)
                if (_selectedDocumentType?.requiresBack == true)
                  _buildImageUploadButton(
                    label: 'Back Image',
                    file: _backImageFile,
                    onTap: () => _showImageSourceDialog('back'),
                    required: true,
                  ),
                const SizedBox(height: 16),

                // Add Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isAddingDocument ? null : _addDocument,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isAddingDocument
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Add Document',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadButton({
    required String label,
    required File? file,
    required VoidCallback onTap,
    bool required = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: file != null ? Colors.green : Colors.grey.shade300,
            width: file != null ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: file != null ? Colors.green.shade50 : Colors.grey.shade50,
        ),
        child: Row(
          children: [
            Icon(
              file != null ? Icons.check_circle : Icons.cloud_upload,
              color: file != null ? Colors.green : Colors.blue.shade700,
            ),
            const SizedBox(width: 12),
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
                        ),
                      ),
                      if (required) ...[
                        const SizedBox(width: 4),
                        const Text(
                          '*',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (file != null)
                    Text(
                      file.path.split('/').last,
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (file != null)
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red, size: 20),
                onPressed: () {
                  setState(() {
                    if (label.contains('Front')) {
                      _frontImageFile = null;
                    } else if (label.contains('Back')) {
                      _backImageFile = null;
                    }
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _documentNumberController.dispose();
    super.dispose();
  }
}