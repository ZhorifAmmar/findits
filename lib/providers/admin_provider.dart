import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../main.dart'; // variabel global `supabase`
import '../models/item.dart';

// ===== providers/admin_provider.dart =====
// App state khusus peran admin: CRUD tabel drop_points, statistik
// dashboard, aktivitas terbaru, dan moderasi laporan. Hak akses ditegakkan
// di database oleh supabase/policies_admin.sql, bukan hanya di UI.

class AdminDropPoint {
  final String id;
  final String nama;
  final String? deskripsi;
  final String? jamOperasional;
  final double? latitude;
  final double? longitude;
  final int jumlahBarang; // jumlah laporan yang memakai drop point ini

  const AdminDropPoint({
    required this.id,
    required this.nama,
    this.deskripsi,
    this.jamOperasional,
    this.latitude,
    this.longitude,
    this.jumlahBarang = 0,
  });

  // Membaca hasil select('*, items(count)').
  factory AdminDropPoint.fromMap(Map<String, dynamic> m) {
    final agg = m['items'];
    final jumlah = (agg is List && agg.isNotEmpty)
        ? ((agg.first as Map<String, dynamic>)['count'] as int? ?? 0)
        : 0;
    return AdminDropPoint(
      id: m['id'] as String,
      nama: (m['nama'] as String?) ?? '-',
      deskripsi: m['deskripsi'] as String?,
      jamOperasional: m['jam_operasional'] as String?,
      latitude: (m['latitude'] as num?)?.toDouble(),
      longitude: (m['longitude'] as num?)?.toDouble(),
      jumlahBarang: jumlah,
    );
  }
}

/// Satu laporan di tab Moderasi: data barang + pelapor + status moderasi.
class AdminReport {
  final Item item;
  final String pelapor;
  final String nrp;
  final String statusModerasi; // Perlu Ditinjau | Disetujui | Ditolak
  final DateTime dibuat;

  const AdminReport({
    required this.item,
    required this.pelapor,
    required this.nrp,
    required this.statusModerasi,
    required this.dibuat,
  });

  factory AdminReport.fromMap(Map<String, dynamic> m) {
    final profil = m['profiles'] as Map<String, dynamic>?;
    return AdminReport(
      item: Item.fromMap(m),
      pelapor: (profil?['nama'] as String?)?.trim().isNotEmpty == true
          ? profil!['nama'] as String
          : 'Pengguna',
      nrp: (profil?['nrp'] as String?) ?? '-',
      statusModerasi: (m['status_moderasi'] as String?) ?? 'Perlu Ditinjau',
      dibuat: DateTime.parse(m['created_at'] as String).toLocal(),
    );
  }

  AdminReport denganModerasi(String status) => AdminReport(
        item: item,
        pelapor: pelapor,
        nrp: nrp,
        statusModerasi: status,
        dibuat: dibuat,
      );
}

/// Baris "Aktivitas terbaru" di dashboard, dari tabel status_history.
class AdminActivity {
  final String status;
  final String judul;
  final String lokasi;
  final DateTime waktu;

  const AdminActivity(this.status, this.judul, this.lokasi, this.waktu);
}

class AdminStats {
  final int total;
  final int hilang;
  final int temuan;
  final int diserahkan;
  final int menungguModerasi;
  final Map<String, int> perKategori;
  final List<AdminActivity> aktivitas;

  const AdminStats({
    required this.total,
    required this.hilang,
    required this.temuan,
    required this.diserahkan,
    required this.menungguModerasi,
    required this.perKategori,
    required this.aktivitas,
  });
}

class AdminProvider extends ChangeNotifier {
  static const _selectLaporan =
      '*, categories(nama), drop_points(nama), profiles(nama, nrp)';

  // Urutan kategori mengikuti tabel categories di aplikasi.
  static const urutanKategori = [
    'Dompet',
    'HP',
    'Kunci',
    'Kartu',
    'Tas',
    'Laptop',
    'Lainnya',
  ];

  List<AdminDropPoint> dropPoints = [];
  List<AdminReport> laporan = [];
  AdminStats? stats;
  bool isLoading = false;
  String? errorMessage;

  // ---------- Drop point: Read ----------

  Future<void> fetchDropPoints() async {
    await _jalankan(_muatUlangDropPoints);
  }

  // ---------- Drop point: Create / Update ----------

  /// [id] null = tambah baru, selain itu = ubah drop point tersebut.
  Future<bool> simpanDropPoint({
    String? id,
    required String nama,
    required String deskripsi,
    required String jamOperasional,
    required double latitude,
    required double longitude,
  }) {
    return _jalankan(() async {
      final data = {
        'nama': nama.trim(),
        'deskripsi': deskripsi.trim(),
        'jam_operasional': jamOperasional.trim(),
        'latitude': latitude,
        'longitude': longitude,
      };
      // .select().single() sengaja dipakai: jika RLS menolak, update
      // menghasilkan 0 baris dan .single() melempar error, sehingga
      // kegagalan tidak tersembunyi.
      if (id == null) {
        await supabase.from('drop_points').insert(data).select().single();
      } else {
        await supabase
            .from('drop_points')
            .update(data)
            .eq('id', id)
            .select()
            .single();
      }
      await _muatUlangDropPoints();
    });
  }

  // ---------- Drop point: Delete ----------

