import 'package:flutter/material.dart';

import '../widgets/admin_app_bar.dart';

class _Stat {
  final String label;
  final int nilai;
  final IconData ikon;
  const _Stat(this.label, this.nilai, this.ikon);
}

/// Dashboard Admin. Angka masih data dummy; nanti diganti hitungan dari
/// tabel items di Supabase.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const _stats = <_Stat>[
    _Stat('Total Laporan', 128, Icons.inventory_2_outlined),
    _Stat('Hilang', 74, Icons.search_off),
    _Stat('Temuan', 54, Icons.search),
    _Stat('Diserahkan', 41, Icons.verified_outlined),
    _Stat('Perlu Ditinjau', 6, Icons.pending_actions),
  ];

  static const _perKategori = <String, int>{
    'Dompet': 28,
    'HP': 24,
    'Kunci': 19,
    'Kartu': 22,
    'Tas': 16,
    'Laptop': 12,
    'Lainnya': 7,
  };

  static const _aktivitas = <List<String>>[
    ['Laporan baru: Dompet kulit hitam', '5 menit lalu'],
    ['Status diubah: Laptop ASUS abu-abu menjadi Dalam Verifikasi', '1 jam lalu'],
    ['Barang diserahkan: Kartu Tanda Mahasiswa', 'Kemarin'],
    ['Drop point baru ditambahkan: Perpustakaan ITS', '2 hari lalu'],
  ];

  Widget _kartuStat(BuildContext context, _Stat s) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: cs.primaryContainer,
              child: Icon(s.ikon, color: cs.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${s.nilai}',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    s.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maks = _perKategori.values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: adminAppBar('Panel Admin'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            children: [for (final s in _stats) _kartuStat(context, s)],
          ),
          const SizedBox(height: 24),
          Text(
            'Laporan per kategori',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          for (final e in _perKategori.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(width: 64, child: Text(e.key)),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: e.value / maks,
                        minHeight: 14,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text('${e.value}', textAlign: TextAlign.end),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Text(
            'Aktivitas terbaru',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final a in _aktivitas)
            Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: Text(a[0]),
                subtitle: Text(a[1]),
              ),
            ),
        ],
      ),
    );
  }
}
