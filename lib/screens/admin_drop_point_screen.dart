import 'package:flutter/material.dart';

import '../widgets/admin_app_bar.dart';

class _DropPoint {
  String nama;
  String jam;
  String deskripsi;
  int jumlahBarang;

  _DropPoint(this.nama, this.jam, this.deskripsi, this.jumlahBarang);
}

/// Kelola Drop Point. Data masih lokal (dummy); nanti disambungkan ke tabel
/// drop_points di Supabase.
class AdminDropPointScreen extends StatefulWidget {
  const AdminDropPointScreen({super.key});

  @override
  State<AdminDropPointScreen> createState() => _AdminDropPointScreenState();
}

class _AdminDropPointScreenState extends State<AdminDropPointScreen> {
  String _query = '';

  final List<_DropPoint> _items = [
    _DropPoint('Pos Satpam Gerbang Utama', '07.00 - 21.00',
        'Dekat gerbang utama kampus', 3),
    _DropPoint('Sekretariat Departemen Sistem Informasi', '08.00 - 16.00',
        'Lantai 1 gedung departemen', 2),
    _DropPoint('Perpustakaan ITS', '08.00 - 20.00', 'Meja layanan lantai 1', 1),
  ];

  Future<void> _form({_DropPoint? edit}) async {
    final namaC = TextEditingController(text: edit?.nama ?? '');
    final jamC = TextEditingController(text: edit?.jam ?? '');
    final deskC = TextEditingController(text: edit?.deskripsi ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(edit == null ? 'Tambah Drop Point' : 'Ubah Drop Point'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaC,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: jamC,
                decoration: const InputDecoration(
                  labelText: 'Jam operasional',
                  hintText: '07.00 - 21.00',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deskC,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final nama = namaC.text.trim();
              if (nama.isEmpty) return;
              setState(() {
                if (edit == null) {
                  _items.add(
                    _DropPoint(nama, jamC.text.trim(), deskC.text.trim(), 0),
                  );
                } else {
                  edit.nama = nama;
                  edit.jam = jamC.text.trim();
                  edit.deskripsi = deskC.text.trim();
                }
              });
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _hapus(_DropPoint d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus drop point?'),
        content: Text('"${d.nama}" akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      setState(() => _items.remove(d));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _items
        .where((d) => d.nama.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: adminAppBar('Drop Point'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Drop Point'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari drop point...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: data.isEmpty
                ? const Center(child: Text('Drop point tidak ditemukan'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: data.length,
                    itemBuilder: (_, i) {
                      final d = data[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.place),
                          ),
                          title: Text(d.nama),
                          subtitle: Text(
                            '${d.jam}\n${d.jumlahBarang} barang tersimpan',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Ubah',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _form(edit: d),
                              ),
                              IconButton(
                                tooltip: 'Hapus',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _hapus(d),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
