import 'package:flutter/material.dart';

import '../models/item.dart';

class StatusBadge extends StatelessWidget {
  final ItemStatus status;

  const StatusBadge({super.key, required this.status});

  Color get _color {
    switch (status) {
      case ItemStatus.dilaporkan:
        return Colors.blueGrey;
      case ItemStatus.ditemukan:
        return Colors.orange;
      case ItemStatus.dalamVerifikasi:
        return Colors.indigo;
      case ItemStatus.diserahkan:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

