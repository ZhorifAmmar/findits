import 'package:flutter/material.dart';

import '../widgets/admin_app_bar.dart';
import 'admin_dashboard_screen.dart';
import 'admin_drop_point_screen.dart';
import 'admin_moderation_screen.dart';
import 'admin_profile_screen.dart';

/// Kerangka utama peran Admin (4 tab). Dipilih AuthGate saat role = admin.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;

  static const _pages = <Widget>[
    AdminDashboardScreen(),
    AdminDropPointScreen(),
    AdminModerationScreen(),
    AdminProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: kAdminColor,
      brightness: Theme.of(context).brightness,
    );

    // Tema khusus Admin supaya tampilannya berbeda dari User.
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: scheme,
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: scheme.surfaceContainer,
          indicatorColor: scheme.primaryContainer,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      child: Scaffold(
        body: _pages[_tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.place_outlined),
              selectedIcon: Icon(Icons.place),
              label: 'Drop Point',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'Moderasi',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
