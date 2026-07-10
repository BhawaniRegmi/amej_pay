// // lib/services/mpin_service.dart
// import 'dart:convert';
// import 'dart:developer' as developer;
// import 'package:apay/model/mpin_model.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';

// class MpinService {
//   static const String baseUrl = 'https://api.amejpays.com/v1';
//   static const String tokenKey = 'token';

//   // Helper method to get token from SharedPreferences
//   Future<String?> _getToken() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString(tokenKey);
//       developer.log(
//         '🔑 Token retrieved: ${token != null ? 'Present (hidden)' : 'Not found'}',
//       );
//       return token;
//     } catch (e) {
//       developer.log('❌ Error retrieving token: $e');
//       return null;
//     }
//   }

//   // Helper method to get headers with token
//   Future<Map<String, String>> _getHeaders() async {
//     final token = await _getToken();
//     final headers = {'Content-Type': 'application/json'};

//     if (token != null && token.isNotEmpty) {
//       headers['Authorization'] = 'Bearer $token';
//       developer.log('🔐 Authorization header added');
//     } else {
//       developer.log('⚠️ No token found - Authorization header not added');
//     }

//     return headers;
//   }

//   Future<MpinStatusResponse> checkMpinStatus() async {
//     try {
//       final url = Uri.parse('$baseUrl/mpin');
//       final headers = await _getHeaders();

//       developer.log('🚀 GET Request to: $url');
//       developer.log(
//         '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
//       );

//       final response = await http.get(url, headers: headers);

//       developer.log('📩 Response Code [GET /mpin]: ${response.statusCode}');
//       developer.log('📦 Response Body [GET /mpin]: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return MpinStatusResponse.fromJson(data);
//       } else if (response.statusCode == 401) {
//         throw Exception('Unauthorized: Invalid or expired token');
//       } else {
//         throw Exception('Failed to check MPIN status: ${response.statusCode}');
//       }
//     } catch (e) {
//       developer.log('❌ Error in checkMpinStatus: $e');
//       throw Exception('Error: $e');
//     }
//   }

//   Future<MpinSetResponse> setMpin({
//     required String password,
//     required String mpin,
//     required String confirmMpin,
//   }) async {
//     try {
//       final url = Uri.parse('$baseUrl/mpin/set');
//       final headers = await _getHeaders();
//       final body = {
//         'password': password,
//         'mpin': mpin,
//         'confirm_mpin': confirmMpin,
//       };

//       developer.log('🚀 POST Request to: $url');
//       developer.log(
//         '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
//       );
//       developer.log('📝 Request Body [setMpin]: ${json.encode(body)}');

//       final response = await http.post(
//         url,
//         headers: headers,
//         body: json.encode(body),
//       );

//       developer.log(
//         '📩 Response Code [POST /mpin/set]: ${response.statusCode}',
//       );
//       developer.log('📦 Response Body [POST /mpin/set]: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return MpinSetResponse.fromJson(data);
//       } else if (response.statusCode == 401) {
//         throw Exception('Unauthorized: Invalid or expired token');
//       } else {
//         throw Exception('Failed to set MPIN: ${response.statusCode}');
//       }
//     } catch (e) {
//       developer.log('❌ Error in setMpin: $e');
//       throw Exception('Error: $e');
//     }
//   }

//   Future<MpinChangeResponse> changeMpin({
//     required String oldMpin,
//     required String newMpin,
//     required String confirmMpin,
//   }) async {
//     try {
//       final url = Uri.parse('$baseUrl/mpin/change');
//       final headers = await _getHeaders();
//       final body = {
//         'old_mpin': oldMpin,
//         'mpin': newMpin,
//         'confirm_mpin': confirmMpin,
//       };

//       developer.log('🚀 POST Request to: $url');
//       developer.log(
//         '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
//       );
//       developer.log('📝 Request Body [changeMpin]: ${json.encode(body)}');

//       final response = await http.post(
//         url,
//         headers: headers,
//         body: json.encode(body),
//       );

