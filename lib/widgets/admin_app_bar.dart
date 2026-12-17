import 'package:flutter/material.dart';

/// Warna khas panel Admin (marun gelap), sesuai desain Figma.
const Color kAdminColor = Color(0xFF5E1A38);

/// AppBar seragam untuk semua layar Admin: judul + badge ADMIN.
PreferredSizeWidget adminAppBar(
  String title, {
  List<Widget>? actions,
  PreferredSizeWidget? bottom,
}) {
  return AppBar(
    backgroundColor: kAdminColor,
    foregroundColor: Colors.white,
    centerTitle: false,
    title: Row(
      children: [
        Text(title),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'ADMIN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
    actions: actions,
    bottom: bottom,
  );
}
