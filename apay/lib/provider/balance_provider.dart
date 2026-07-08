// lib/provider/balance_provider.dart
import 'package:flutter/material.dart';
import 'package:apay/model/profile_model.dart';

class BalanceProvider extends ChangeNotifier {
  static final BalanceProvider _instance = BalanceProvider._internal();
  factory BalanceProvider() => _instance;
  BalanceProvider._internal();

  double _balance = 0.0;
  String _currencyCode = 'USD';
  String _currencySymbol = '\$';
  bool _isLoading = false;
  ProfileModel? _profileData;

  double get balance => _balance;
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  bool get isLoading => _isLoading;
  ProfileModel? get profileData => _profileData;

  void setProfile(ProfileModel profile) {
    _profileData = profile;
    _balance = profile.coins;
    _isLoading = false;
    notifyListeners();
  }

  void setBalance(double balance) {
    _balance = balance;
    notifyListeners();
  }

  void setCurrency(String code, String symbol) {
    _currencyCode = code;
    _currencySymbol = symbol;
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clear() {
    _balance = 0.0;
    _currencyCode = 'USD';
    _currencySymbol = '\$';
    _profileData = null;
    notifyListeners();
  }
}