//       developer.log(
//         '📩 Response Code [POST /mpin/change]: ${response.statusCode}',
//       );
//       developer.log('📦 Response Body [POST /mpin/change]: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return MpinChangeResponse.fromJson(data);
//       } else if (response.statusCode == 401) {
//         throw Exception('Unauthorized: Invalid or expired token');
//       } else {
//         throw Exception('Failed to change MPIN: ${response.statusCode}');
//       }
//     } catch (e) {
//       developer.log('❌ Error in changeMpin: $e');
//       throw Exception('Error: $e');
//     }
//   }

//   Future<MpinVerifyResponse> verifyMpin(String mpin) async {
//     try {
//       final url = Uri.parse('$baseUrl/mpin/verify');
//       final headers = await _getHeaders();
//       final body = {'mpin': mpin};

//       developer.log('🚀 POST Request to: $url');
//       developer.log(
//         '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
//       );
//       developer.log('📝 Request Body [verifyMpin]: ${json.encode(body)}');

//       final response = await http.post(
//         url,
//         headers: headers,
//         body: json.encode(body),
//       );

//       developer.log(
//         '📩 Response Code [POST /mpin/verify]: ${response.statusCode}',
//       );
//       developer.log('📦 Response Body [POST /mpin/verify]: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return MpinVerifyResponse.fromJson(data);
//       } else {
//         throw Exception('Failed to verify MPIN: ${response.statusCode}');
//       }
//     } catch (e) {
//       developer.log('❌ Error in verifyMpin: $e');
//       throw Exception('Error: $e');
//     }
//   }

//   // Optional: Method to check if token exists
//   Future<bool> hasToken() async {
//     final token = await _getToken();
//     return token != null && token.isNotEmpty;
//   }

//   // Optional: Method to clear token if needed
//   Future<void> clearToken() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove(tokenKey);
//       developer.log('🗑️ Token cleared from SharedPreferences');
//     } catch (e) {
//       developer.log('❌ Error clearing token: $e');
//     }
//   }
// }

// // lib/services/mpin_service.dart
// import 'dart:convert';
// import 'dart:developer' as developer;
// import 'package:apay/model/mpin_model.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';

// class MpinService {
//   static const String baseUrl = 'https://api.amejpays.com/v1';
//   static const String tokenKey = 'token';

//   // Helper method to get token from SharedPreferences
//   Future<String?> _getToken() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString(tokenKey);
//       developer.log(
//         '🔑 Token retrieved: ${token != null ? 'Present (hidden)' : 'Not found'}',
//       );
//       return token;
//     } catch (e) {
//       developer.log('❌ Error retrieving token: $e');
//       return null;
//     }
//   }

//   // Helper method to get headers with token
//   Future<Map<String, String>> _getHeaders() async {
//     final token = await _getToken();
//     final headers = {'Content-Type': 'application/json'};

//     if (token != null && token.isNotEmpty) {
//       headers['Authorization'] = 'Bearer $token';
//       developer.log('🔐 Authorization header added');
//     } else {
//       developer.log('⚠️ No token found - Authorization header not added');
//     }

//     return headers;
//   }

//   Future<MpinStatusResponse> checkMpinStatus() async {
//     try {
//       final url = Uri.parse('$baseUrl/mpin');
//       final headers = await _getHeaders();

//       developer.log('🚀 GET Request to: $url');
//       developer.log(
//         '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
//       );

//       final response = await http.get(url, headers: headers);

//       developer.log('📩 Response Code [GET /mpin]: ${response.statusCode}');
//       developer.log('📦 Response Body [GET /mpin]: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return MpinStatusResponse.fromJson(data);
//       } else if (response.statusCode == 401) {
//         throw Exception('Unauthorized: Invalid or expired token');
//       } else {
//         throw Exception('Failed to check MPIN status: ${response.statusCode}');
//       }
//     } catch (e) {
//       developer.log('❌ Error in checkMpinStatus: $e');
//       throw Exception('Error: $e');
//     }
//   }

//   Future<MpinSetResponse> setMpin({
//     required String password,
//     required String mpin,
//     required String confirmMpin,
//   }) async {
//     try {
//       final url = Uri.parse('$baseUrl/mpin/set');
//       final headers = await _getHeaders();
//       final body = {
//         'password': password,
//         'mpin': mpin,
//         'confirm_mpin': confirmMpin,
//       };

