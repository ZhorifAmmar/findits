import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../main.dart'; // variabel global `supabase`
import '../models/item.dart';

// ===== providers/item_provider.dart =====
// App state untuk data laporan barang (materi Week 13: ChangeNotifier).
// Semua akses ke tabel items, status_history, dan bucket item-photos lewat
// kelas ini, supaya Beranda, Detail, dan Form selalu membaca sumber yang sama.
class ItemProvider extends ChangeNotifier {
  static const _select = '*, categories(nama), drop_points(nama)';
  static const bucket = 'item-photos';

  List<Item> items = [];
  List<ItemCategory> categories = [];
  List<DropPoint> dropPoints = [];
  bool isLoading = false;
  String? errorMessage;

  String? get _uid => supabase.auth.currentUser?.id;

  // ---------- Baca ----------

  Future<void> fetchItems() async {
    await _jalankan(() async {
      final rows = await supabase
          .from('items')
          .select(_select)
          .order('created_at', ascending: false);
      items = rows.map(Item.fromMap).toList();
    });
  }

  Future<Item?> fetchItem(String id) async {
    try {
      final row =
          await supabase.from('items').select(_select).eq('id', id).single();
      final item = Item.fromMap(row);
      _ganti(item);
      notifyListeners();
      return item;
    } catch (e) {
      errorMessage = _pesan(e);
      notifyListeners();
      return null;
    }
  }

