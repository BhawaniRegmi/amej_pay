// // lib/services/kyc_service.dart
// import 'dart:io';
// import 'package:apay/service/shared_preference.dart';
// import 'package:dio/dio.dart';
// import 'package:http_parser/http_parser.dart';
// import 'package:mime/mime.dart';

// class KycService {
//   static const String baseUrl = 'https://api.amejpays.com/v1';
//   final Dio _dio = Dio();
//   final PreferencesService _prefs = PreferencesService();

//   KycService() {
//     _dio.options.baseUrl = baseUrl;
//     _dio.options.headers['Accept'] = 'application/json';
//     _dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) async {
//           final token = await _prefs.getAuthToken();
//           if (token != null) {
//             options.headers['Authorization'] = 'Bearer $token';
//           }
//           return handler.next(options);
//         },
//         onError: (error, handler) {
//           // Handle token expiry or other errors
//           if (error.response?.statusCode == 401) {
//             // Token expired - redirect to login
//           }
//           return handler.next(error);
//         },
//       ),
//     );
//   }

//   // Get document types
//   Future<Response> getDocumentTypes() async {
//     return _dio.get('/v1/kyc/document-types');
//   }

//   // Get KYC status
//   Future<Response> getKycStatus() async {
//     return _dio.get('/v1/kyc');
//   }

//   // Submit KYC
//   Future<Response> submitKyc({
//     required String maritalStatus,
//     required bool noCriminalRecords,
//     required String occupation,
//     required String permanentCountry,
//     required String permanentProvince,
//     required String permanentCity,
//     required String permanentWard,
//     required String permanentPostalCode,
//     required String permanentStreet,
//     required bool temporarySameAsPermanent,
//     String? temporaryCountry,
//     String? temporaryProvince,
//     String? temporaryCity,
//     String? temporaryWard,
//     String? temporaryPostalCode,
//     String? temporaryStreet,
//     required File selfieFile,
//     required String documentType,
//     required String documentNumber,
//     required File frontImage,
//     File? backImage,
//   }) async {
//     try {
//       final formData = FormData();

//       // Text fields
//       formData.fields.addAll([
//         MapEntry('marital_status', maritalStatus),
//         MapEntry('no_criminal_records', noCriminalRecords.toString()),
//         MapEntry('occupation', occupation),
//         MapEntry('permanent_country', permanentCountry),
//         MapEntry('permanent_province', permanentProvince),
//         MapEntry('permanent_city', permanentCity),
//         MapEntry('permanent_ward', permanentWard),
//         MapEntry('permanent_postal_code', permanentPostalCode),
//         MapEntry('permanent_street', permanentStreet),
//         MapEntry('temporary_same_as_permanent', temporarySameAsPermanent.toString()),
//       ]);

//       // Temporary address fields if not same as permanent
//       if (!temporarySameAsPermanent) {
//         if (temporaryCountry != null && temporaryCountry.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_country', temporaryCountry));
//         }
//         if (temporaryProvince != null && temporaryProvince.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_province', temporaryProvince));
//         }
//         if (temporaryCity != null && temporaryCity.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_city', temporaryCity));
//         }
//         if (temporaryWard != null && temporaryWard.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_ward', temporaryWard));
//         }
//         if (temporaryPostalCode != null && temporaryPostalCode.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_postal_code', temporaryPostalCode));
//         }
//         if (temporaryStreet != null && temporaryStreet.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_street', temporaryStreet));
//         }
//       }

//       // Document type and number
//       formData.fields.addAll([
//         MapEntry('document_type', documentType),
//         MapEntry('document_number', documentNumber),
//       ]);

//       // File uploads
//       final selfieMimeType = lookupMimeType(selfieFile.path) ?? 'image/jpeg';
//       formData.files.add(
//         MapEntry(
//           'selfie',
//           await MultipartFile.fromFile(
//             selfieFile.path,
//             filename: selfieFile.path.split('/').last,
//             contentType: MediaType.parse(selfieMimeType),
//           ),
//         ),
//       );

//       final frontMimeType = lookupMimeType(frontImage.path) ?? 'image/jpeg';
//       formData.files.add(
//         MapEntry(
//           'front_image',
//           await MultipartFile.fromFile(
//             frontImage.path,
//             filename: frontImage.path.split('/').last,
//             contentType: MediaType.parse(frontMimeType),
//           ),
//         ),
//       );

