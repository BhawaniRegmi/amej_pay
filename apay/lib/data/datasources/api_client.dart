import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  static const String baseUrl = 'https://api.amejpays.com/v1';
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';

  late final Dio _dio;
  bool _isRefreshing = false;

  Dio get dio => _dio;

  ApiClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.path == '/auth/token/refresh') {
          return handler.next(options);
        }
        final token = await _getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.requestOptions.path == '/auth/token/refresh') {
          await clearTokens();
          return handler.next(e);
        }
        if (e.response?.statusCode == 401) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            return handler.resolve(await _retry(e.requestOptions));
          }
        }
        return handler.next(e);
      },
    ));
  }

  Future<String?> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(accessTokenKey) ?? prefs.getString('token');
  }

  Future<String?> _getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(refreshTokenKey);
  }

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(accessTokenKey, accessToken);
    await prefs.setString(refreshTokenKey, refreshToken);
    await prefs.setString('token', accessToken);
  }

  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove(accessTokenKey);
    await prefs.remove(refreshTokenKey);
  }

  Future<bool> _refreshToken() async {
    if (_isRefreshing) {
      await Future.delayed(const Duration(milliseconds: 100));
      return _getAccessToken() != null;
    }
    _isRefreshing = true;

    try {
      final refreshToken = await _getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dio.post('/auth/token/refresh', data: {
        'refresh': refreshToken,
      });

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
        return true;
      }
      return false;
    } catch (e) {
      await clearTokens();
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final token = await _getAccessToken();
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

  String handleError(DioException error) {
    if (error.response != null) {
      final data = error.response?.data;
      if (data is Map) {
        return data['message'] ?? data['error'] ?? data['detail'] ?? 'Something went wrong';
      }
      return 'Something went wrong';
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout';
      case DioExceptionType.connectionError:
        return 'No internet connection';
      default:
        return 'Network error: ${error.message}';
    }
  }
}