  Item? byId(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  // Pilihan dropdown di Form Laporan. Cukup diambil sekali.
  Future<void> loadOptions() async {
    if (categories.isNotEmpty && dropPoints.isNotEmpty) return;
    try {
      final cat = await supabase.from('categories').select().order('id', ascending: true);
      final dp = await supabase.from('drop_points').select().order('nama', ascending: true);
      categories = cat
          .map((m) => ItemCategory(m['id'] as int, m['nama'] as String))
          .toList();
      dropPoints = dp
          .map((m) => DropPoint(m['id'] as String, (m['nama'] as String?) ?? '-',
              m['jam_operasional'] as String?))
          .toList();
      notifyListeners();
    } catch (e) {
      errorMessage = _pesan(e);
      notifyListeners();
    }
  }

  Future<List<StatusEntry>> fetchHistory(String itemId) async {
    final rows = await supabase
        .from('status_history')
        .select()
        .eq('item_id', itemId)
        .order('created_at', ascending: true);
    return rows.map(StatusEntry.fromMap).toList();
  }

  // ---------- Tambah, ubah, hapus ----------

  // Mengembalikan item yang baru dibuat, atau null jika gagal.
  Future<Item?> addItem(ItemInput input) async {
    Item? hasil;
    await _jalankan(() async {
      final uid = _uid;
      if (uid == null) throw AuthException('Sesi berakhir, silakan masuk lagi');

      String? fotoUrl;
      if (input.fotoBytes != null) {
        fotoUrl = await _uploadFoto(uid, input.fotoBytes!, input.fotoExt);
      }

      final row = await supabase
          .from('items')
          .insert({...input.toMap(), 'user_id': uid, 'foto_url': fotoUrl})
          .select(_select)
          .single();
      hasil = Item.fromMap(row);

      // Entri pertama timeline: Dilaporkan.
      await supabase.from('status_history').insert({
        'item_id': hasil!.id,
        'status': ItemStatus.dilaporkan.label,
        'catatan': 'Laporan dibuat',
        'diubah_oleh': uid,
      });

      items = [hasil!, ...items];
    });
    return hasil;
  }

  Future<Item?> updateItem(Item lama, ItemInput input) async {
    Item? hasil;
    await _jalankan(() async {
      final uid = _uid;
      if (uid == null) throw AuthException('Sesi berakhir, silakan masuk lagi');

      final data = input.toMap();
      if (input.fotoBytes != null) {
        data['foto_url'] = await _uploadFoto(uid, input.fotoBytes!, input.fotoExt);
        await _hapusFoto(lama.fotoUrl);
      }

      final row = await supabase
          .from('items')
          .update(data)
          .eq('id', lama.id)
          .select(_select)
          .single();
      hasil = Item.fromMap(row);
      _ganti(hasil!);
    });
    return hasil;
  }

  Future<bool> deleteItem(Item item) async {
    return _jalankan(() async {
      // status_history punya foreign key ke items tanpa ON DELETE CASCADE,
      // jadi riwayat dihapus lebih dulu.
      await supabase.from('status_history').delete().eq('item_id', item.id);
      await supabase.from('items').delete().eq('id', item.id);
      await _hapusFoto(item.fotoUrl);
      items = items.where((i) => i.id != item.id).toList();
    });
  }

  // Menulis status baru ke items dan mencatatnya di status_history.
  Future<bool> updateStatus(Item item, ItemStatus status, String? catatan) {
    return _jalankan(() async {
      final uid = _uid;
      if (uid == null) throw AuthException('Sesi berakhir, silakan masuk lagi');
      final row = await supabase
          .from('items')
          .update({'status': status.label})
          .eq('id', item.id)
          .select(_select)
          .single();
      await supabase.from('status_history').insert({
        'item_id': item.id,
        'status': status.label,
        'catatan': (catatan == null || catatan.trim().isEmpty) ? null : catatan.trim(),
        'diubah_oleh': uid,
      });
      _ganti(Item.fromMap(row));
    });
  }

  // ---------- Foto (Supabase Storage) ----------

  Future<String> _uploadFoto(String uid, Uint8List bytes, String ext) async {
    // Folder pertama = id pengguna, dipakai policy Storage untuk membatasi
    // hanya pemilik yang boleh mengunggah dan menghapus fotonya.
    final path = '$uid/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await supabase.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
          ),
        );
    return supabase.storage.from(bucket).getPublicUrl(path);
  }

  Future<void> _hapusFoto(String? url) async {
    if (url == null) return;
    final marker = '/$bucket/';
    final idx = url.indexOf(marker);
    if (idx < 0) return;
    try {
      await supabase.storage.from(bucket).remove([url.substring(idx + marker.length)]);
    } catch (_) {
      // Foto lama gagal dihapus tidak menggagalkan proses utama.
    }
  }

  // ---------- Bantuan ----------

  void _ganti(Item item) {
    final i = items.indexWhere((e) => e.id == item.id);
    if (i >= 0) {
      items = [...items]..[i] = item;
    } else {
      items = [item, ...items];
    }
  }

  Future<bool> _jalankan(Future<void> Function() aksi) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await aksi();
      return true;
    } catch (e) {
      errorMessage = _pesan(e);
      debugPrint('ItemProvider: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _pesan(Object e) {
    if (e is PostgrestException) {
      // 42501 = ditolak RLS (policy tabel belum ada atau tidak cocok).
      if (e.code == '42501') return 'Akses ditolak oleh database (policy RLS)';
      return e.message;
    }
    if (e is StorageException) return 'Gagal mengunggah foto: ${e.message}';
    if (e is AuthException) return e.message;
    return 'Terjadi kesalahan, coba lagi';
  }
}

// Isi Form Laporan yang dikirim ke provider.
class ItemInput {
  final ItemType tipe;
  final String judul;
  final String deskripsi;
  final int categoryId;
  final String lokasi;
  final DateTime waktu;
  final String? dropPointId;
  final Uint8List? fotoBytes;
  final String fotoExt;

  const ItemInput({
    required this.tipe,
    required this.judul,
    required this.deskripsi,
    required this.categoryId,
    required this.lokasi,
    required this.waktu,
    this.dropPointId,
    this.fotoBytes,
    this.fotoExt = 'jpg',
  });

  Map<String, dynamic> toMap() => {
        'tipe': tipe.db,
        'judul': judul,
        'deskripsi': deskripsi,
        'category_id': categoryId,
        'lokasi_nama': lokasi,
        'waktu_kejadian': waktu.toUtc().toIso8601String(),
        // Drop point hanya relevan untuk barang temuan.
        'drop_point_id': tipe == ItemType.temuan ? dropPointId : null,
      };
}
