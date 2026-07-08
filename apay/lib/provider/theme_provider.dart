// lib/provider/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:apay/utils/app_theme.dart';
import 'package:flutter/services.dart';

class ThemeProvider extends ChangeNotifier {
  static final ThemeProvider _instance = ThemeProvider._internal();
  factory ThemeProvider() => _instance;
  ThemeProvider._internal();

  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  ThemeData get theme => _isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> init() async {
    final themeMode = await PreferencesService().getThemeMode();
    _isDarkMode = themeMode == 'dark';
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await PreferencesService().saveThemeMode(value ? 'dark' : 'light');
    notifyListeners();
    _updateSystemUI();
  }

  void toggleTheme() async {
    await setDarkMode(!_isDarkMode);
  }

  void _updateSystemUI() {
    SystemChrome.setSystemUIOverlayStyle(
      AppTheme.systemOverlayStyle(_isDarkMode),
    );
  }
}