  Future<bool> hapusDropPoint(AdminDropPoint dp) {
    return _jalankan(() async {
      final rows = await supabase
          .from('drop_points')
          .delete()
          .eq('id', dp.id)
          .select('id');
      if (rows.isEmpty) throw const _Ditolak();
      dropPoints = dropPoints.where((d) => d.id != dp.id).toList();
    });
  }

  // ---------- Moderasi ----------

  Future<void> fetchLaporan() async {
    await _jalankan(() async {
      final rows = await supabase
          .from('items')
          .select(_selectLaporan)
          .order('created_at', ascending: false);
      laporan = rows.map(AdminReport.fromMap).toList();
    });
  }

  AdminReport? laporanById(String id) {
    for (final r in laporan) {
      if (r.item.id == id) return r;
    }
    return null;
  }

  /// Ubah status moderasi menjadi 'Disetujui' atau 'Ditolak'.
  Future<bool> setModerasi(AdminReport r, String status) {
    return _jalankan(() async {
      final rows = await supabase
          .from('items')
          .update({'status_moderasi': status})
          .eq('id', r.item.id)
          .select('id');
      if (rows.isEmpty) throw const _Ditolak();
      laporan = [
        for (final x in laporan)
          x.item.id == r.item.id ? x.denganModerasi(status) : x,
      ];
    });
  }

  Future<bool> hapusLaporan(AdminReport r) {
    return _jalankan(() async {
      await supabase.from('status_history').delete().eq('item_id', r.item.id);
      final rows = await supabase
          .from('items')
          .delete()
          .eq('id', r.item.id)
          .select('id');
      if (rows.isEmpty) throw const _Ditolak();
      await _hapusFoto(r.item.fotoUrl);
      laporan = laporan.where((x) => x.item.id != r.item.id).toList();
    });
  }

  Future<List<StatusEntry>> fetchRiwayat(String itemId) async {
    final rows = await supabase
        .from('status_history')
        .select()
        .eq('item_id', itemId)
        .order('created_at', ascending: true);
    return rows.map(StatusEntry.fromMap).toList();
  }

  // ---------- Dashboard ----------

  Future<void> fetchStats() async {
    await _jalankan(() async {
      final hasil = await Future.wait<List<Map<String, dynamic>>>([
        supabase.from('items').select('tipe, status, status_moderasi, categories(nama)'),
        supabase
            .from('status_history')
            .select('status, created_at, items(judul, lokasi_nama)')
            .order('created_at', ascending: false)
            .limit(4),
      ]);
      final items = hasil[0];
      var hilang = 0, temuan = 0, diserahkan = 0, menunggu = 0;
      final perKategori = {for (final k in urutanKategori) k: 0};
      for (final m in items) {
        if (m['tipe'] == 'hilang') {
          hilang++;
        } else {
          temuan++;
        }
        if (m['status'] == 'Diserahkan') diserahkan++;
        if ((m['status_moderasi'] ?? 'Perlu Ditinjau') == 'Perlu Ditinjau') {
          menunggu++;
        }
        final kat = (m['categories'] as Map<String, dynamic>?)?['nama']
                as String? ??
            'Lainnya';
        perKategori[kat] = (perKategori[kat] ?? 0) + 1;
      }
      final aktivitas = [
        for (final m in hasil[1])
          AdminActivity(
            m['status'] as String? ?? 'Dilaporkan',
            ((m['items'] as Map<String, dynamic>?)?['judul'] as String?) ??
                'Laporan dihapus',
            ((m['items'] as Map<String, dynamic>?)?['lokasi_nama']
                    as String?) ??
                '-',
            DateTime.parse(m['created_at'] as String).toLocal(),
          ),
      ];
      stats = AdminStats(
        total: items.length,
        hilang: hilang,
        temuan: temuan,
        diserahkan: diserahkan,
        menungguModerasi: menunggu,
        perKategori: perKategori,
        aktivitas: aktivitas,
      );
    });
  }

  // ---------- Bantuan ----------

  Future<void> _muatUlangDropPoints() async {
    final rows = await supabase
        .from('drop_points')
        .select('*, items(count)')
        .order('nama', ascending: true);
    dropPoints = rows.map(AdminDropPoint.fromMap).toList();
  }

  Future<void> _hapusFoto(String? url) async {
    if (url == null) return;
    const marker = '/item-photos/';
    final idx = url.indexOf(marker);
    if (idx < 0) return;
    try {
      await supabase.storage
          .from('item-photos')
          .remove([url.substring(idx + marker.length)]);
    } catch (_) {
      // Foto gagal dihapus tidak menggagalkan penghapusan laporan.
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
      debugPrint('AdminProvider: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _pesan(Object e) {
    if (e is _Ditolak) {
      return 'Ditolak database. Pastikan akun ini ber-role admin dan '
          'policies_admin.sql sudah dijalankan.';
    }
    if (e is PostgrestException) {
      switch (e.code) {
        case '42501':
          return 'Akses ditolak oleh database (policy RLS admin).';
        case '23503': // foreign key: masih dipakai tabel lain
          return 'Drop point masih dipakai oleh laporan barang, '
              'pindahkan atau hapus laporannya dulu.';
        case 'PGRST116': // .single() menerima 0 baris
          return 'Data tidak tersimpan. Pastikan akun ini ber-role admin.';
        case '42703': // kolom belum ada
          return 'Kolom status_moderasi belum ada. Jalankan bagian 6 '
              'policies_admin.sql.';
      }
      return e.message;
    }
    return 'Terjadi kesalahan, periksa koneksi lalu coba lagi.';
  }
}

class _Ditolak implements Exception {
  const _Ditolak();
}
