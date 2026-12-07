import 'package:flutter/material.dart';

import '../../core/theme/ui.dart';
import '../../core/theme/theme_controller.dart';
import '../../services/scan_store.dart';
import '../report/report_scam_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _clearHistory() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all scan history?'),
        content: const Text("This can't be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await ScanStore.instance.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('History cleared')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: UI.card(context: context),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: UI.primary,
                  child: const Icon(Icons.shield, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ScamShield AI',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text('Version 0.1.0', style: TextStyle(color: UI.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Appearance'),
          Container(
            decoration: UI.card(context: context),
            padding: const EdgeInsets.all(12),
            child: AnimatedBuilder(
              animation: ThemeController.instance,
              builder: (context, _) {
                final mode = ThemeController.instance.themeMode;
                return SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      ThemeController.instance.setThemeMode(selection.first);
                    }
                  },
                );
              },
            ),
          ),
          const SectionHeader('Privacy'),
          Container(
            decoration: UI.card(context: context),
            child: Material(
              color: Colors.transparent,
              child: SwitchListTile(
                title: const Text('Save scan history'),
                subtitle: const Text(
                  'Stored on this device only. Turn off to stop saving new scans.',
                ),
                value: ScanStore.instance.saveHistory,
                onChanged: (v) async {
                  await ScanStore.instance.setSaveHistory(v);
                  if (mounted) setState(() {});
                },
              ),
            ),
          ),
          const SectionHeader('Data and help'),
          Container(
            decoration: UI.card(context: context),
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.delete_outline, color: UI.danger),
                    title: const Text('Clear scan history'),
                    onTap: _clearHistory,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.add_alert_outlined),
                    title: const Text('Report a scam'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ReportScamScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('How ScamShield works'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('How it works'),
                        content: const Text(
                          'ScamShield checks one message at a time using '
                          'rules, machine learning and link checks, then '
                          'explains the red flags it found. Results are '
                          'assessments, not guarantees.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'If you lost money, contact your bank or wallet provider '
              'immediately.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: UI.muted),
            ),
          ),
        ],
      ),
    );
  }
}
