import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  static const String _dashboardKey = 'cached_dashboard';
  static const String _profileKey = 'cached_profile';
  static const String _transactionsKey = 'cached_transactions';
  static const String _cacheTimestampKey = 'cache_timestamp';
  static const Duration _cacheValidDuration = Duration(minutes: 5);

  Future<void> init() async {
    await SharedPreferences.getInstance();
  }

  Future<void> _saveCache(String key, dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(data);
    await prefs.setString(key, jsonString);
    await prefs.setInt('${key}_timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  Future<dynamic> _getCache(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt('${key}_timestamp');

    if (timestamp == null) return null;

    final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;
    if (cacheAge > _cacheValidDuration.inMilliseconds) {
      return null;
    }

    final jsonString = prefs.getString(key);
    if (jsonString == null) return null;

    return jsonDecode(jsonString);
  }

  Future<void> cacheDashboard(Map<String, dynamic> data) async {
    await _saveCache(_dashboardKey, data);
  }

  Future<Map<String, dynamic>?> getCachedDashboard() async {
    final data = await _getCache(_dashboardKey);
    return data as Map<String, dynamic>?;
  }

  Future<void> cacheProfile(Map<String, dynamic> data) async {
    await _saveCache(_profileKey, data);
  }

  Future<Map<String, dynamic>?> getCachedProfile() async {
    final data = await _getCache(_profileKey);
    return data as Map<String, dynamic>?;
  }

  Future<void> cacheTransactions(List<dynamic> data) async {
    await _saveCache(_transactionsKey, data);
  }

  Future<List<dynamic>?> getCachedTransactions() async {
    final data = await _getCache(_transactionsKey);
    return data as List<dynamic>?;
  }

  Future<void> clearAllCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dashboardKey);
    await prefs.remove(_profileKey);
    await prefs.remove(_transactionsKey);
    await prefs.remove('${_dashboardKey}_timestamp');
    await prefs.remove('${_profileKey}_timestamp');
    await prefs.remove('${_transactionsKey}_timestamp');
  }
}