import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'notifications_screen.dart';
import 'drop_point_map_screen.dart';
import 'profile_screen.dart';

// ===== screens/main_shell.dart =====
// Tab bawah setelah login: Beranda, Peta, Profil. Dibuka oleh AuthGate,
// jadi saat Keluar seluruh tab diganti LoginScreen tanpa Navigator manual.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Bukan IndexedStack: Profil dibangun ulang saat dibuka, sehingga
      // laporan yang baru dibuat di Beranda langsung muncul.
      body: const [HomeScreen(), DropPointMapScreen(), NotificationsScreen(), ProfileScreen()][_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Peta'),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'Notifikasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