//       developer.log('🚀 POST Request to: $url');
//       developer.log(
//         '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
//       );
//       developer.log('📝 Request Body [setMpin]: ${json.encode(body)}');

//       final response = await http.post(
//         url,
//         headers: headers,
//         body: json.encode(body),
//       );

//       developer.log(
//         '📩 Response Code [POST /mpin/set]: ${response.statusCode}',
//       );
//       developer.log('📦 Response Body [POST /mpin/set]: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return MpinSetResponse.fromJson(data);
//       } else if (response.statusCode == 401) {
//         throw Exception('Unauthorized: Invalid or expired token');
//       } else {
//         throw Exception('Failed to set MPIN: ${response.statusCode}');
//       }
//     } catch (e) {
//       developer.log('❌ Error in setMpin: $e');
//       throw Exception('Error: $e');
//     }
//   }

//   Future<MpinChangeResponse> changeMpin({
//     required String oldMpin,
//     required String newMpin,
//     required String confirmMpin,
//   }) async {
//     try {
//       final url = Uri.parse('$baseUrl/mpin/change');
//       final headers = await _getHeaders();
//       final body = {
//         'old_mpin': oldMpin,
//         'mpin': newMpin,
//         'confirm_mpin': confirmMpin,
//       };

//       developer.log('🚀 POST Request to: $url');
//       developer.log(
//         '📋 Headers: ${headers.keys.map((k) => '$k: ${k == 'Authorization' ? 'Bearer [HIDDEN]' : headers[k]}')}',
//       );
//       developer.log('📝 Request Body [changeMpin]: ${json.encode(body)}');

//       final response = await http.post(
//         url,
//         headers: headers,
//         body: json.encode(body),
//       );

//       developer.log(
//         '📩 Response Code [POST /mpin/change]: ${response.statusCode}',
//       );
//       developer.log('📦 Response Body [POST /mpin/change]: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return MpinChangeResponse.fromJson(data);
//       } else if (response.statusCode == 401) {
//         throw Exception('Unauthorized: Invalid or expired token');
//       } else {
//         throw Exception('Failed to change MPIN: ${response.statusCode}');
//       }
//     } catch (e) {
//       developer.log('❌ Error in changeMpin: $e');
//       throw Exception('Error: $e');
//     }
//   }

//   // Optional: Method to check if token exists
//   Future<bool> hasToken() async {
//     final token = await _getToken();
//     return token != null && token.isNotEmpty;
//   }

//   // Optional: Method to clear token if needed
//   Future<void> clearToken() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove(tokenKey);
//       developer.log('🗑️ Token cleared from SharedPreferences');
//     } catch (e) {
//       developer.log('❌ Error clearing token: $e');
//     }
//   }
// }






// lib/services/mpin_service.dart
import 'dart:developer' as developer;
import 'package:apay/model/mpin_model.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:dio/dio.dart';

class MpinService {
  static const String baseUrl = 'https://api.amejpays.com/v1';
  
  late final Dio _dio;
  final PreferencesService _prefsService = PreferencesService();
  String? _cachedToken;
  
