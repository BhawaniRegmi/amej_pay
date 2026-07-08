// lib/main.dart
import 'dart:async';

import 'package:apay/provider/theme_provider.dart';
import 'package:apay/service/api_service.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:apay/utils/app_theme.dart';
import 'package:apay/view/login_screen.dart';
import 'package:apay/view/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize preferences service
  await PreferencesService().isLoggedIn(); // This initializes SharedPreferences

  // Initialize theme provider
  await ThemeProvider().init();

  // Set initial system UI style
  final isDark = ThemeProvider().isDarkMode;
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemOverlayStyle(isDark));

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();
  final ApiService _apiService = ApiService();
  // ignore: cancel_subscriptions
  late StreamSubscription<AuthEvent> _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = _apiService.authEvents.listen(
      (event) {
        print('📡 main.dart received AuthEvent: $event');
        if (event == AuthEvent.sessionExpired) {
          print('📡 Session expired event received, navigating to login...');
          _navigateToLogin();
        }
      },
      onError: (error) {
        debugPrint('Auth stream error: $error');
      },
    );
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  void _navigateToLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('🔄 _navigateToLogin called');
      final navigator = _navigatorKey.currentState;
      print('📍 navigator: $navigator');
      print('📍 navigatorKey.currentState: ${_navigatorKey.currentState}');
      if (navigator != null) {
        print('🚀 Navigating to LoginScreen...');
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
        );
      } else {
        debugPrint('Navigator key state is null - cannot navigate');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeProvider(),
      builder: (context, child) {
        return MaterialApp(
          title: 'AmejPay',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeProvider().themeMode,
          navigatorKey: _navigatorKey,
          home: const SplashScreen(),
        );
      },
    );
  }
}
