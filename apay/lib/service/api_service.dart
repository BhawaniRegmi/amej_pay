// // lib/services/api_service.dart
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:apay/model/dashboard.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http_parser/http_parser.dart';
// import '../model/currency_conversion_model.dart';
// import 'dart:developer' as developer;

// class ApiService {
//   static const String baseUrl = 'https://api.amejpays.com/v1';
//   static const String tokenKey = 'token';
//   static const String accessTokenKey = 'access_token';
//   static const String refreshTokenKey = 'refresh_token';
//   late Dio _dio;
//   bool _isRefreshing = false;
//   final List<QueueItem> _queue = [];

//   // Singleton instance
//   static final ApiService _instance = ApiService._internal();
//   factory ApiService() => _instance;
//   ApiService._internal() {
//     _dio = Dio(
//       BaseOptions(
//         baseUrl: baseUrl,
//         connectTimeout: const Duration(seconds: 30),
//         receiveTimeout: const Duration(seconds: 30),
//         headers: {'Content-Type': 'application/json'},
//       ),
//     );

//     // Add interceptor
//     _dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) async {
//           // 🛑 Do NOT add Authorization header for the refresh endpoint
//           if (options.path == '/auth/token/refresh') {
//             print('⏩ Skipping Authorization header for refresh endpoint');
//             return handler.next(options);
//           }

//           final token = await getAccessToken();
//           if (token != null) {
//             options.headers['Authorization'] = 'Bearer $token';
//           }
//           print('📤 Request: ${options.method} ${options.path}');
//           print('📤 Headers: ${options.headers}');
//           return handler.next(options);
//         },
//         onResponse: (response, handler) {
//           print('✅ Response: ${response.statusCode} - ${response.data}');
//           return handler.next(response);
//         },
//         onError: (DioException e, handler) async {
//           print('❌ Dio Error: ${e.message}');
//           print('❌ Response data: ${e.response?.data}');

//           // 🛑 If the error is from the refresh endpoint itself, stop retrying
//           if (e.requestOptions.path == '/auth/token/refresh') {
//             print('⛔ Refresh request failed, clearing tokens and stopping.');
//             await clearTokens();
//             // Optionally navigate to login (add callback if needed)
//             return handler.next(e);
//           }

//           // Handle token expiration (401 Unauthorized)
//           if (e.response?.statusCode == 401) {
//             final refreshed = await _refreshToken();
//             if (refreshed) {
//               // Retry the original request with new token
//               return handler.resolve(await _retry(e.requestOptions));
//             } else {
//               // Refresh failed, clear tokens and broadcast session expired
//               await clearTokens();
//               _broadcastAuthEvent(AuthEvent.sessionExpired);
//               return handler.next(e);
//             }
//           }

//           return handler.next(e);
//         },
//       ),
//     );

//     // Add logging interceptor (optional, can be removed)
//     _dio.interceptors.add(
//       LogInterceptor(
//         requestBody: true,
//         responseBody: true,
//         logPrint: (object) => print(object),
//       ),
//     );
//   }

//   // ============= AUTH STATE STREAM =============
//   // Broadcast stream for global auth state events (e.g., session expired)
//   static final StreamController<AuthEvent> _authController =
//       StreamController<AuthEvent>.broadcast();

//   Stream<AuthEvent> get authEvents => _authController.stream;

//   void _broadcastAuthEvent(AuthEvent event) {
//     if (!_authController.isClosed) {
//       _authController.add(event);
//     }
//   }

//   void dispose() {
//     if (!_authController.isClosed) {
//       _authController.close();
//     }
//   }

//   // ============= TOKEN MANAGEMENT =============

//   Future<String?> getAccessToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     // Try access_token first, fallback to 'token' or 'auth_token' (used by PreferencesService)
//     return prefs.getString(accessTokenKey) ??
//         prefs.getString(tokenKey) ??
//         prefs.getString('auth_token');
//   }

//   Future<String?> getRefreshToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(refreshTokenKey);
//   }

//   Future<void> saveTokens(String accessToken, String refreshToken) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(accessTokenKey, accessToken);
//     await prefs.setString(refreshTokenKey, refreshToken);
//     // Also save under 'token' and 'auth_token' for compatibility
//     await prefs.setString(tokenKey, accessToken);
//     await prefs.setString('auth_token', accessToken);
//   }

//   Future<void> clearTokens() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(tokenKey);
//     await prefs.remove(accessTokenKey);
//     await prefs.remove(refreshTokenKey);
//     await prefs.remove('auth_token');
//     print('🔒 Tokens cleared');
//   }

//   // ============= TOKEN REFRESH =============

//   Future<bool> _refreshToken() async {
//     if (_isRefreshing) {
//       // Wait for ongoing refresh to complete
//       await Future.delayed(const Duration(milliseconds: 100));
//       return getAccessToken() != null;
//     }

//     _isRefreshing = true;

//     try {
//       final refreshToken = await getRefreshToken();
//       if (refreshToken == null) {
//         print('❌ No refresh token available');
//         return false;
//       }

//       print('🔄 Refreshing token...');
//       // The interceptor will NOT add Authorization header because of path check
//       final response = await _dio.post(
//         '/auth/token/refresh',
//         data: {'refresh': refreshToken},
//       );

//       print('📥 Refresh response: ${response.data}');

//       // Expecting { "access": "new_access_token", ... } or { "tokens": { "access": ... } }
//       String? newAccess;
//       String? newRefresh;
//       if (response.data['access'] != null) {
//         newAccess = response.data['access'];
//         newRefresh = response.data['refresh'] ?? refreshToken;
//       } else if (response.data['tokens'] != null) {
//         newAccess = response.data['tokens']['access'];
//         newRefresh = response.data['tokens']['refresh'] ?? refreshToken;
//       }

//       if (newAccess != null) {
//         await saveTokens(newAccess, newRefresh!);
//         print('✅ Token refreshed successfully');
//         return true;
//       }
//       return false;
//     } catch (e) {
//       print('❌ Token refresh failed: $e');
//       await clearTokens();
//       return false;
//     } finally {
//       _isRefreshing = false;
//     }
//   }

//   Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
//     final token = await getAccessToken();
//     final options = Options(
//       method: requestOptions.method,
//       headers: {...requestOptions.headers, 'Authorization': 'Bearer $token'},
//     );
//     return _dio.request(
//       requestOptions.path,
//       data: requestOptions.data,
//       queryParameters: requestOptions.queryParameters,
//       options: options,
//     );
//   }

//   // ============= SESSION VALIDATION =============

//   /// Validates the current session by calling the profile endpoint.
//   /// Returns true if the session is valid, false otherwise.
//   /// If the server returns 401, tokens are automatically cleared.
//   Future<bool> validateSession() async {
//     try {
//       final token = await getAccessToken();
//       if (token == null) {
//         print('🔍 [validateSession] No token found');
//         return false;
//       }

//       // Use a separate Dio instance without interceptors to avoid
//       // infinite loops during session validation.
//       final validationDio = Dio(
//         BaseOptions(
//           baseUrl: baseUrl,
//           connectTimeout: const Duration(seconds: 10),
//           receiveTimeout: const Duration(seconds: 10),
//           headers: {'Content-Type': 'application/json'},
//         ),
//       );

