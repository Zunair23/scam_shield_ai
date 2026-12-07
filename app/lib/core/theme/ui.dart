import 'package:flutter/material.dart';

import 'theme_controller.dart';

/// Small self-contained design kit used by the new screens.
class UI {
  UI._();

  static const primary = Color(0xFF1A4DB3);
  static const primaryDark = Color(0xFF0F2F7A);
  static const safe = Color(0xFF2E7D32);
  static const warn = Color(0xFFF9A825);
  static const danger = Color(0xFFC62828);
  static bool get _dark => ThemeController.instance.isDarkMode;
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
  static Color bgFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF0B111B) : const Color(0xFFF7F8FA);
  static Color borderFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF334155) : const Color(0xFFDDE2E8);
  static Color textFor(BuildContext context) =>
      isDark(context) ? const Color(0xFFF1F5F9) : const Color(0xFF1B1F24);
  static Color mutedFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF94A3B8) : const Color(0xFF5F6B7A);
  static Color surfaceFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF131B26) : const Color(0xFFFFFFFF);
  static Color get bg =>
      _dark ? const Color(0xFF0B111B) : const Color(0xFFF7F8FA);
  static Color get border =>
      _dark ? const Color(0xFF334155) : const Color(0xFFDDE2E8);
  static Color get text =>
      _dark ? const Color(0xFFF1F5F9) : const Color(0xFF1B1F24);
  static Color get muted =>
      _dark ? const Color(0xFF94A3B8) : const Color(0xFF5F6B7A);
  static Color get surface =>
      _dark ? const Color(0xFF131B26) : const Color(0xFFFFFFFF);
  static Color get tipBackground =>
      _dark ? const Color(0xFF3A341F) : const Color(0xFFFFF8E1);
  static Color get tipForeground =>
      _dark ? const Color(0xFFFFD54F) : const Color(0xFF8A5A00);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  static BoxDecoration card({BuildContext? context, Color? color}) =>
      BoxDecoration(
        color: color ?? (context == null ? surface : surfaceFor(context)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context == null ? border : borderFor(context),
        ),
      );
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}
