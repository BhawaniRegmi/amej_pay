import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPreferences {
  static const String _lastShownKey = 'onboarding_last_shown';
  static SharedPreferences? _prefs;

  // Set the cooldown period (4 hours in milliseconds)
  static const int _cooldownDuration = 4 * 60 * 60 * 1000; // 4 hours

  /// Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Check if onboarding should be shown
  static Future<bool> shouldShowOnboarding() async {
    _prefs ??= await SharedPreferences.getInstance();
    final lastShown = _prefs!.getInt(_lastShownKey);

    if (lastShown == null) {
      // First time - show onboarding
      return true;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final timeSinceLastShown = now - lastShown;

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🕐 ONBOARDING CHECK');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('⏱️ Last shown: ${DateTime.fromMillisecondsSinceEpoch(lastShown)}');
    print('⏱️ Current time: ${DateTime.now()}');
    print(
      '⏱️ Time since last shown: ${timeSinceLastShown / (1000 * 60 * 60)} hours',
    );
    print('⏱️ Cooldown period: ${_cooldownDuration / (1000 * 60 * 60)} hours');
    print('⏱️ Should show: ${timeSinceLastShown >= _cooldownDuration}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    // Show again only if cooldown period has passed
    return timeSinceLastShown >= _cooldownDuration;
  }

  /// Mark onboarding as shown with current timestamp
  static Future<void> markOnboardingShown() async {
    _prefs ??= await SharedPreferences.getInstance();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    await _prefs!.setInt(_lastShownKey, timestamp);

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('✅ ONBOARDING MARKED AS SHOWN');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print(
      '📅 Timestamp saved: ${DateTime.fromMillisecondsSinceEpoch(timestamp)}',
    );
    print(
      '⏱️ Next show after: ${DateTime.fromMillisecondsSinceEpoch(timestamp + _cooldownDuration)}',
    );
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  /// Reset onboarding (useful for testing or app updates)
  static Future<void> resetOnboarding() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.remove(_lastShownKey);

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔄 ONBOARDING RESET');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  /// Get remaining cooldown time in readable format
  static Future<String> getRemainingCooldown() async {
    _prefs ??= await SharedPreferences.getInstance();
    final lastShown = _prefs!.getInt(_lastShownKey);

    if (lastShown == null) return 'Never shown';

    final now = DateTime.now().millisecondsSinceEpoch;
    final timeSinceLastShown = now - lastShown;
    final remaining = _cooldownDuration - timeSinceLastShown;

    if (remaining <= 0) return 'Ready to show';

    final hours = remaining ~/ (1000 * 60 * 60);
    final minutes = (remaining % (1000 * 60 * 60)) ~/ (1000 * 60);

    return '${hours}h ${minutes}m remaining';
  }
}