//       // Add back image if provided
//       if (backImage != null) {
//         final backMimeType = lookupMimeType(backImage.path) ?? 'image/jpeg';
//         formData.files.add(
//           MapEntry(
//             'back_image',
//             await MultipartFile.fromFile(
//               backImage.path,
//               filename: backImage.path.split('/').last,
//               contentType: MediaType.parse(backMimeType),
//             ),
//           ),
//         );
//       }

//       return await _dio.post(
//         '/v1/kyc',
//         data: formData,
//         options: Options(
//           headers: {
//             'Content-Type': 'multipart/form-data',
//           },
//         ),
//       );
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Add additional document
//   Future<Response> addDocument({
//     required String documentType,
//     required String documentNumber,
//     required File frontImage,
//     File? backImage,
//   }) async {
//     try {
//       final formData = FormData();

//       formData.fields.addAll([
//         MapEntry('document_type', documentType),
//         MapEntry('document_number', documentNumber),
//       ]);

//       final frontMimeType = lookupMimeType(frontImage.path) ?? 'image/jpeg';
//       formData.files.add(
//         MapEntry(
//           'front_image',
//           await MultipartFile.fromFile(
//             frontImage.path,
//             filename: frontImage.path.split('/').last,
//             contentType: MediaType.parse(frontMimeType),
//           ),
//         ),
//       );

//       if (backImage != null) {
//         final backMimeType = lookupMimeType(backImage.path) ?? 'image/jpeg';
//         formData.files.add(
//           MapEntry(
//             'back_image',
//             await MultipartFile.fromFile(
//               backImage.path,
//               filename: backImage.path.split('/').last,
//               contentType: MediaType.parse(backMimeType),
//             ),
//           ),
//         );
//       }

//       return await _dio.post(
//         '/v1/kyc/documents',
//         data: formData,
//         options: Options(
//           headers: {
//             'Content-Type': 'multipart/form-data',
//           },
//         ),
//       );
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Delete document
//   Future<Response> deleteDocument(String documentId) async {
//     return _dio.delete('/v1/kyc/documents/$documentId');
//   }
// }



















// // lib/services/kyc_service.dart
// import 'dart:io';
// import 'package:apay/features/kyc_form/model/kyc_model.dart';
// import 'package:apay/service/shared_preference.dart';
// import 'package:dio/dio.dart';
// import 'package:http_parser/http_parser.dart';
// import 'package:mime/mime.dart';

// class KycService {
//   static const String baseUrl = 'https://api.amejpays.com/v1';
//   final Dio _dio = Dio();
//   final PreferencesService _prefs = PreferencesService();

//   KycService() {
//     _dio.options.baseUrl = baseUrl;
//     _dio.options.headers['Accept'] = 'application/json';
//     _dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) async {
//           final token = await _prefs.getAuthToken();
//           if (token != null) {
//             options.headers['Authorization'] = 'Bearer $token';
//           }
//           return handler.next(options);
//         },
//       ),
//     );
//   }

//   // Get KYC status with documents
//   Future<UserKyc> getKycStatus() async {
//     try {
//       final response = await _dio.get('/kyc');
//       if (response.statusCode == 200 && response.data != null) {
//         final data = response.data;
//         if (data['kyc'] != null) {
//           return UserKyc.fromJson(data['kyc']);
//         }
//         // If no KYC submission exists
//         return UserKyc(
//           status: 'not_submitted',
//           isKycVerified: false,
//         );
//       }
//       throw Exception('Failed to load KYC status');
//     } catch (e) {
//       print('Error loading KYC status: $e');
//       rethrow;
//     }
//   }

//   // Get document types
//   Future<List<KycDocumentType>> getDocumentTypes() async {
//     try {
//       final response = await _dio.get('/kyc/document-types');
//       if (response.statusCode == 200 && response.data != null) {
//         final List<dynamic> types = response.data['document_types'] ?? [];
//         return types
//             .map((json) => KycDocumentType.fromJson(json))
//             .where((type) => type.isActive)
//             .toList();
//       }
//       return [];
//     } catch (e) {
//       print('Error loading document types: $e');
//       // Return fallback default types
//       return [
//         KycDocumentType(
//           code: 'citizenship',
//           name: 'Citizenship',
//           requiresBack: true,
//           isActive: true,
//           order: 1,
//         ),
//         KycDocumentType(
//           code: 'passport',
//           name: 'Passport',
//           requiresBack: false,
//           isActive: true,
//           order: 2,
//         ),
//         KycDocumentType(
//           code: 'national_id',
//           name: 'National ID',
//           requiresBack: true,
//           isActive: true,
//           order: 3,
//         ),
//         KycDocumentType(
//           code: 'driving_license',
//           name: 'Driving License',
//           requiresBack: true,
//           isActive: true,
//           order: 4,
//         ),
//       ];
//     }
//   }

