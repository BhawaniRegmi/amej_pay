import 'package:apay/domain/entities/dashboard_entity.dart';
import 'package:apay/domain/entities/profile_entity.dart';
import 'package:apay/domain/entities/transaction_entity.dart';
import 'package:dio/dio.dart';
import '../datasources/api_client.dart';

class WalletRepository {
  final ApiClient _apiClient = ApiClient();

  Future<DashboardEntity> getDashboard({bool forceRefresh = false}) async {
    try {
      final response = await _apiClient.dio.get('/dashboard');
      if (response.statusCode == 200) {
        return DashboardEntity.fromJson(response.data);
      }
      throw Exception('Failed to load dashboard');
    } on DioException catch (e) {
      throw Exception(_apiClient.handleError(e));
    }
  }

  Future<List<TransactionEntity>> getTransactions({int? page, int? limit}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page;
      if (limit != null) queryParams['limit'] = limit;

      final response = await _apiClient.dio.get('/transactions', queryParameters: queryParams);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((e) => TransactionEntity.fromJson(e)).toList();
      }
      throw Exception('Failed to load transactions');
    } on DioException catch (e) {
      throw Exception(_apiClient.handleError(e));
    }
  }

  Future<double> getWalletBalance() async {
    try {
      final response = await _apiClient.dio.get('/wallet/balance');
      if (response.statusCode == 200) {
        return (response.data['balance'] ?? 0).toDouble();
      }
      throw Exception('Failed to load balance');
    } on DioException catch (e) {
      throw Exception(_apiClient.handleError(e));
    }
  }

  Future<ProfileEntity> getProfile() async {
    try {
      final response = await _apiClient.dio.get('/profile');
      if (response.statusCode == 200) {
        return ProfileEntity.fromJson(response.data);
      }
      throw Exception('Failed to load profile');
    } on DioException catch (e) {
      throw Exception(_apiClient.handleError(e));
    }
  }
}