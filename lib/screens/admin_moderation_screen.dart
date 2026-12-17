import 'package:flutter/material.dart';

import '../widgets/admin_app_bar.dart';

enum _Status { review, disetujui, ditolak }

class _Laporan {
  final String judul;
  final String pelapor;
  final String tanggal;
  final bool hilang;
  _Status status;

  _Laporan(this.judul, this.pelapor, this.tanggal, this.hilang, this.status);
}

/// Moderasi laporan. Data masih lokal (dummy); nanti disambungkan ke tabel
/// items dan status_history di Supabase.
class AdminModerationScreen extends StatefulWidget {
  const AdminModerationScreen({super.key});

  @override
  State<AdminModerationScreen> createState() => _AdminModerationScreenState();
}

class _AdminModerationScreenState extends State<AdminModerationScreen> {
  final List<_Laporan> _laporan = [
    _Laporan('Dompet kulit hitam', 'Rafi', '13/11/2026', true, _Status.review),
    _Laporan('Kunci motor Honda', 'Dzakiyyah', '13/11/2026', false,
        _Status.review),
    _Laporan('Laptop ASUS abu-abu', 'Hafidzal', '12/11/2026', true,
        _Status.disetujui),
    _Laporan('Kartu Tanda Mahasiswa', 'Balindra', '12/11/2026', false,
        _Status.disetujui),
    _Laporan('Botol minum biru', 'Zhorif', '11/11/2026', true, _Status.ditolak),
  ];

  void _ubah(_Laporan l, _Status s) => setState(() => l.status = s);

  void _hapus(_Laporan l) => setState(() => _laporan.remove(l));

  Widget _daftar(_Status status) {
    final data = _laporan.where((l) => l.status == status).toList();
    if (data.isEmpty) {
      return const Center(child: Text('Tidak ada laporan'));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: data.length,
      itemBuilder: (_, i) => _kartu(data[i]),
    );
  }

  Widget _kartu(_Laporan l) {
    final warna = l.hilang ? Colors.red : Colors.teal;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: warna,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l.hilang ? 'HILANG' : 'TEMUAN',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                Text(l.tanggal, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.image_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.judul,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text('Pelapor: ${l.pelapor}'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (l.status == _Status.review) ...[
                  FilledButton.tonal(
                    onPressed: () => _ubah(l, _Status.disetujui),
                    child: const Text('Setujui'),
                  ),
                  OutlinedButton(
                    onPressed: () => _ubah(l, _Status.ditolak),
                    child: const Text('Tolak'),
                  ),
                ] else
                  TextButton(
                    onPressed: () => _ubah(l, _Status.review),
                    child: const Text('Tinjau ulang'),
                  ),
                TextButton(
                  onPressed: () => _hapus(l),
                  child: const Text(
                    'Hapus',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: adminAppBar(
          'Moderasi',
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Perlu Ditinjau'),
              Tab(text: 'Disetujui'),
              Tab(text: 'Ditolak'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _daftar(_Status.review),
            _daftar(_Status.disetujui),
            _daftar(_Status.ditolak),
          ],
        ),
      ),
    );
  }
}