//   // Submit KYC
//   Future<Map<String, dynamic>> submitKyc({
//     required String maritalStatus,
//     required bool noCriminalRecords,
//     required String occupation,
//     required String permanentCountry,
//     required String permanentProvince,
//     required String permanentCity,
//     required String permanentWard,
//     required String permanentPostalCode,
//     required String permanentStreet,
//     required bool temporarySameAsPermanent,
//     String? temporaryCountry,
//     String? temporaryProvince,
//     String? temporaryCity,
//     String? temporaryWard,
//     String? temporaryPostalCode,
//     String? temporaryStreet,
//     required File selfieFile,
//     required String documentType,
//     required String documentNumber,
//     required File frontImage,
//     File? backImage,
//   }) async {
//     try {
//       final formData = FormData();

//       // Text fields
//       formData.fields.addAll([
//         MapEntry('marital_status', maritalStatus),
//         MapEntry('no_criminal_records', noCriminalRecords.toString()),
//         MapEntry('occupation', occupation),
//         MapEntry('permanent_country', permanentCountry),
//         MapEntry('permanent_province', permanentProvince),
//         MapEntry('permanent_city', permanentCity),
//         MapEntry('permanent_ward', permanentWard),
//         MapEntry('permanent_postal_code', permanentPostalCode),
//         MapEntry('permanent_street', permanentStreet),
//         MapEntry('temporary_same_as_permanent', temporarySameAsPermanent.toString()),
//       ]);

//       // Temporary address fields if not same as permanent
//       if (!temporarySameAsPermanent) {
//         if (temporaryCountry != null && temporaryCountry.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_country', temporaryCountry));
//         }
//         if (temporaryProvince != null && temporaryProvince.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_province', temporaryProvince));
//         }
//         if (temporaryCity != null && temporaryCity.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_city', temporaryCity));
//         }
//         if (temporaryWard != null && temporaryWard.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_ward', temporaryWard));
//         }
//         if (temporaryPostalCode != null && temporaryPostalCode.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_postal_code', temporaryPostalCode));
//         }
//         if (temporaryStreet != null && temporaryStreet.isNotEmpty) {
//           formData.fields.add(MapEntry('temporary_street', temporaryStreet));
//         }
//       }

//       // Document type and number
//       formData.fields.addAll([
//         MapEntry('document_type', documentType),
//         MapEntry('document_number', documentNumber),
//       ]);

//       // File uploads
//       final selfieMimeType = lookupMimeType(selfieFile.path) ?? 'image/jpeg';
//       formData.files.add(
//         MapEntry(
//           'selfie',
//           await MultipartFile.fromFile(
//             selfieFile.path,
//             filename: selfieFile.path.split('/').last,
//             contentType: MediaType.parse(selfieMimeType),
//           ),
//         ),
//       );

//       final frontMimeType = lookupMimeType(frontImage.path) ?? 'image/jpeg';
//       formData.files.add(
//         MapEntry(
//           'front_image',
//           await MultipartFile.fromFile(
//             frontImage.path,
//             filename: frontImage.path.split('/').last,
//             contentType: MediaType.parse(frontMimeType),
//           ),
//         ),
//       );

//       if (backImage != null) {
//         final backMimeType = lookupMimeType(backImage.path) ?? 'image/jpeg';
//         formData.files.add(
//           MapEntry(
//             'back_image',
//             await MultipartFile.fromFile(
//               backImage.path,
//               filename: backImage.path.split('/').last,
//               contentType: MediaType.parse(backMimeType),
//             ),
//           ),
//         );
//       }

//       final response = await _dio.post(
//         '/kyc',
//         data: formData,
//         options: Options(
//           headers: {
//             'Content-Type': 'multipart/form-data',
//           },
//         ),
//       );
//       return response.data;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Add additional document to existing KYC
//   Future<Map<String, dynamic>> addDocument({
//     required String documentType,
//     required String documentNumber,
//     required File frontImage,
//     File? backImage,
//   }) async {
//     try {
//       final formData = FormData();

//       formData.fields.addAll([
//         MapEntry('document_type', documentType),
//         MapEntry('document_number', documentNumber),
//       ]);