  MpinService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
      // Don't throw on any status code - we'll handle it manually
      validateStatus: (status) => status != null && status < 500,
    ));
    
    // Add interceptor to automatically add token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Get token before each request
        final token = await _getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
          developer.log('🔐 Authorization header added to request: ${options.path}');
        } else {
          developer.log('⚠️ No token found - Authorization header not added');
        }
        
        // Log request details
        developer.log('🚀 ${options.method} Request to: ${options.baseUrl}${options.path}');
        if (options.data != null) {
          developer.log('📝 Request Body: ${options.data}');
        }
        
        return handler.next(options);
      },
      onResponse: (response, handler) {
        developer.log('📩 Response [${response.statusCode}] ${response.requestOptions.path}');
        developer.log('📦 Response Data: ${response.data}');
        return handler.next(response);
      },
      onError: (error, handler) {
        developer.log('❌ Dio Error: ${error.message}');
        if (error.response != null) {
          developer.log('📩 Error Response: ${error.response?.statusCode} - ${error.response?.data}');
        }
        return handler.next(error);
      },
    ));
  }

  // Helper method to get token from PreferencesService with caching
  Future<String?> _getToken() async {
    try {
      // Return cached token if available
      if (_cachedToken != null && _cachedToken!.isNotEmpty) {
        return _cachedToken;
      }
      
      final token = await _prefsService.getAuthToken();
      
      if (token != null && token.isNotEmpty) {
        _cachedToken = token;
        developer.log('🔑 Token retrieved and cached from PreferencesService');
      } else {
        developer.log('⚠️ No token found in PreferencesService');
      }
      
      return token;
    } catch (e) {
      developer.log('❌ Error retrieving token: $e');
      return null;
    }
  }

  // Refresh token cache
  Future<void> refreshToken() async {
    _cachedToken = null;
    await _getToken();
  }

  // Check MPIN status
  Future<MpinStatusResponse> checkMpinStatus() async {
    try {
      final response = await _dio.get('/mpin');
      
      developer.log('📩 Response Status: ${response.statusCode}');
      developer.log('📦 Response Data: ${response.data}');
      
      if (response.statusCode == 200) {
        return MpinStatusResponse.fromJson(response.data);
      } else if (response.statusCode == 401) {
        final errorData = response.data as Map<String, dynamic>?;
        final message = errorData?['detail'] ?? 'Authentication credentials were not provided.';
        throw Exception('Unauthorized: $message');
      } else {
        throw Exception('Failed to check MPIN status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      developer.log('❌ DioException in checkMpinStatus: $e');
      if (e.response?.statusCode == 401) {
        final errorData = e.response?.data as Map<String, dynamic>?;
        final message = errorData?['detail'] ?? 'Authentication credentials were not provided.';
        throw Exception('Unauthorized: $message');
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      developer.log('❌ Error in checkMpinStatus: $e');
      throw Exception('Error: $e');
    }
  }

  // Set MPIN (first-time setup or reset)
  Future<MpinSetResponse> setMpin({
    required String password,
    required String mpin,
    required String confirmMpin,
  }) async {
    try {
      final body = {
        'password': password,
        'mpin': mpin,
        'confirm_mpin': confirmMpin,
      };

      final response = await _dio.post(
        '/mpin/set',
        data: body,
      );

      developer.log('📩 Response Status: ${response.statusCode}');
      developer.log('📦 Response Data: ${response.data}');

      if (response.statusCode == 200) {
        return MpinSetResponse.fromJson(response.data);
      } else if (response.statusCode == 401) {
        final errorData = response.data as Map<String, dynamic>?;
        final message = errorData?['detail'] ?? 'Authentication credentials were not provided.';
        throw Exception('Unauthorized: $message');
      } else if (response.statusCode == 400) {
        final errorData = response.data as Map<String, dynamic>?;
        final message = errorData?['message'] ?? 'Validation error';
        throw Exception(message);
      } else {
        throw Exception('Failed to set MPIN: ${response.statusCode}');
      }
    } on DioException catch (e) {
      developer.log('❌ DioException in setMpin: $e');
      if (e.response?.statusCode == 401) {
        final errorData = e.response?.data as Map<String, dynamic>?;
        final message = errorData?['detail'] ?? 'Authentication credentials were not provided.';
        throw Exception('Unauthorized: $message');
      }
      if (e.response?.statusCode == 400) {
        final errorData = e.response?.data as Map<String, dynamic>?;
        final message = errorData?['message'] ?? 'Validation error';
        throw Exception(message);
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      developer.log('❌ Error in setMpin: $e');
      throw Exception('Error: $e');
    }
  }

  // Change MPIN (authorized by current MPIN)
  Future<MpinChangeResponse> changeMpin({
    required String oldMpin,
    required String newMpin,
    required String confirmMpin,
  }) async {
    try {
      final body = {
        'old_mpin': oldMpin,
        'mpin': newMpin,
        'confirm_mpin': confirmMpin,
      };

      final response = await _dio.post(
        '/mpin/change',
        data: body,
      );

      developer.log('📩 Response Status: ${response.statusCode}');
      developer.log('📦 Response Data: ${response.data}');

      if (response.statusCode == 200) {
        return MpinChangeResponse.fromJson(response.data);
      } else if (response.statusCode == 401) {
        // Check if it's an authentication error or incorrect MPIN error
        final errorData = response.data as Map<String, dynamic>?;
        final message = errorData?['message'] ?? '';
        
        // If the error message contains "Current MPIN is incorrect", throw it as a regular error
        if (message.contains('Current MPIN is incorrect')) {
          throw Exception(message);
        }
        
        // Otherwise, it's an authentication error
        throw Exception('Unauthorized: ${errorData?['detail'] ?? 'Authentication credentials were not provided.'}');
      } else if (response.statusCode == 400) {
        final errorData = response.data as Map<String, dynamic>?;
       // final message = errorData?['message'] ?? 'Validation error';
        // throw Exception(message);
        throw Exception(errorData);
      } else {
        throw Exception('Failed to change MPIN: ${response.statusCode}');
      }
    } on DioException catch (e) {
      developer.log('❌ DioException in changeMpin: $e');
      if (e.response?.statusCode == 401) {
        final errorData = e.response?.data as Map<String, dynamic>?;
        final message = errorData?['message'] ?? '';
        
        if (message.contains('Current MPIN is incorrect')) {
          throw Exception(message);
        }
        throw Exception('Unauthorized: ${errorData?['detail'] ?? 'Authentication credentials were not provided.'}');
      }
      if (e.response?.statusCode == 400) {
        final errorData = e.response?.data as Map<String, dynamic>?;
        final message = errorData?['message'] ?? 'Validation error';
        throw Exception(message);
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      developer.log('❌ Error in changeMpin: $e');
      throw Exception('Error: $e');
    }
  }

  // Verify MPIN (check if MPIN is correct without changing state)
  Future<MpinVerifyResponse> verifyMpin({
    required String mpin,
  }) async {
    try {
      final body = {
        'mpin': mpin,
      };

      final response = await _dio.post(
        '/mpin/verify',
        data: body,
      );

      developer.log('📩 Response Status: ${response.statusCode}');
      developer.log('📦 Response Data: ${response.data}');

      if (response.statusCode == 200) {
        return MpinVerifyResponse.fromJson(response.data);
      } else if (response.statusCode == 401) {
        final errorData = response.data as Map<String, dynamic>?;
        final message = errorData?['detail'] ?? 'Authentication credentials were not provided.';
        throw Exception('Unauthorized: $message');
      } else if (response.statusCode == 400) {
        final errorData = response.data as Map<String, dynamic>?;
        final message = errorData?['message'] ?? 'Validation error';
        throw Exception(message);
      } else {
        throw Exception('Failed to verify MPIN: ${response.statusCode}');
      }
    } on DioException catch (e) {
      developer.log('❌ DioException in verifyMpin: $e');
      if (e.response?.statusCode == 401) {
        final errorData = e.response?.data as Map<String, dynamic>?;
        final message = errorData?['detail'] ?? 'Authentication credentials were not provided.';
        throw Exception('Unauthorized: $message');
      }
      if (e.response?.statusCode == 400) {
        final errorData = e.response?.data as Map<String, dynamic>?;
        final message = errorData?['message'] ?? 'Validation error';
        throw Exception(message);
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      developer.log('❌ Error in verifyMpin: $e');
      throw Exception('Error: $e');
    }
  }

  // Optional: Method to check if token exists
  Future<bool> hasToken() async {
    final token = await _getToken();
    return token != null && token.isNotEmpty;
  }

  // Optional: Method to clear token if needed
  Future<void> clearToken() async {
    try {
      _cachedToken = null;
      await _prefsService.clearSession();
      developer.log('🗑️ Token cleared from PreferencesService');
    } catch (e) {
      developer.log('❌ Error clearing token: $e');
    }
  }
  
  // Test method to verify token
  Future<void> testToken() async {
    final token = await _getToken();
    if (token != null) {
      developer.log('🔑 Token present: ${token.substring(0, token.length > 10 ? 10 : token.length)}...');
      developer.log('📝 Token length: ${token.length}');
    } else {
      developer.log('🔑 No token found');
    }
  }
}