//       final response = await validationDio.get(
//         '/profile',
//         options: Options(headers: {'Authorization': 'Bearer $token'}),
//       );

//       if (response.statusCode == 200) {
//         print('✅ [validateSession] Session is valid');
//         return true;
//       }
//       print('⚠️ [validateSession] Unexpected status: ${response.statusCode}');
//       return false;
//     } on DioException catch (e) {
//       if (e.response?.statusCode == 401) {
//         print('🔒 [validateSession] Session expired (401)');
//         await clearTokens();
//         return false;
//       }
//       print('🌐 [validateSession] Network error: ${e.message}');
//       return false;
//     } catch (e) {
//       print('❌ [validateSession] Unexpected error: $e');
//       return false;
//     }
//   }

//   // ============= AUTHENTICATION =============

//   Future<Map<String, dynamic>> login(String email, String password) async {
//     try {
//       final response = await _dio.post(
//         '/auth/login',
//         data: {'email': email, 'password': password},
//       );

//       print('📥 Login response: ${response.data}');

//       if (response.statusCode == 200 && response.data['tokens'] != null) {
//         await saveTokens(
//           response.data['tokens']['access'],
//           response.data['tokens']['refresh'],
//         );
//       }

//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   // ============= USER PROFILE =============

//   Future<Map<String, dynamic>> getProfile() async {
//     try {
//       final response = await _dio.get('/profile');
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> updateProfile({
//     required String firstName,
//     required String middleName,
//     required String lastName,
//   }) async {
//     try {
//       final response = await _dio.put(
//         '/profile/update',
//         data: {
//           'first_name': firstName,
//           'middle_name': middleName,
//           'last_name': lastName,
//         },
//       );
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> getUserSettings() async {
//     try {
//       final response = await _dio.get('/settings');
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> updateUserSettings({
//     bool? pushNotifications,
//     bool? emailReceipts,
//     bool? darkMode,
//     bool? hideBalance,
//   }) async {
//     try {
//       final data = <String, dynamic>{};
//       if (pushNotifications != null)
//         data['push_notifications'] = pushNotifications;
//       if (emailReceipts != null) data['email_receipts'] = emailReceipts;
//       if (darkMode != null) data['dark_mode'] = darkMode;
//       if (hideBalance != null) data['hide_balance'] = hideBalance;

//       final response = await _dio.put('/settings', data: data);
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> getTransactionLimits() async {
//     try {
//       final response = await _dio.get('/settings/limits');
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> updateProfileImage(File imageFile) async {
//     try {
//       String fileName = imageFile.path.split('/').last;

//       FormData formData = FormData.fromMap({
//         'image': await MultipartFile.fromFile(
//           imageFile.path,
//           filename: fileName,
//           contentType: MediaType('image', 'jpeg'),
//         ),
//       });

//       final response = await _dio.put(
//         '/profile/update',
//         data: formData,
//         options: Options(headers: {'Content-Type': 'multipart/form-data'}),
//       );
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   // ============= PHONE NUMBERS =============

//   Future<dynamic> getPhoneNumbers() async {
//     try {
//       final response = await _dio.get('/phone');
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> addPhoneNumber(String phone) async {
//     try {
//       final response = await _dio.post('/phone', data: {'phone': phone});
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> confirmPhoneOtp(String otp) async {
//     try {
//       final response = await _dio.post('/phone/confirm', data: {'otp': otp});
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> updatePhoneNumber(
//     String oldNumber,
//     String newNumber,
//   ) async {
//     try {
//       final response = await _dio.put(
//         '/phone/update',
//         data: {'old_number': oldNumber, 'new_number': newNumber},
//       );
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   // ============= PASSWORD =============

//   Future<Map<String, dynamic>> changePassword(
//     String oldPassword,
//     String newPassword,
//     String confirmPassword,
//   ) async {
//     try {
//       final response = await _dio.post(
//         '/users/changepassword',
//         data: {
//           'old_password': oldPassword,
//           'new_password': newPassword,
//           'confirm_password': confirmPassword,
//         },
//       );
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   // ============= BANKS =============

//   Future<List<dynamic>> getBanks() async {
//     try {
//       final response = await _dio.get('/adminbanks');
//       print('✅ Banks response: ${response.data}');
//       return response.data;
//     } on DioException catch (e) {
//       print('❌ Error fetching banks: $e');
//       throw _handleError(e);
//     }
//   }

//   Future<List<dynamic>> getUserBankAccounts() async {
//     try {
//       final response = await _dio.get('/banks');
//       print('✅ User bank accounts response: ${response.data}');
//       return response.data;
//     } on DioException catch (e) {
//       print('❌ Error fetching user bank accounts: $e');
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> addBankAccount({
//     required int bank,
//     required String accountNumber,
//     required String bankType,
//     required String accountHolderName,
//     required String branchName,
//     required String branchCode,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/banks',
//         data: {
//           'bank': bank,
//           'account_number': accountNumber,
//           'bank_type': bankType,
//           'account_holder_name': accountHolderName,
//           'branch_name': branchName,
//           'branch_code': branchCode,
//         },
//       );
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> deleteBankAccount(
//     int bankId,
//     String password,
//   ) async {
//     try {
//       final response = await _dio.put(
//         '/banks/delete',
//         data: {'bank_id': bankId, 'password': password},
//       );
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   // ============= REQUESTS =============

//   Future<List<dynamic>> getRequests() async {
//     try {
//       final response = await _dio.get('/requests');
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> sendRequest({
//     required double amount,
//     required String to,
//     required String remarks,
//     required String date,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/requests',
//         data: {'amount': amount, 'to': to, 'remarks': remarks, 'date': date},
//       );
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   // ============= PAYMENTS / WALLET =============

//   Future<Map<String, dynamic>> initiatePayment({
//     required String gateway,
//     required double amount,
//     String purpose = 'wallet_load',
//   }) async {
//     try {
//       print(
//         '💰 Initiating payment: gateway=$gateway, amount=$amount, purpose=$purpose',
//       );
//       final response = await _dio.post(
//         '/payment/initiate',
//         data: {'gateway': gateway, 'amount': amount, 'purpose': purpose},
//       );

//       print('✅ Payment initiated successfully');
//       print('📦 Response: ${response.data}');
//       return response.data;
//     } on DioException catch (e) {
//       print('❌ Payment initiation failed: $e');
//       if (e.response?.statusCode == 400) {
//         final message =
//             e.response?.data['message'] ??
//             e.response?.data['detail'] ??
//             'Invalid amount or payment method';
//         throw Exception(message);
//       } else if (e.response?.statusCode == 403) {
//         throw Exception('Forbidden. Please contact support.');
//       } else if (e.response?.statusCode == 401) {
//         // Interceptor handles 401 auto-refresh. If it reaches here, refresh failed.
//         throw Exception('Session expired. Please login again.');
//       } else if (e.response?.statusCode == 501) {
//         throw Exception(
//           'Payment method unavailable. Please try another method.',
//         );
//       } else if (e.response?.statusCode == 502) {
//         throw Exception('Could not start payment, please try again.');
//       }
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> getPaymentGateways({
//     String? type,
//     String? country,
//     String? currency,
//   }) async {
//     try {
//       final queryParams = <String, dynamic>{};
//       if (type != null) queryParams['type'] = type;
//       if (country != null) queryParams['country'] = country;
//       if (currency != null) queryParams['currency'] = currency;

//       final response = await _dio.get(
//         '/payment/gateways',
//         queryParameters: queryParams,
//       );
//       return response.data;
//     } on DioException catch (e) {
//       print('❌ Failed to fetch gateways: $e');
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> verifyPayment(String orderId) async {
//     try {
//       final response = await _dio.post(
//         '/payment/verify',
//         data: {'order_id': orderId},
//       );
//       return response.data;
//     } on DioException catch (e) {
//       print('❌ Payment verification failed: $e');
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> getRecipient(String email) async {
//     try {
//       final response = await _dio.get(
//         '/recipient',
//         queryParameters: {'email': email},
//       );

//       if (response.statusCode == 200) {
//         return response.data;
//       } else {
//         throw Exception('Failed to get recipient: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
//       throw Exception('Network error: ${e.message}');
//     }
//   }

//   Future<Map<String, dynamic>> sendMoney({
//     required double amount,
//     required String to,
//     required String remarks,
//   }) async {
//     print('🚀 [sendMoney] Starting flow...');
//     print('📋 [sendMoney] Payload: amount=$amount, to=$to, remarks=$remarks');

//     try {
//       // Get auth token
//       final token = await getAccessToken();
//       if (token != null) {
//         _dio.options.headers['Authorization'] = 'Bearer $token';
//       }

//       print('📡 [sendMoney] Sending POST request to /pay...');
//       final response = await _dio.post(
//         '/pay',
//         data: {'amount': amount, 'to': to, 'remarks': remarks},
//       );

//       print(
//         '📥 [sendMoney] Response received. Status Code: ${response.statusCode}',
//       );
//       print('📦 [sendMoney] Response Data: ${response.data}');

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         print('✅ [sendMoney] Success');
//         return response.data;
//       } else if (response.statusCode == 400) {
//         final message = response.data['message'] ?? 'Payment initiation failed';
//         print('❌ [sendMoney] Failed with 400. Message: $message');
//         throw Exception(message);
//       } else {
//         print(
//           '❌ [sendMoney] Failed with Unhandled Status Code: ${response.statusCode}',
//         );
//         throw Exception('Payment initiation failed: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
//       print('⚠️ [sendMoney] Caught DioException!');
//       print('⚠️ [sendMoney] DioError Status: ${e.response?.statusCode}');
//       print('⚠️ [sendMoney] DioError Data: ${e.response?.data}');
//       print('⚠️ [sendMoney] DioError Message: ${e.message}');

//       final handledError = _handleError(e);
//       print(
//         '❌ [sendMoney] DioException mapped via _handleError: $handledError',
//       );
//       throw Exception(handledError);
//     } catch (e) {
//       print('🚨 [sendMoney] Unknown critical error: $e');
//       rethrow;
//     }
//   }

//   Future<Map<String, dynamic>> confirmPayment({
//     required String transactionId,
//     required String otp,
//   }) async {
//     print('🚀 [confirmPayment] Starting flow...');
//     print(
//       '📋 [confirmPayment] Payload: transactionId=$transactionId, otp=$otp',
//     );

//     try {
//       // Get auth token
//       final token = await getAccessToken();
//       if (token != null) {
//         _dio.options.headers['Authorization'] = 'Bearer $token';
//       }

//       print('📡 [confirmPayment] Sending PUT request to /pay/confirm...');
//       final response = await _dio.put(
//         '/pay/confirm',
//         data: {'transaction_id': transactionId, 'otp': otp},
//       );

//       print(
//         '📥 [confirmPayment] Response received. Status Code: ${response.statusCode}',
//       );
//       print('📦 [confirmPayment] Response Data: ${response.data}');

//       if (response.statusCode == 200) {
//         print('✅ [confirmPayment] Success (200)');
//         return response.data;
//       } else if (response.statusCode == 400) {
//         final message = response.data['message'] ?? 'Invalid OTP';
//         print('❌ [confirmPayment] Failed with 400. Message: $message');
//         throw Exception(message);
//       } else if (response.statusCode == 404) {
//         print(
//           '❌ [confirmPayment] Failed with 404 (Transaction not found/expired)',
//         );
//         throw Exception('Transaction not found or expired');
//       } else {
//         print(
//           '❌ [confirmPayment] Failed with Unhandled Status Code: ${response.statusCode}',
//         );
//         throw Exception('Payment confirmation failed: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
//       print('⚠️ [confirmPayment] Caught DioException!');
//       print('⚠️ [confirmPayment] DioError Status: ${e.response?.statusCode}');
//       print('⚠️ [confirmPayment] DioError Data: ${e.response?.data}');
//       print('⚠️ [confirmPayment] DioError Message: ${e.message}');

//       final handledError = _handleError(e);
//       print(
//         '❌ [confirmPayment] DioException mapped via _handleError: $handledError',
//       );
//       throw Exception(handledError);
//     } catch (e) {
//       print('🚨 [confirmPayment] Unknown critical error: $e');
//       rethrow;
//     }
//   }

//   Future<Map<String, dynamic>> validateRecipient(String email) async {
//     try {
//       final response = await _dio.get(
//         '/recipient/validate',
//         queryParameters: {'email': email},
//       );

//       if (response.statusCode == 200) {
//         return response.data;
//       } else if (response.statusCode == 404) {
//         return {'valid': false, 'message': 'User not found'};
//       }
//       throw Exception('Failed to validate recipient');
//     } on DioException catch (e) {
//       if (e.response?.statusCode == 404) {
//         return {'valid': false, 'message': 'User not found'};
//       }
//       throw Exception('Network error: ${e.message}');
//     }
//   }

//   Future<List<dynamic>> getTransactions({int? page, int? limit}) async {
//     try {
//       final queryParams = <String, dynamic>{};
//       if (page != null) queryParams['page'] = page;
//       if (limit != null) queryParams['limit'] = limit;

//       final response = await _dio.get(
//         '/transactions',
//         queryParameters: queryParams,
//       );
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   Future<Map<String, dynamic>> getWalletBalance() async {
//     try {
//       final response = await _dio.get('/wallet/balance');
//       return response.data;
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }

//   // ============= DASHBOARD =============

//   Future<DashboardModel> getDashboard() async {
//     try {
//       final token = await getAccessToken();
//       if (token == null) {
//         throw Exception('Authentication token not found');
//       }

//       final response = await _dio.get(
//         '/dashboard',
//         options: Options(headers: {'Authorization': 'Bearer $token'}),
//       );

//       print('Dashboard response status: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         return DashboardModel.fromJson(response.data);
//       } else {
//         throw Exception('Failed to load dashboard: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
//       print('Dio error: ${e.message}');
//       if (e.response != null) {
//         print('Response data: ${e.response?.data}');
//       }
//       throw Exception('Network error: ${e.message}');
//     } catch (e) {
//       print('Unexpected error: $e');
//       rethrow;
//     }
//   }


//   Future<CurrencyConversionModel> convertCurrency({
//     required String fromCurrency,
//     required String toCurrency,
//     required String amount,
//   }) async {
//     developer.log('🚀 convertCurrency() called', name: 'convertCurrency');
//     developer.log('📊 Parameters:', name: 'convertCurrency');
//     developer.log('  - From Currency: $fromCurrency', name: 'convertCurrency');
//     developer.log('  - To Currency: $toCurrency', name: 'convertCurrency');
//     developer.log('  - Amount: $amount', name: 'convertCurrency');

//     try {
//       developer.log(
//         '🔑 Step 1: Fetching access token...',
//         name: 'convertCurrency',
//       );
//       final token = await getAccessToken();

//       if (token == null) {
//         developer.log(
//           '❌ Error: Access token not found (returned null)',
//           name: 'convertCurrency',
//         );
//         throw Exception('Authentication token not found');
//       }

//       developer.log(
//         '✅ Access token retrieved successfully',
//         name: 'convertCurrency',
//       );
//       developer.log(
//         '🔑 Token preview: ${token.length > 10 ? token.substring(0, 10) : token}...',
//         name: 'convertCurrency',
//       );

//       developer.log(
//         '🌐 Step 2: Preparing API request',
//         name: 'convertCurrency',
//       );
//       developer.log('📤 Request Details:', name: 'convertCurrency');
//       developer.log('  - Endpoint: /currency/convert', name: 'convertCurrency');
//       developer.log('  - Method: POST', name: 'convertCurrency');
//       developer.log('  - From: $fromCurrency', name: 'convertCurrency');
//       developer.log('  - To: $toCurrency', name: 'convertCurrency');
//       developer.log('  - Amount: $amount', name: 'convertCurrency');
//       developer.log('  - Headers:', name: 'convertCurrency');
//       developer.log(
//         '    - Authorization: Bearer ${token.length > 10 ? token.substring(0, 10) : token}...',
//         name: 'convertCurrency',
//       );
//       developer.log(
//         '    - Content-Type: application/json',
//         name: 'convertCurrency',
//       );

//       final response = await _dio.post(
//         '/currency/convert',
//         options: Options(
//           headers: {
//             'Authorization': 'Bearer $token',
//             'Content-Type': 'application/json',
//           },
//         ),
//         data: {
//           'from_currency': fromCurrency,
//           'to_currency': toCurrency,
//           'amount': amount,
//         },
//       );

//       developer.log(
//         '📥 Step 3: API Response received',
//         name: 'convertCurrency',
//       );
//       developer.log(
//         '📊 Response Status: ${response.statusCode}',
//         name: 'convertCurrency',
//       );
//       developer.log(
//         '📄 Response Headers: ${response.headers.map}',
//         name: 'convertCurrency',
//       );

//       if (response.data != null) {
//         developer.log(
//           '📦 Response Data: ${response.data}',
//           name: 'convertCurrency',
//         );
//         developer.log(
//           '🔍 Response Data Type: ${response.data.runtimeType}',
//           name: 'convertCurrency',
//         );
//       } else {
//         developer.log('⚠️ Response data is null', name: 'convertCurrency');
//       }

//       if (response.statusCode == 200) {
//         developer.log(
//           '✅ Step 4: Conversion successful service api ********************** (Status 200)',
//           name: 'convertCurrency',
//         );

//         try {
//           final conversionModel = CurrencyConversionModel.fromJson(
//             response.data,
//           );
//           developer.log(
//             '📊 Conversion Model created successfully:',
//             name: 'convertCurrency',
//           );
//           developer.log(
//             '  - From: ${conversionModel.fromCurrency}',
//             name: 'convertCurrency',
//           );
//           developer.log(
//             '  - To: ${conversionModel.toCurrency}',
//             name: 'convertCurrency',
//           );

//           developer.log(
//             '🏁 Returning conversion model',
//             name: 'convertCurrency',
//           );
//           return conversionModel;
//         } catch (e, stackTrace) {
//           developer.log(
//             '❌ Failed to parse response data into model',
//             name: 'convertCurrency',
//           );
//           developer.log('  - Error: $e', name: 'convertCurrency');
//           developer.log(
//             '  - Raw data: ${response.data}',
//             name: 'convertCurrency',
//           );
//           developer.log(
//             '  - Stack trace: $stackTrace',
//             name: 'convertCurrency',
//           );
//           throw Exception('Failed to parse response data: $e');
//         }
//       } else {
//         developer.log(
//           '❌ Step 4: Conversion failed with non-200 status',
//           name: 'convertCurrency',
//         );
//         developer.log(
//           '  - Status Code: ${response.statusCode}',
//           name: 'convertCurrency',
//         );
//         developer.log(
//           '  - Response Data: ${response.data}',
//           name: 'convertCurrency',
//         );
//         developer.log(
//           '  - Error: Failed to convert currency: ${response.statusCode}',
//           name: 'convertCurrency',
//         );
//         throw Exception('Failed to convert currency: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
//       developer.log(
//         '💥 DioException occurred during conversion',
//         name: 'convertCurrency',
//       );
//       developer.log('📊 Error Details:', name: 'convertCurrency');
//       developer.log('  - Error Type: ${e.type}', name: 'convertCurrency');
//       developer.log('  - Error Message: ${e.message}', name: 'convertCurrency');
//       developer.log('  - Error Code: ${e.error}', name: 'convertCurrency');

//       if (e.response != null) {
//         developer.log(
//           '  - Response Status: ${e.response?.statusCode}',
//           name: 'convertCurrency',
//         );
//         developer.log(
//           '  - Response Data: ${e.response?.data}',
//           name: 'convertCurrency',
//         );
//         developer.log(
//           '  - Response Headers: ${e.response?.headers.map}',
//           name: 'convertCurrency',
//         );

//         // Handle specific HTTP status codes
//         if (e.response?.statusCode == 401) {
//           developer.log(
//             '🔐 Authentication error (401) - Token may be expired',
//             name: 'convertCurrency',
//           );
//         } else if (e.response?.statusCode == 400) {
//           developer.log(
//             '📝 Bad request (400) - Check request parameters',
//             name: 'convertCurrency',
//           );
//         } else if (e.response?.statusCode == 429) {
//           developer.log(
//             '⏰ Rate limit exceeded (429) - Too many requests',
//             name: 'convertCurrency',
//           );
//         } else if (e.response?.statusCode == 500) {
//           developer.log(
//             '🔧 Server error (500) - Internal server error',
//             name: 'convertCurrency',
//           );
//         }
//       } else {
//         developer.log(
//           '  - No response received from server',
//           name: 'convertCurrency',
//         );

//         // Handle network errors
//         if (e.type == DioExceptionType.connectionTimeout) {
//           developer.log(
//             '⏰ Connection timeout - Server not responding',
//             name: 'convertCurrency',
//           );
//         } else if (e.type == DioExceptionType.sendTimeout) {
//           developer.log(
//             '⏰ Send timeout - Request too slow',
//             name: 'convertCurrency',
//           );
//         } else if (e.type == DioExceptionType.receiveTimeout) {
//           developer.log(
//             '⏰ Receive timeout - Server response too slow',
//             name: 'convertCurrency',
//           );
//         } else if (e.type == DioExceptionType.connectionError) {
//           developer.log(
//             '📡 Connection error - Check internet connection',
//             name: 'convertCurrency',
//           );
//         } else if (e.type == DioExceptionType.cancel) {
//           developer.log('⏹️ Request was cancelled', name: 'convertCurrency');
//         }
//       }

//       developer.log(
//         '💥 Throwing exception: Network error: ${e.message}',
//         name: 'convertCurrency',
//       );
//       throw Exception('Network error: ${e.message}');
//     } catch (e, stackTrace) {
//       developer.log(
//         '💥 Unexpected exception in convertCurrency',
//         name: 'convertCurrency',
//       );
//       developer.log('📊 Exception Details:', name: 'convertCurrency');
//       developer.log(
//         '  - Exception Type: ${e.runtimeType}',
//         name: 'convertCurrency',
//       );
//       developer.log('  - Exception Message: $e', name: 'convertCurrency');
//       developer.log('📚 Stack Trace:', name: 'convertCurrency');
//       developer.log(stackTrace.toString(), name: 'convertCurrency');

//       // Check for common specific exceptions
//       if (e is TypeError) {
//         developer.log(
//           '⚠️ Type error - Possibly parsing JSON or type mismatch',
//           name: 'convertCurrency',
//         );
//       } else if (e is FormatException) {
//         developer.log(
//           '⚠️ Format error - Invalid data format in response',
//           name: 'convertCurrency',
//         );
//       }

//       developer.log('💥 Rethrowing exception: $e', name: 'convertCurrency');
//       rethrow;
//     }
//   }
//   // ============= ERROR HANDLING =============

//   String _handleError(DioException error) {
//     if (error.response != null) {
//       final data = error.response?.data;
//       if (data is Map) {
//         return data['message'] ??
//             data['error'] ??
//             data['detail'] ??
//             'Something went wrong';
//       }
//       return 'Something went wrong';
//     } else if (error.type == DioExceptionType.connectionTimeout) {
//       return 'Connection timeout';
//     } else if (error.type == DioExceptionType.receiveTimeout) {
//       return 'Receive timeout';
//     } else if (error.type == DioExceptionType.connectionError) {
//       return 'No internet connection';
//     } else {
//       return 'Network error: ${error.message}';
//     }
//   }
// }

// enum AuthEvent { sessionExpired }

// class QueueItem {
//   final Completer<Response> completer;
//   final RequestOptions requestOptions;

//   QueueItem({required this.completer, required this.requestOptions});
// }























// lib/services/api_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:apay/model/auth.dart';
import 'package:apay/model/dashboard.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http_parser/http_parser.dart';
import '../model/currency_conversion_model.dart';
import 'dart:developer' as developer;

class ApiService {
  static const String baseUrl = 'https://api.amejpays.com/v1';
  static const String tokenKey = 'token';
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  late Dio _dio;
  bool _isRefreshing = false;
  final List<QueueItem> _queue = [];

  // Singleton instance
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Add interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // 🛑 Do NOT add Authorization header for the refresh endpoint
          if (options.path == '/auth/token/refresh') {
            print('⏩ Skipping Authorization header for refresh endpoint');
            return handler.next(options);
          }

          final token = await getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          print('📤 Request: ${options.method} ${options.path}');
          print('📤 Headers: ${options.headers}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ Response: ${response.statusCode} - ${response.data}');
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          print('❌ Dio Error: ${e.message}');
          print('❌ Response data: ${e.response?.data}');

          // 🛑 If the error is from the refresh endpoint itself, stop retrying
          if (e.requestOptions.path == '/auth/token/refresh') {
            print('⛔ Refresh request failed, clearing tokens and stopping.');
            await clearTokens();
            // Optionally navigate to login (add callback if needed)
            return handler.next(e);
          }

          // Handle token expiration (401 Unauthorized)
          if (e.response?.statusCode == 401) {
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry the original request with new token
              return handler.resolve(await _retry(e.requestOptions));
            } else {
              // Refresh failed, clear tokens and broadcast session expired
              await clearTokens();
              _broadcastAuthEvent(AuthEvent.sessionExpired);
              return handler.next(e);
            }
          }

          return handler.next(e);
        },
      ),
    );

    // Add logging interceptor (optional, can be removed)
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (object) => print(object),
      ),
    );
  }

  // ============= AUTH STATE STREAM =============
  // Broadcast stream for global auth state events (e.g., session expired)
  static final StreamController<AuthEvent> _authController =
      StreamController<AuthEvent>.broadcast();

  Stream<AuthEvent> get authEvents => _authController.stream;

  void _broadcastAuthEvent(AuthEvent event) {
    if (!_authController.isClosed) {
      _authController.add(event);
    }
  }

  void dispose() {
    if (!_authController.isClosed) {
      _authController.close();
    }
  }

  // ============= TOKEN MANAGEMENT =============

  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    // Try access_token first, fallback to 'token' or 'auth_token' (used by PreferencesService)
    return prefs.getString(accessTokenKey) ??
        prefs.getString(tokenKey) ??
        prefs.getString('auth_token');
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(refreshTokenKey);
  }

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(accessTokenKey, accessToken);
    await prefs.setString(refreshTokenKey, refreshToken);
    // Also save under 'token' and 'auth_token' for compatibility
    await prefs.setString(tokenKey, accessToken);
    await prefs.setString('auth_token', accessToken);
  }

  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(accessTokenKey);
    await prefs.remove(refreshTokenKey);
    await prefs.remove('auth_token');
    
    // Also clear login response and currency data via PreferencesService
    final prefsService = PreferencesService();
    await prefsService.clearSession();
    
    print('🔒 Tokens and session data cleared');
  }

  // ============= TOKEN REFRESH =============

  Future<bool> _refreshToken() async {
    if (_isRefreshing) {
      // Wait for ongoing refresh to complete
      await Future.delayed(const Duration(milliseconds: 100));
      return getAccessToken() != null;
    }

    _isRefreshing = true;

    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) {
        print('❌ No refresh token available');
        return false;
      }

      print('🔄 Refreshing token...');
      // The interceptor will NOT add Authorization header because of path check
      final response = await _dio.post(
        '/auth/token/refresh',
        data: {'refresh': refreshToken},
      );

      print('📥 Refresh response: ${response.data}');

      // Expecting { "access": "new_access_token", ... } or { "tokens": { "access": ... } }
      String? newAccess;
      String? newRefresh;
      if (response.data['access'] != null) {
        newAccess = response.data['access'];
        newRefresh = response.data['refresh'] ?? refreshToken;
      } else if (response.data['tokens'] != null) {
        newAccess = response.data['tokens']['access'];
        newRefresh = response.data['tokens']['refresh'] ?? refreshToken;
      }

      if (newAccess != null) {
        await saveTokens(newAccess, newRefresh!);
        print('✅ Token refreshed successfully');
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Token refresh failed: $e');
      await clearTokens();
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final token = await getAccessToken();
    final options = Options(
      method: requestOptions.method,
      headers: {...requestOptions.headers, 'Authorization': 'Bearer $token'},
    );
    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  // ============= SESSION VALIDATION =============

  /// Validates the current session by calling the profile endpoint.
  /// Returns true if the session is valid, false otherwise.
  /// If the server returns 401, tokens are automatically cleared.
  Future<bool> validateSession() async {
    try {
      final token = await getAccessToken();
      if (token == null) {
        print('🔍 [validateSession] No token found');
        return false;
      }

      // Use a separate Dio instance without interceptors to avoid
      // infinite loops during session validation.
      final validationDio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final response = await validationDio.get(
        '/profile',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        print('✅ [validateSession] Session is valid');
        return true;
      }
      print('⚠️ [validateSession] Unexpected status: ${response.statusCode}');
      return false;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        print('🔒 [validateSession] Session expired (401)');
        await clearTokens();
        return false;
      }
      print('🌐 [validateSession] Network error: ${e.message}');
      return false;
    } catch (e) {
      print('❌ [validateSession] Unexpected error: $e');
      return false;
    }
  }

  // ============= AUTHENTICATION =============

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      print('📥 Login response: ${response.data}');

      if (response.statusCode == 200 && response.data['tokens'] != null) {
        // Parse the complete response
        final loginResponse = LoginResponse.fromJson(response.data);
        
        // Save tokens using both methods for compatibility
        await saveTokens(
          loginResponse.tokens.access,
          loginResponse.tokens.refresh,
        );
        
        // Save complete login response with all data
        final prefsService = PreferencesService();
        await prefsService.saveLoginResponse(loginResponse);
        
        // Also save user info separately for quick access
        await prefsService.saveUserInfo(
          userId: loginResponse.user.id.toString(),
          email: loginResponse.user.email,
          fullName: loginResponse.user.fullName,
          image: '', // Add if available
        );
        
        print('✅ Login successful - User: ${loginResponse.user.fullName}');
        print('✅ Currency rates loaded: ${loginResponse.currencyRates.rates.length} currencies');
      }

      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============= USER PROFILE =============

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get('/profile');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String firstName,
    required String middleName,
    required String lastName,
  }) async {
    try {
      final response = await _dio.put(
        '/profile/update',
        data: {
          'first_name': firstName,
          'middle_name': middleName,
          'last_name': lastName,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getUserSettings() async {
    try {
      final response = await _dio.get('/settings');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateUserSettings({
    bool? pushNotifications,
    bool? emailReceipts,
    bool? darkMode,
    bool? hideBalance,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (pushNotifications != null)
        data['push_notifications'] = pushNotifications;
      if (emailReceipts != null) data['email_receipts'] = emailReceipts;
      if (darkMode != null) data['dark_mode'] = darkMode;
      if (hideBalance != null) data['hide_balance'] = hideBalance;

      final response = await _dio.put('/settings', data: data);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getTransactionLimits() async {
    try {
      final response = await _dio.get('/settings/limits');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateProfileImage(File imageFile) async {
    try {
      String fileName = imageFile.path.split('/').last;

      FormData formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
          contentType: MediaType('image', 'jpeg'),
        ),
      });

      final response = await _dio.put(
        '/profile/update',
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============= PHONE NUMBERS =============

  Future<dynamic> getPhoneNumbers() async {
    try {
      final response = await _dio.get('/phone');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> addPhoneNumber(String phone) async {
    try {
      final response = await _dio.post('/phone', data: {'phone': phone});
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> confirmPhoneOtp(String otp) async {
    try {
      final response = await _dio.post('/phone/confirm', data: {'otp': otp});
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updatePhoneNumber(
    String oldNumber,
    String newNumber,
  ) async {
    try {
      final response = await _dio.put(
        '/phone/update',
        data: {'old_number': oldNumber, 'new_number': newNumber},
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============= PASSWORD =============

  Future<Map<String, dynamic>> changePassword(
    String oldPassword,
    String newPassword,
    String confirmPassword,
  ) async {
    try {
      final response = await _dio.post(
        '/users/changepassword',
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============= BANKS =============

  Future<List<dynamic>> getBanks() async {
    try {
      final response = await _dio.get('/adminbanks');
      print('✅ Banks response: ${response.data}');
      return response.data;
    } on DioException catch (e) {
      print('❌ Error fetching banks: $e');
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getUserBankAccounts() async {
    try {
      final response = await _dio.get('/banks');
      print('✅ User bank accounts response: ${response.data}');
      return response.data;
    } on DioException catch (e) {
      print('❌ Error fetching user bank accounts: $e');
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> addBankAccount({
    required int bank,
    required String accountNumber,
    required String bankType,
    required String accountHolderName,
    required String branchName,
    required String branchCode,
  }) async {
    try {
      final response = await _dio.post(
        '/banks',
        data: {
          'bank': bank,
          'account_number': accountNumber,
          'bank_type': bankType,
          'account_holder_name': accountHolderName,
          'branch_name': branchName,
          'branch_code': branchCode,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deleteBankAccount(
    int bankId,
    String password,
  ) async {
    try {
      final response = await _dio.put(
        '/banks/delete',
        data: {'bank_id': bankId, 'password': password},
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============= REQUESTS =============

  Future<List<dynamic>> getRequests() async {
    try {
      final response = await _dio.get('/requests');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendRequest({
    required double amount,
    required String to,
    required String remarks,
    required String date,
  }) async {
    try {
      final response = await _dio.post(
        '/requests',
        data: {'amount': amount, 'to': to, 'remarks': remarks, 'date': date},
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============= PAYMENTS / WALLET =============

  Future<Map<String, dynamic>> initiatePayment({
    required String gateway,
    required double amount,
    String purpose = 'wallet_load',
  }) async {
    try {
      print(
        '💰 Initiating payment: gateway=$gateway, amount=$amount, purpose=$purpose',
      );
      final response = await _dio.post(
        '/payment/initiate',
        data: {'gateway': gateway, 'amount': amount, 'purpose': purpose},
      );

      print('✅ Payment initiated successfully');
      print('📦 Response: ${response.data}');
      return response.data;
    } on DioException catch (e) {
      print('❌ Payment initiation failed: $e');
      if (e.response?.statusCode == 400) {
        final message =
            e.response?.data['message'] ??
            e.response?.data['detail'] ??
            'Invalid amount or payment method';
        throw Exception(message);
      } else if (e.response?.statusCode == 403) {
        throw Exception('Forbidden. Please contact support.');
      } else if (e.response?.statusCode == 401) {
        // Interceptor handles 401 auto-refresh. If it reaches here, refresh failed.
        throw Exception('Session expired. Please login again.');
      } else if (e.response?.statusCode == 501) {
        throw Exception(
          'Payment method unavailable. Please try another method.',
        );
      } else if (e.response?.statusCode == 502) {
        throw Exception('Could not start payment, please try again.');
      }
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getPaymentGateways({
    String? type,
    String? country,
    String? currency,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (type != null) queryParams['type'] = type;
      if (country != null) queryParams['country'] = country;
      if (currency != null) queryParams['currency'] = currency;

      final response = await _dio.get(
        '/payment/gateways',
        queryParameters: queryParams,
      );
      return response.data;
    } on DioException catch (e) {
      print('❌ Failed to fetch gateways: $e');
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> verifyPayment(String orderId) async {
    try {
      final response = await _dio.post(
        '/payment/verify',
        data: {'order_id': orderId},
      );
      return response.data;
    } on DioException catch (e) {
      print('❌ Payment verification failed: $e');
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getRecipient(String email) async {
    try {
      final response = await _dio.get(
        '/recipient',
        queryParameters: {'email': email},
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to get recipient: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> sendMoney({
    required double amount,
    required String to,
    required String remarks,
  }) async {
    print('🚀 [sendMoney] Starting flow...');
    print('📋 [sendMoney] Payload: amount=$amount, to=$to, remarks=$remarks');

    try {
      // Get auth token
      final token = await getAccessToken();
      if (token != null) {
        _dio.options.headers['Authorization'] = 'Bearer $token';
      }

      print('📡 [sendMoney] Sending POST request to /pay...');
      final response = await _dio.post(
        '/pay',
        data: {'amount': amount, 'to': to, 'remarks': remarks},
      );

      print(
        '📥 [sendMoney] Response received. Status Code: ${response.statusCode}',
      );
      print('📦 [sendMoney] Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ [sendMoney] Success');
        return response.data;
      } else if (response.statusCode == 400) {
        final message = response.data['message'] ?? 'Payment initiation failed';
        print('❌ [sendMoney] Failed with 400. Message: $message');
        throw Exception(message);
      } else {
        print(
          '❌ [sendMoney] Failed with Unhandled Status Code: ${response.statusCode}',
        );
        throw Exception('Payment initiation failed: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('⚠️ [sendMoney] Caught DioException!');
      print('⚠️ [sendMoney] DioError Status: ${e.response?.statusCode}');
      print('⚠️ [sendMoney] DioError Data: ${e.response?.data}');
      print('⚠️ [sendMoney] DioError Message: ${e.message}');

      final handledError = _handleError(e);
      print(
        '❌ [sendMoney] DioException mapped via _handleError: $handledError',
      );
      throw Exception(handledError);
    } catch (e) {
      print('🚨 [sendMoney] Unknown critical error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> confirmPayment({
    required String transactionId,
    required String otp,
  }) async {
    print('🚀 [confirmPayment] Starting flow...');
    print(
      '📋 [confirmPayment] Payload: transactionId=$transactionId, otp=$otp',
    );

    try {
      // Get auth token
      final token = await getAccessToken();
      if (token != null) {
        _dio.options.headers['Authorization'] = 'Bearer $token';
      }

      print('📡 [confirmPayment] Sending PUT request to /pay/confirm...');
      final response = await _dio.put(
        '/pay/confirm',
        data: {'transaction_id': transactionId, 'otp': otp},
      );

      print(
        '📥 [confirmPayment] Response received. Status Code: ${response.statusCode}',
      );
      print('📦 [confirmPayment] Response Data: ${response.data}');

      if (response.statusCode == 200) {
        print('✅ [confirmPayment] Success (200)');
        return response.data;
      } else if (response.statusCode == 400) {
        final message = response.data['message'] ?? 'Invalid OTP';
        print('❌ [confirmPayment] Failed with 400. Message: $message');
        throw Exception(message);
      } else if (response.statusCode == 404) {
        print(
          '❌ [confirmPayment] Failed with 404 (Transaction not found/expired)',
        );
        throw Exception('Transaction not found or expired');
      } else {
        print(
          '❌ [confirmPayment] Failed with Unhandled Status Code: ${response.statusCode}',
        );
        throw Exception('Payment confirmation failed: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('⚠️ [confirmPayment] Caught DioException!');
      print('⚠️ [confirmPayment] DioError Status: ${e.response?.statusCode}');
      print('⚠️ [confirmPayment] DioError Data: ${e.response?.data}');
      print('⚠️ [confirmPayment] DioError Message: ${e.message}');

      final handledError = _handleError(e);
      print(
        '❌ [confirmPayment] DioException mapped via _handleError: $handledError',
      );
      throw Exception(handledError);
    } catch (e) {
      print('🚨 [confirmPayment] Unknown critical error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> validateRecipient(String email) async {
    try {
      final response = await _dio.get(
        '/recipient/validate',
        queryParameters: {'email': email},
      );

      if (response.statusCode == 200) {
        return response.data;
      } else if (response.statusCode == 404) {
        return {'valid': false, 'message': 'User not found'};
      }
      throw Exception('Failed to validate recipient');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return {'valid': false, 'message': 'User not found'};
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<List<dynamic>> getTransactions({int? page, int? limit}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page;
      if (limit != null) queryParams['limit'] = limit;

      final response = await _dio.get(
        '/transactions',
        queryParameters: queryParams,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getWalletBalance() async {
    try {
      final response = await _dio.get('/wallet/balance');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ============= DASHBOARD =============

  Future<DashboardModel> getDashboard() async {
    try {
      final token = await getAccessToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await _dio.get(
        '/dashboard',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      print('Dashboard response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return DashboardModel.fromJson(response.data);
      } else {
        throw Exception('Failed to load dashboard: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('Dio error: ${e.message}');
      if (e.response != null) {
        print('Response data: ${e.response?.data}');
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      print('Unexpected error: $e');
      rethrow;
    }
  }

  // ============= CURRENCY CONVERSION =============

  Future<CurrencyConversionModel> convertCurrency({
    required String fromCurrency,
    required String toCurrency,
    required String amount,
  }) async {
    developer.log('🚀 convertCurrency() called', name: 'convertCurrency');
    developer.log('📊 Parameters:', name: 'convertCurrency');
    developer.log('  - From Currency: $fromCurrency', name: 'convertCurrency');
    developer.log('  - To Currency: $toCurrency', name: 'convertCurrency');
    developer.log('  - Amount: $amount', name: 'convertCurrency');

    try {
      developer.log(
        '🔑 Step 1: Fetching access token...',
        name: 'convertCurrency',
      );
      final token = await getAccessToken();

      if (token == null) {
        developer.log(
          '❌ Error: Access token not found (returned null)',
          name: 'convertCurrency',
        );
        throw Exception('Authentication token not found');
      }

      developer.log(
        '✅ Access token retrieved successfully',
        name: 'convertCurrency',
      );
      developer.log(
        '🔑 Token preview: ${token.length > 10 ? token.substring(0, 10) : token}...',
        name: 'convertCurrency',
      );

      developer.log(
        '🌐 Step 2: Preparing API request',
        name: 'convertCurrency',
      );
      developer.log('📤 Request Details:', name: 'convertCurrency');
      developer.log('  - Endpoint: /currency/convert', name: 'convertCurrency');
      developer.log('  - Method: POST', name: 'convertCurrency');
      developer.log('  - From: $fromCurrency', name: 'convertCurrency');
      developer.log('  - To: $toCurrency', name: 'convertCurrency');
      developer.log('  - Amount: $amount', name: 'convertCurrency');
      developer.log('  - Headers:', name: 'convertCurrency');
      developer.log(
        '    - Authorization: Bearer ${token.length > 10 ? token.substring(0, 10) : token}...',
        name: 'convertCurrency',
      );
      developer.log(
        '    - Content-Type: application/json',
        name: 'convertCurrency',
      );

      final response = await _dio.post(
        '/currency/convertl',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'from_currency': fromCurrency,
          'to_currency': toCurrency,
          'amount': amount,
        },
      );

      developer.log(
        '📥 Step 3: API Response received',
        name: 'convertCurrency',
      );
      developer.log(
        '📊 Response Status: ${response.statusCode}',
        name: 'convertCurrency',
      );
      developer.log(
        '📄 Response Headers: ${response.headers.map}',
        name: 'convertCurrency',
      );

      if (response.data != null) {
        developer.log(
          '📦 Response Data: ${response.data}',
          name: 'convertCurrency',
        );
        developer.log(
          '🔍 Response Data Type: ${response.data.runtimeType}',
          name: 'convertCurrency',
        );
      } else {
        developer.log('⚠️ Response data is null', name: 'convertCurrency');
      }

      if (response.statusCode == 200) {
        developer.log(
          '✅ Step 4: Conversion successful (Status 200)',
          name: 'convertCurrency',
        );

        try {
          final conversionModel = CurrencyConversionModel.fromJson(
            response.data,
          );
          developer.log(
            '📊 Conversion Model created successfully:',
            name: 'convertCurrency',
          );
          developer.log(
            '  - From: ${conversionModel.fromCurrency}',
            name: 'convertCurrency',
          );
          developer.log(
            '  - To: ${conversionModel.toCurrency}',
            name: 'convertCurrency',
          );

          developer.log(
            '🏁 Returning conversion model',
            name: 'convertCurrency',
          );
          return conversionModel;
        } catch (e, stackTrace) {
          developer.log(
            '❌ Failed to parse response data into model',
            name: 'convertCurrency',
          );
          developer.log('  - Error: $e', name: 'convertCurrency');
          developer.log(
            '  - Raw data: ${response.data}',
            name: 'convertCurrency',
          );
          developer.log(
            '  - Stack trace: $stackTrace',
            name: 'convertCurrency',
          );
          throw Exception('Failed to parse response data: $e');
        }
      } else {
        developer.log(
          '❌ Step 4: Conversion failed with non-200 status',
          name: 'convertCurrency',
        );
        developer.log(
          '  - Status Code: ${response.statusCode}',
          name: 'convertCurrency',
        );
        developer.log(
          '  - Response Data: ${response.data}',
          name: 'convertCurrency',
        );
        developer.log(
          '  - Error: Failed to convert currency: ${response.statusCode}',
          name: 'convertCurrency',
        );
        throw Exception('Failed to convert currency: ${response.statusCode}');
      }
    } on DioException catch (e) {
      developer.log(
        '💥 DioException occurred during conversion',
        name: 'convertCurrency',
      );
      developer.log('📊 Error Details:', name: 'convertCurrency');
      developer.log('  - Error Type: ${e.type}', name: 'convertCurrency');
      developer.log('  - Error Message: ${e.message}', name: 'convertCurrency');
      developer.log('  - Error Code: ${e.error}', name: 'convertCurrency');

      if (e.response != null) {
        developer.log(
          '  - Response Status: ${e.response?.statusCode}',
          name: 'convertCurrency',
        );
        developer.log(
          '  - Response Data: ${e.response?.data}',
          name: 'convertCurrency',
        );
        developer.log(
          '  - Response Headers: ${e.response?.headers.map}',
          name: 'convertCurrency',
        );

        // Handle specific HTTP status codes
        if (e.response?.statusCode == 401) {
          developer.log(
            '🔐 Authentication error (401) - Token may be expired',
            name: 'convertCurrency',
          );
        } else if (e.response?.statusCode == 400) {
          developer.log(
            '📝 Bad request (400) - Check request parameters',
            name: 'convertCurrency',
          );
        } else if (e.response?.statusCode == 429) {
          developer.log(
            '⏰ Rate limit exceeded (429) - Too many requests',
            name: 'convertCurrency',
          );
        } else if (e.response?.statusCode == 500) {
          developer.log(
            '🔧 Server error (500) - Internal server error',
            name: 'convertCurrency',
          );
        }
      } else {
        developer.log(
          '  - No response received from server',
          name: 'convertCurrency',
        );

        // Handle network errors
        if (e.type == DioExceptionType.connectionTimeout) {
          developer.log(
            '⏰ Connection timeout - Server not responding',
            name: 'convertCurrency',
          );
        } else if (e.type == DioExceptionType.sendTimeout) {
          developer.log(
            '⏰ Send timeout - Request too slow',
            name: 'convertCurrency',
          );
        } else if (e.type == DioExceptionType.receiveTimeout) {
          developer.log(
            '⏰ Receive timeout - Server response too slow',
            name: 'convertCurrency',
          );
        } else if (e.type == DioExceptionType.connectionError) {
          developer.log(
            '📡 Connection error - Check internet connection',
            name: 'convertCurrency',
          );
        } else if (e.type == DioExceptionType.cancel) {
          developer.log('⏹️ Request was cancelled', name: 'convertCurrency');
        }
      }

      developer.log(
        '💥 Throwing exception: Network error: ${e.message}',
        name: 'convertCurrency',
      );
      throw Exception('Network error: ${e.message}');
    } catch (e, stackTrace) {
      developer.log(
        '💥 Unexpected exception in convertCurrency',
        name: 'convertCurrency',
      );
      developer.log('📊 Exception Details:', name: 'convertCurrency');
      developer.log(
        '  - Exception Type: ${e.runtimeType}',
        name: 'convertCurrency',
      );
      developer.log('  - Exception Message: $e', name: 'convertCurrency');
      developer.log('📚 Stack Trace:', name: 'convertCurrency');
      developer.log(stackTrace.toString(), name: 'convertCurrency');

      // Check for common specific exceptions
      if (e is TypeError) {
        developer.log(
          '⚠️ Type error - Possibly parsing JSON or type mismatch',
          name: 'convertCurrency',
        );
      } else if (e is FormatException) {
        developer.log(
          '⚠️ Format error - Invalid data format in response',
          name: 'convertCurrency',
        );
      }

      developer.log('💥 Rethrowing exception: $e', name: 'convertCurrency');
      rethrow;
    }
  }

  // ============= CURRENCY RATES HELPER =============
  
  /// Get currency rates from the stored login response
  Future<CurrencyRates?> getCurrencyRates() async {
    try {
      final prefsService = PreferencesService();
      return await prefsService.getCurrencyRates();
    } catch (e) {
      print('❌ Error getting currency rates: $e');
      return null;
    }
  }

  /// Get a specific currency rate by code
  Future<CurrencyRate?> getCurrencyRate(String code) async {
    try {
      final prefsService = PreferencesService();
      return await prefsService.getCurrencyRate(code);
    } catch (e) {
      print('❌ Error getting currency rate for $code: $e');
      return null;
    }
  }

  /// Get all supported currencies
  Future<List<CurrencyRate>> getSupportedCurrencies() async {
    try {
      final prefsService = PreferencesService();
      return await prefsService.getSupportedCurrencies();
    } catch (e) {
      print('❌ Error getting supported currencies: $e');
      return [];
    }
  }

  // ============= ERROR HANDLING =============

  String _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response?.data;
      if (data is Map) {
        return data['message'] ??
            data['error'] ??
            data['detail'] ??
            'Something went wrong';
      }
      return 'Something went wrong';
    } else if (error.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      return 'Receive timeout';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'No internet connection';
    } else {
      return 'Network error: ${error.message}';
    }
  }
}

enum AuthEvent { sessionExpired }

class QueueItem {
  final Completer<Response> completer;
  final RequestOptions requestOptions;

  QueueItem({required this.completer, required this.requestOptions});
}