//       final frontMimeType = lookupMimeType(frontImage.path) ?? 'image/jpeg';
//       formData.files.add(
//         MapEntry(
//           'front_image',
//           await MultipartFile.fromFile(
//             frontImage.path,
//             filename: frontImage.path.split('/').last,
//             contentType: MediaType.parse(frontMimeType),
//           ),
//         ),
//       );

//       if (backImage != null) {
//         final backMimeType = lookupMimeType(backImage.path) ?? 'image/jpeg';
//         formData.files.add(
//           MapEntry(
//             'back_image',
//             await MultipartFile.fromFile(
//               backImage.path,
//               filename: backImage.path.split('/').last,
//               contentType: MediaType.parse(backMimeType),
//             ),
//           ),
//         );
//       }

//       final response = await _dio.post(
//         '/kyc/documents',
//         data: formData,
//         options: Options(
//           headers: {
//             'Content-Type': 'multipart/form-data',
//           },
//         ),
//       );
//       return response.data;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Delete a document
//   Future<void> deleteDocument(String documentId) async {
//     try {
//       await _dio.delete('/kyc/documents/$documentId');
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Get MIME type helper
//   String getMimeType(String filePath) {
//     final extension = filePath.split('.').last.toLowerCase();
//     switch (extension) {
//       case 'jpg':
//       case 'jpeg':
//         return 'image/jpeg';
//       case 'png':
//         return 'image/png';
//       case 'gif':
//         return 'image/gif';
//       case 'webp':
//         return 'image/webp';
//       default:
//         return 'image/jpeg';
//     }
//   }
// }


















// lib/services/kyc_service.dart
import 'dart:io';
import 'package:apay/features/kyc_form/model/kyc_model.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';


class KycService {
  static const String baseUrl = 'https://api.amejpays.com/v1';
  final Dio _dio = Dio();
  final PreferencesService _prefs = PreferencesService();

