import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dummy_data.dart';
import '../models/item.dart';
import '../providers/auth_provider.dart';
import '../widgets/item_card.dart';
import 'item_detail_screen.dart';
import 'report_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  ItemType? _tipe; // null = semua
  String _kategori = 'Semua';

  List<Item> get _filtered {
    final q = _query.toLowerCase();
    return dummyItems.where((i) {
      final matchQuery = q.isEmpty ||
          i.judul.toLowerCase().contains(q) ||
          i.deskripsi.toLowerCase().contains(q);
      final matchTipe = _tipe == null || i.tipe == _tipe;
      final matchKategori = _kategori == 'Semua' || i.kategori == _kategori;
      return matchQuery && matchTipe && matchKategori;
    }).toList();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  // Buka Form Laporan (push). Setelah tersimpan, Form melakukan pop dengan
  // membawa item baru, lalu Detail Barang dibuka untuk item tersebut.
  Future<void> _bukaFormLaporan() async {
    final baru = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => const ReportFormScreen()),
    );
    if (baru == null || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: baru.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final kategoriOptions = ['Semua', ...kategoriList];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FindIts'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            // AuthGate otomatis kembali ke LoginScreen setelah sesi hilang.
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              if (!await auth.signOut() && mounted) {
                _snack(auth.errorMessage ?? 'Gagal keluar');
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormLaporan,
        icon: const Icon(Icons.add),
        label: const Text('Lapor'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari barang...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: _tipe == null,
                  onSelected: (_) => setState(() => _tipe = null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Hilang'),
                  selected: _tipe == ItemType.hilang,
                  onSelected: (_) => setState(() => _tipe = ItemType.hilang),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Temuan'),
                  selected: _tipe == ItemType.temuan,
                  onSelected: (_) => setState(() => _tipe = ItemType.temuan),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: kategoriOptions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final k = kategoriOptions[i];
                return FilterChip(
                  label: Text(k),
                  selected: _kategori == k,
                  onSelected: (_) => setState(() => _kategori = k),
                );
              },
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Tidak ada laporan yang cocok'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: items.length,
                    itemBuilder: (_, i) => ItemCard(
                      item: items[i],
                      onTap: () =>
                          _snack('Detail Barang dikerjakan di minggu 12-13'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

