import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:scam_shield_ai/core/theme/theme_controller.dart';
import 'package:scam_shield_ai/features/settings/settings_screen.dart';
import 'package:scam_shield_ai/main.dart';

void main() {
  testWidgets('ScamShield app launches to onboarding', (
    WidgetTester tester,
  ) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await tester.pumpWidget(const ScamShieldApp());

    expect(find.text('Check any message'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('Settings renders and theme selector updates safely', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController.instance.setThemeMode(ThemeMode.system);

    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('Data and help'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(ThemeController.instance.themeMode, ThemeMode.dark);
    await ThemeController.instance.setThemeMode(ThemeMode.system);
  });
}