  KycService() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.headers['Accept'] = 'application/json';
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _prefs.getAuthToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  // Get KYC status with documents
  Future<UserKyc> getKycStatus() async {
    try {
      final response = await _dio.get('/kyc');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['kyc'] != null) {
          return UserKyc.fromJson(data['kyc']);
        }
        return UserKyc(
          status: 'not_submitted',
          isKycVerified: false,
        );
      }
      throw Exception('Failed to load KYC status');
    } catch (e) {
      print('Error loading KYC status: $e');
      rethrow;
    }
  }

  // Get document types
  Future<List<KycDocumentType>> getDocumentTypes() async {
    try {
      final response = await _dio.get('/kyc/document-types');
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> types = response.data['document_types'] ?? [];
        return types
            .map((json) => KycDocumentType.fromJson(json))
            .where((type) => type.isActive)
            .toList();
      }
      return [];
    } catch (e) {
      print('Error loading document types: $e');
      return [
        KycDocumentType(
          code: 'citizenship',
          name: 'Citizenship',
          requiresBack: true,
          isActive: true,
          order: 1,
        ),
        KycDocumentType(
          code: 'passport',
          name: 'Passport',
          requiresBack: false,
          isActive: true,
          order: 2,
        ),
        KycDocumentType(
          code: 'national_id',
          name: 'National ID',
          requiresBack: true,
          isActive: true,
          order: 3,
        ),
        KycDocumentType(
          code: 'driving_license',
          name: 'Driving License',
          requiresBack: true,
          isActive: true,
          order: 4,
        ),
      ];
    }
  }

  // Submit KYC
  Future<Map<String, dynamic>> submitKyc({
    required String maritalStatus,
    required bool noCriminalRecords,
    required String occupation,
    required String permanentCountry,
    required String permanentProvince,
    required String permanentCity,
    required String permanentWard,
    required String permanentPostalCode,
    required String permanentStreet,
    required bool temporarySameAsPermanent,
    String? temporaryCountry,
    String? temporaryProvince,
    String? temporaryCity,
    String? temporaryWard,
    String? temporaryPostalCode,
    String? temporaryStreet,
    required File selfieFile,
    required String documentType,
    required String documentNumber,
    required File frontImage,
    File? backImage,
  }) async {
    try {
      final formData = FormData();

      // Text fields
      formData.fields.addAll([
        MapEntry('marital_status', maritalStatus),
        MapEntry('no_criminal_records', noCriminalRecords.toString()),
        MapEntry('occupation', occupation),
        MapEntry('permanent_country', permanentCountry),
        MapEntry('permanent_province', permanentProvince),
        MapEntry('permanent_city', permanentCity),
        MapEntry('permanent_ward', permanentWard),
        MapEntry('permanent_postal_code', permanentPostalCode),
        MapEntry('permanent_street', permanentStreet),
        MapEntry('temporary_same_as_permanent', temporarySameAsPermanent.toString()),
      ]);

      // Temporary address fields if not same as permanent
      if (!temporarySameAsPermanent) {
        if (temporaryCountry != null && temporaryCountry.isNotEmpty) {
          formData.fields.add(MapEntry('temporary_country', temporaryCountry));
        }
        if (temporaryProvince != null && temporaryProvince.isNotEmpty) {
          formData.fields.add(MapEntry('temporary_province', temporaryProvince));
        }
        if (temporaryCity != null && temporaryCity.isNotEmpty) {
          formData.fields.add(MapEntry('temporary_city', temporaryCity));
        }
        if (temporaryWard != null && temporaryWard.isNotEmpty) {
          formData.fields.add(MapEntry('temporary_ward', temporaryWard));
        }
        if (temporaryPostalCode != null && temporaryPostalCode.isNotEmpty) {
          formData.fields.add(MapEntry('temporary_postal_code', temporaryPostalCode));
        }
        if (temporaryStreet != null && temporaryStreet.isNotEmpty) {
          formData.fields.add(MapEntry('temporary_street', temporaryStreet));
        }
      }

      // Document type and number
      formData.fields.addAll([
        MapEntry('document_type', documentType),
        MapEntry('document_number', documentNumber),
      ]);

      // File uploads
      final selfieMimeType = lookupMimeType(selfieFile.path) ?? 'image/jpeg';
      formData.files.add(
        MapEntry(
          'selfie',
          await MultipartFile.fromFile(
            selfieFile.path,
            filename: selfieFile.path.split('/').last,
            contentType: MediaType.parse(selfieMimeType),
          ),
        ),
      );

      final frontMimeType = lookupMimeType(frontImage.path) ?? 'image/jpeg';
      formData.files.add(
        MapEntry(
          'front_image',
          await MultipartFile.fromFile(
            frontImage.path,
            filename: frontImage.path.split('/').last,
            contentType: MediaType.parse(frontMimeType),
          ),
        ),
      );

      if (backImage != null) {
        final backMimeType = lookupMimeType(backImage.path) ?? 'image/jpeg';
        formData.files.add(
          MapEntry(
            'back_image',
            await MultipartFile.fromFile(
              backImage.path,
              filename: backImage.path.split('/').last,
              contentType: MediaType.parse(backMimeType),
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/kyc',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  // Add additional document to existing KYC
  Future<Map<String, dynamic>> addDocument({
    required String documentType,
    required String documentNumber,
    required File frontImage,
    File? backImage,
  }) async {
    try {
      final formData = FormData();

      formData.fields.addAll([
        MapEntry('document_type', documentType),
        MapEntry('document_number', documentNumber),
      ]);

      final frontMimeType = lookupMimeType(frontImage.path) ?? 'image/jpeg';
      formData.files.add(
        MapEntry(
          'front_image',
          await MultipartFile.fromFile(
            frontImage.path,
            filename: frontImage.path.split('/').last,
            contentType: MediaType.parse(frontMimeType),
          ),
        ),
      );

      if (backImage != null) {
        final backMimeType = lookupMimeType(backImage.path) ?? 'image/jpeg';
        formData.files.add(
          MapEntry(
            'back_image',
            await MultipartFile.fromFile(
              backImage.path,
              filename: backImage.path.split('/').last,
              contentType: MediaType.parse(backMimeType),
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/kyc/documents',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  // Delete a document using DELETE /kyc/documents/<id>
  Future<Map<String, dynamic>> deleteDocument(String documentId) async {
    try {
      print('🗑️ [KYC] Deleting document with ID: $documentId');
      final response = await _dio.delete('/kyc/documents/$documentId');
      print('✅ [KYC] Document deleted successfully');
      print('📦 [KYC] Response: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ [KYC] Error deleting document: $e');
      if (e is DioException) {
        print('🔴 [KYC] DioException details:');
        print('  - Type: ${e.type}');
        print('  - Message: ${e.message}');
        if (e.response != null) {
          print('  - Status Code: ${e.response?.statusCode}');
          print('  - Response Data: ${e.response?.data}');
        }
      }
      rethrow;
    }
  }

  // Get MIME type helper
  String getMimeType(String filePath) {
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
}