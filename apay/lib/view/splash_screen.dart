import 'dart:async';

import 'package:apay/presentation/controllers/auth_controller.dart';
import 'package:apay/service/api_service.dart';
import 'package:apay/service/biometric_service.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:apay/splash_preference.dart';
import 'package:apay/view/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:apay/view/login_screen.dart';
import 'package:apay/view/auth/biometric_login_screen.dart';
// lib/view/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// lib/view/onboarding_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late Timer _autoPageTimer;

  late AnimationController _imageAnimController;
  late Animation<double> _imageScaleAnim;
  late Animation<double> _imageFadeAnim;

  late AnimationController _textAnimController;
  late Animation<double> _textFadeAnim;
  late Animation<Offset> _textSlideAnim;

  final PreferencesService _prefs = PreferencesService();

  final List<OnboardingData> _pages = [
    OnboardingData(
      imagePath: 'assets/images/onboarding1.png',
      fallbackIcon: Icons.account_balance_wallet_rounded,
      title: 'Your Secure Digital Wallet',
      description:
          'Send, receive, and manage your money globally with bank-grade security.',
    ),
    OnboardingData(
      imagePath: 'assets/images/onboarding2.png',
      fallbackIcon: Icons.qr_code_scanner_rounded,
      title: 'Instant QR Payments',
      description:
          'Pay effortlessly at millions of merchants worldwide with a simple scan.',
    ),
    OnboardingData(
      imagePath: 'assets/images/onboarding3.png',
      fallbackIcon: Icons.currency_bitcoin_rounded,
      title: 'Fiat meets Crypto',
      description:
          'Seamlessly trade, hold, and pay with both traditional money and cryptocurrencies.',
      dotColor: const Color(0xffE53935),
    ),
  ];

  @override
  void initState() {
    super.initState();

    _imageAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _imageScaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _imageAnimController, curve: Curves.easeOutBack),
    );
    _imageFadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _imageAnimController, curve: Curves.easeIn),
    );

    _textAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _textFadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textAnimController, curve: Curves.easeIn),
    );
    _textSlideAnim =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(parent: _textAnimController, curve: Curves.easeOut),
        );

    _playAnimations();

    // Start auto page change timer
    _startAutoPageTimer();
  }

  void _startAutoPageTimer() {
    _autoPageTimer = Timer.periodic(const Duration(seconds: 7), (timer) {
      if (_currentPage < _pages.length - 1) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      } else {
        // On last page, stop auto timer
        _autoPageTimer.cancel();
      }
    });
  }

  void _playAnimations() {
    _imageAnimController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 150), () {
      _textAnimController.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _imageAnimController.dispose();
    _textAnimController.dispose();
    _autoPageTimer.cancel();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    _playAnimations();
  }

  void _goToNext() {
    // Cancel auto timer when user manually interacts
    _autoPageTimer.cancel();

    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      // Restart timer after manual navigation
      _startAutoPageTimer();
    } else {
      _navigateToLogin();
    }
  }

  void _navigateToLogin() async {
    _autoPageTimer.cancel();

    // ============ CRITICAL: Mark onboarding as shown ============
    try {
      await _prefs.setOnboardingCompleted();
      print('✅ Onboarding marked as shown');

      // Also save to SharedPreferences directly as backup
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_shown', true);
    } catch (e) {
      print('❌ Error saving onboarding status: $e');
    }

    if (!mounted) return;

    // Check login status
    final isLoggedIn = await _prefs.isLoggedIn();

    if (!mounted) return;

    // Navigate based on login status
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => isLoggedIn ? HomeScreen() : LoginScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              /// Logo
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 32,
                      errorBuilder: (_, __, ___) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).colorScheme.primary,
                                  Color(0xff2FE0D0),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'AmejPay',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return GestureDetector(
                      onTap: () {
                        _autoPageTimer.cancel();
                        _goToNext();
                      },
                      child: _OnboardingPage(
                        data: page,
                        imageScaleAnim: _imageScaleAnim,
                        imageFadeAnim: _imageFadeAnim,
                        textFadeAnim: _textFadeAnim,
                        textSlideAnim: _textSlideAnim,
                      ),
                    );
                  },
                ),
              ),

              /// Dots + Buttons
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    /// Dot Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (index) => _buildDot(index),
                      ),
                    ),

                    const SizedBox(height: 32),

                    /// Bottom Controls
                    isLastPage ? _buildGetStartedButton() : _buildNextSkipRow(),

                    if (isLastPage) ...[
                      const SizedBox(height: 16),
                      Text(
                        'By continuing, you agree to our Terms & Privacy Policy',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    final isActive = index == _currentPage;
    final dotColor =
        _pages[_currentPage].dotColor ?? Theme.of(context).colorScheme.primary;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        color: isActive
            ? dotColor
            : Theme.of(context).colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildNextSkipRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () {
            _autoPageTimer.cancel();
            _navigateToLogin();
          },
          style: TextButton.styleFrom(
            foregroundColor: Colors.grey.shade500,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          ),
          child: const Text(
            'Skip',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _goToNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff1A3BCC),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Next',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGetStartedButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _navigateToLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff0D1424),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'Get Started',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingData data;
  final Animation<double> imageScaleAnim;
  final Animation<double> imageFadeAnim;
  final Animation<double> textFadeAnim;
  final Animation<Offset> textSlideAnim;

  const _OnboardingPage({
    required this.data,
    required this.imageScaleAnim,
    required this.imageFadeAnim,
    required this.textFadeAnim,
    required this.textSlideAnim,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          /// Image Area
          Expanded(
            flex: 6,
            child: FadeTransition(
              opacity: imageFadeAnim,
              child: ScaleTransition(
                scale: imageScaleAnim,
                child: Center(
                  child: Image.asset(
                    data.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.15),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Icon(
                        data.fallbackIcon,
                        size: 100,
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          /// Text Area
          Expanded(
            flex: 4,
            child: FadeTransition(
              opacity: textFadeAnim,
              child: SlideTransition(
                position: textSlideAnim,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      data.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff0D1424),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      data.description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade500,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String imagePath;
  final IconData fallbackIcon;
  final String title;
  final String description;
  final Color? dotColor;

  const OnboardingData({
    required this.imagePath,
    required this.fallbackIcon,
    required this.title,
    required this.description,
    this.dotColor,
  });
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  final PreferencesService _prefs = PreferencesService();

  // Flag to track if onboarding is shown
  static const String _onboardingShownKey = 'onboarding_shown';

  @override
  void initState() {
    super.initState();

    // Setup animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    // Start animation
    _animationController.forward();

    // Check onboarding status after delay
    _checkFirstTimeInstall();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Check if this is a first-time install or returning user
  /// and route accordingly, validating the session if the user is logged in.
  Future<void> _checkFirstTimeInstall() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    try {
      final bool onboardingShown = await _isOnboardingShown();

      print('🔍 Onboarding shown: $onboardingShown');

      if (!mounted) return;

      if (!onboardingShown) {
        print('🆕 First time installation - Showing onboarding');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        );
      } else {
        print('🔄 Returning user - Checking authentication status');
        final bool hasToken = await _prefs.isLoggedIn();

        if (!mounted) return;

        if (hasToken) {
          print('🔐 Token found - Validating session with server...');
          final apiService = ApiService();
          final isSessionValid = await apiService.validateSession();

          if (!mounted) return;

          if (isSessionValid) {
            print('✅ Session is valid - Checking biometric settings');
            final biometricService = BiometricService();
            final isBiometricEnabled = await biometricService
                .isBiometricEnabled();
            final isBiometricSetup = await biometricService
                .isBiometricSetupComplete();

            if (isBiometricEnabled && isBiometricSetup) {
              print(
                '✅ Session valid with biometric enabled - Going to BiometricLogin',
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => BiometricLoginScreen()),
              );
            } else {
              print('✅ Session valid - Going to Home');
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            }
          } else {
            // Session expired or token invalid — clear stale data and go to login
            print(
              '🔒 Session invalid/expired - Clearing session and going to Login',
            );
            await _prefs.clearSession();
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => LoginScreen()),
            );
          }
        } else {
          print('❌ No token found - Going to Login');
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
        }
      }
    } catch (e) {
      print('❌ Error during startup auth check: $e');
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
        );
      }
    }
  }

  /// Check if onboarding was already shown
  Future<bool> _isOnboardingShown() async {
    try {
      // First check SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      bool? shown = prefs.getBool(_onboardingShownKey);

      // If not found, check through PreferencesService
      if (shown == null) {
        // Use the service
        shown = await _prefs.isOnboardingCompleted();
        // Save to SharedPreferences for future
        if (shown) {
          await prefs.setBool(_onboardingShownKey, true);
        }
      }

      return shown ?? false;
    } catch (e) {
      print('❌ Error checking onboarding status: $e');
      // Default to false (show onboarding) if error
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
       // backgroundColor: Theme.of(context).colorScheme.primary,
        backgroundColor: const Color.fromARGB(255, 34, 59, 36),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo
              FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    children: [
                      // Logo
                      Image.asset(
                        'assets/images/logo.png',
                        height: 120,
                        width: 120,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet,
                              size: 60,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),

                      // App Name
                      const Text(
                        'AmejPay',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Tagline
                      Text(
                        'Your Secure Digital Wallet',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.7),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 60),

              // Loading Indicator
              const SizedBox(
                height: 40,
                width: 40,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
              ),

              const SizedBox(height: 16),

              // Loading text
              Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
