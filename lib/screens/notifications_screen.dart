import 'package:flutter/material.dart';

/// Placeholder. Diisi daftar "Mungkin ini barangmu!" dari smart matching.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none, size: 64),
            SizedBox(height: 12),
            Text('Belum ada notifikasi kecocokan'),
          ],
        ),
      ),
    );
  }
}
