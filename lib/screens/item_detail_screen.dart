import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart'; // variabel global `supabase`
import '../models/item.dart';
import '../providers/item_provider.dart';
import '../widgets/status_timeline.dart';
import 'report_form_screen.dart';

// ===== screens/item_detail_screen.dart =====
// Detail satu laporan. Data barang dibaca dari ItemProvider (context.watch),
// jadi perubahan dari Form Laporan langsung terlihat di sini dan di Beranda
// tanpa perlu mengoper data manual antar layar.
class ItemDetailScreen extends StatefulWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Future<List<StatusEntry>> _history;

  @override
  void initState() {
    super.initState();
    _history = context.read<ItemProvider>().fetchHistory(widget.itemId);
    // Jika item belum ada di provider (misalnya dibuka dari notifikasi),
    // ambil langsung dari Supabase.
    if (context.read<ItemProvider>().byId(widget.itemId) == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<ItemProvider>().fetchItem(widget.itemId),
      );
    }
  }

  void _muatUlangRiwayat() {
    setState(() {
      _history = context.read<ItemProvider>().fetchHistory(widget.itemId);
    });
  }

  Future<void> _ubah(Item item) async {
    // push lalu menunggu hasil pop dari Form.
    final hasil = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => ReportFormScreen(item: item)),
    );
    if (hasil != null) _muatUlangRiwayat();
  }

  Future<void> _hapus(Item item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Hapus laporan?'),
        content: Text('Laporan "${item.judul}" beserta riwayat statusnya akan '
            'dihapus dan tidak dapat dikembalikan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;

    final provider = context.read<ItemProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (await provider.deleteItem(item)) {
      messenger.showSnackBar(const SnackBar(content: Text('Laporan dihapus')));
      navigator.pop(); // kembali ke Beranda
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Gagal menghapus')),
      );
    }
  }

  Future<void> _ubahStatus(Item item) async {
    final hasil = await showModalBottomSheet<(ItemStatus, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _StatusSheet(current: item.status),
    );
    if (hasil == null || !mounted) return;

    final provider = context.read<ItemProvider>();
    final ok = await provider.updateStatus(item, hasil.$1, hasil.$2);
    if (!mounted) return;
    if (ok) {
      _muatUlangRiwayat();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Gagal mengubah status')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final provider = context.watch<ItemProvider>();
    final item = provider.byId(widget.itemId);

    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: provider.isLoading
              ? const CircularProgressIndicator()
              : const Text('Laporan tidak ditemukan'),
        ),
      );
    }

    final isOwner = item.userId == supabase.auth.currentUser?.id;
    final isLost = item.tipe == ItemType.hilang;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
        actions: [
          if (isOwner) ...[
            IconButton(
              tooltip: 'Ubah',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _ubah(item),
            ),
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: provider.isLoading ? null : () => _hapus(item),
            ),
          ],
        ],
      ),
      floatingActionButton: isOwner && item.status != ItemStatus.diserahkan
          ? FloatingActionButton.extended(
              onPressed: provider.isLoading ? null : () => _ubahStatus(item),
              icon: const Icon(Icons.update),
              label: const Text('Perbarui status'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: item.fotoUrl != null
                ? Image.network(item.fotoUrl!, fit: BoxFit.cover)
                : Container(
                    color: cs.surfaceContainerHighest,
                    child: Icon(Icons.image_not_supported_outlined,
                        size: 48, color: cs.onSurfaceVariant),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text(isLost ? 'HILANG' : 'TEMUAN'),
                      backgroundColor:
                          isLost ? cs.errorContainer : cs.tertiaryContainer,
                      labelStyle: tt.labelMedium?.copyWith(
                        color: isLost
                            ? cs.onErrorContainer
                            : cs.onTertiaryContainer,
                      ),
                      side: BorderSide.none,
                    ),
                    Chip(
                      label: Text(item.status.label),
                      backgroundColor: cs.secondaryContainer,
                      labelStyle: tt.labelMedium
                          ?.copyWith(color: cs.onSecondaryContainer),
                      side: BorderSide.none,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(item.judul, style: tt.headlineSmall),
                const SizedBox(height: 4),
                Text(item.kategori,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 16),
                Text(item.deskripsi, style: tt.bodyLarge),
                const SizedBox(height: 16),
                _InfoRow(icon: Icons.place_outlined, text: item.lokasi),
                _InfoRow(icon: Icons.schedule, text: formatWaktu(item.waktu)),
                if (item.dropPointNama != null)
                  _InfoRow(
                    icon: Icons.storefront_outlined,
                    text: 'Dititipkan di ${item.dropPointNama}',
                  ),
                const Divider(height: 32),
                Text('Timeline status', style: tt.titleMedium),
                const SizedBox(height: 12),
                FutureBuilder<List<StatusEntry>>(
                  future: _history,
                  builder: (_, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const LinearProgressIndicator();
                    }
                    if (snap.hasError) {
                      return Text('Gagal memuat riwayat status',
                          style: tt.bodyMedium?.copyWith(color: cs.error));
                    }
                    return StatusTimeline(entries: snap.data ?? []);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

// Bottom sheet pemilihan status baru beserta catatan opsional.
class _StatusSheet extends StatefulWidget {
  final ItemStatus current;

  const _StatusSheet({required this.current});

  @override
  State<_StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends State<_StatusSheet> {
  late ItemStatus _pilih;
  final _catatan = TextEditingController();

  // Hanya status setelah status sekarang yang bisa dipilih (alur maju).
  List<ItemStatus> get _opsi =>
      ItemStatus.values.where((s) => s.index > widget.current.index).toList();

  @override
  void initState() {
    super.initState();
    _pilih = _opsi.first;
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Perbarui status', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          RadioGroup<ItemStatus>(
            groupValue: _pilih,
            onChanged: (v) => setState(() => _pilih = v!),
            child: Column(
              children: [
                for (final s in _opsi)
                  RadioListTile<ItemStatus>(
                    value: s,
                    title: Text(s.label),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          TextField(
            controller: _catatan,
            decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'Contoh: diserahkan ke pos satpam',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context, (_pilih, _catatan.text)),
            child: const Text('Simpan status'),
          ),
        ],
      ),
    );
  }
}
