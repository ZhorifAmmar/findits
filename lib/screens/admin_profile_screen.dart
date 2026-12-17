import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/admin_app_bar.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final email = auth.user?.email ?? '-';

    return Scaffold(
      appBar: adminAppBar('Profil'),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: kAdminColor,
              child: Icon(
                Icons.admin_panel_settings,
                size: 48,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Admin ITS',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Center(child: Text(email)),
          const SizedBox(height: 12),
          const Center(
            child: Chip(
              avatar: Icon(Icons.verified_user, size: 18),
              label: Text('ADMIN'),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: auth.isLoading
                ? null
                : () => context.read<AuthProvider>().signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
