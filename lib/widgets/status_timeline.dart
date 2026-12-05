import 'package:flutter/material.dart';

import '../models/item.dart';

// ===== widgets/status_timeline.dart =====
// Menampilkan riwayat status dari tabel status_history, urut dari yang
// paling awal. Warna memakai color roles MD3 supaya tetap terbaca di
// light mode maupun dark mode.
class StatusTimeline extends StatelessWidget {
  final List<StatusEntry> entries;

  const StatusTimeline({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    if (entries.isEmpty) {
      return Text('Belum ada riwayat status',
          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant));
    }

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          // Status terbaru ditonjolkan dengan primary.
                          color: i == entries.length - 1
                              ? cs.primary
                              : cs.outlineVariant,
                        ),
                      ),
                      if (i < entries.length - 1)
                        Expanded(
                          child: Container(width: 2, color: cs.outlineVariant),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entries[i].status.label, style: tt.titleSmall),
                        Text(formatWaktu(entries[i].waktu),
                            style: tt.labelSmall
                                ?.copyWith(color: cs.onSurfaceVariant)),
                        if (entries[i].catatan != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(entries[i].catatan!, style: tt.bodySmall),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
