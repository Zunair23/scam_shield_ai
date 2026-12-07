import 'package:flutter/material.dart';

import 'theme_controller.dart';

/// Theme-aware colour tokens used throughout the app.
class AppColors {
  AppColors._();

  static bool get _dark => ThemeController.instance.isDarkMode;

  static const primary = Color(0xFF1A4DB3);
  static const safe = Color(0xFF43A047);
  static const suspicious = Color(0xFFF9A825);
  static const scam = Color(0xFFE53935);

  static Color get background =>
      _dark ? const Color(0xFF0B111B) : const Color(0xFFF7F8FA);
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
  static Color surfaceFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF131B26) : const Color(0xFFFFFFFF);
  static Color textPrimaryFor(BuildContext context) =>
      isDark(context) ? const Color(0xFFF1F5F9) : const Color(0xFF1B1F24);
  static Color textSecondaryFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF94A3B8) : const Color(0xFF5F6B7A);
  static Color borderFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF334155) : const Color(0xFFDDE2E8);

  static Color get surface =>
      _dark ? const Color(0xFF131B26) : const Color(0xFFFFFFFF);
  static Color get border =>
      _dark ? const Color(0xFF334155) : const Color(0xFFDDE2E8);
  static Color get textPrimary =>
      _dark ? const Color(0xFFF1F5F9) : const Color(0xFF1B1F24);
  static Color get textSecondary =>
      _dark ? const Color(0xFF94A3B8) : const Color(0xFF5F6B7A);
  static Color get tipBackground =>
      _dark ? const Color(0xFF3A341F) : const Color(0xFFFFF8E1);
  static Color get tipForeground =>
      _dark ? const Color(0xFFFFD54F) : const Color(0xFF8A5A00);
}
