// lib/utils/theme_extensions.dart
// ignore_for_file: deprecated_member_use
import 'package:apay/provider/theme_provider.dart';
import 'package:flutter/material.dart';

/// Extensions for quick theme-related lookups.
extension ThemeExt on BuildContext {
  bool get isDark => ThemeProvider().isDarkMode;

  Color get bgColor => Theme.of(this).scaffoldBackgroundColor;
  Color get cardBg => Theme.of(this).cardTheme.color ?? Colors.white;
  Color get textPrimary => Theme.of(this).colorScheme.onSurface;
  Color get textSecondary => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get primaryColor => Theme.of(this).colorScheme.primary;
  Color get dividerCol => Theme.of(this).dividerTheme.color ?? Colors.grey;
}

/// Simple container decoration that flips background + shadow based on dark mode.
extension ThemeDecoration on BuildContext {
  BoxDecoration get cardDecoration => BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      );

  BoxDecoration get menuContainerDecoration => BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
      );
}
