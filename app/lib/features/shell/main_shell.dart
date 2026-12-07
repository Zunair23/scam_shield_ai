import 'package:flutter/material.dart';

import '../../core/theme/ui.dart';
import '../alerts/alerts_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../../services/share_intake.dart';
import '../learn/learn_screen.dart';

/// 5-tab shell. On wide screens (Chrome) the app is centred in a phone-width
/// column so it looks like a real mobile app.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  void initState() {
    super.initState();
    // Messages/screenshots shared from WhatsApp open the Check tab (Android).
    ShareIntake.start(() {
      if (mounted) _go(1);
    });
  }

  @override
  void dispose() {
    ShareIntake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UI.bg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Scaffold(
            body: IndexedStack(
              index: _index,
              children: [
                DashboardScreen(onNavigate: _go),
                const HomeScreen(),
                const AlertsScreen(),
                const LearnScreen(),
                const HistoryScreen(),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _go,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.shield_outlined),
                  selectedIcon: Icon(Icons.shield),
                  label: 'Check',
                ),
                NavigationDestination(
                  icon: Icon(Icons.notifications_active_outlined),
                  selectedIcon: Icon(Icons.notifications_active),
                  label: 'Alerts',
                ),
                NavigationDestination(
                  icon: Icon(Icons.school_outlined),
                  selectedIcon: Icon(Icons.school),
                  label: 'Learn',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  selectedIcon: Icon(Icons.history),
                  label: 'History',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
