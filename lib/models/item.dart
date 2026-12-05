// ===== models/item.dart =====
// Model laporan barang. Nilai teks di sini harus sama persis dengan
// CHECK constraint tabel items di Supabase:
//   tipe   : 'hilang' | 'temuan'
//   status : 'Dilaporkan' | 'Ditemukan' | 'Dalam Verifikasi' | 'Diserahkan'

enum ItemType { hilang, temuan }

enum ItemStatus { dilaporkan, ditemukan, dalamVerifikasi, diserahkan }

extension ItemTypeDb on ItemType {
  String get db => this == ItemType.hilang ? 'hilang' : 'temuan';

  static ItemType fromDb(String v) =>
      v == 'temuan' ? ItemType.temuan : ItemType.hilang;
}

extension ItemStatusLabel on ItemStatus {
  // Label tampilan sekaligus nilai yang disimpan di kolom status.
  String get label {
    switch (this) {
      case ItemStatus.dilaporkan:
        return 'Dilaporkan';
      case ItemStatus.ditemukan:
        return 'Ditemukan';
      case ItemStatus.dalamVerifikasi:
        return 'Dalam Verifikasi';
      case ItemStatus.diserahkan:
        return 'Diserahkan';
    }
  }

  static ItemStatus fromDb(String v) => ItemStatus.values.firstWhere(
        (s) => s.label == v,
        orElse: () => ItemStatus.dilaporkan,
      );
}

class Item {
  final String id;
  final ItemType tipe;
  final String judul;
  final String deskripsi;
  final String kategori; // nama kategori untuk ditampilkan
  final String lokasi;
  final DateTime waktu;
  final ItemStatus status;

  // Kolom tambahan dari Supabase. Opsional supaya data dummy di Beranda
  // tetap bisa dibuat tanpa kolom ini.
  final String? userId;
  final int? categoryId;
  final String? dropPointId;
  final String? dropPointNama;
  final String? fotoUrl;

  const Item({
    required this.id,
    required this.tipe,
    required this.judul,
    required this.deskripsi,
    required this.kategori,
    required this.lokasi,
    required this.waktu,
    required this.status,
    this.userId,
    this.categoryId,
    this.dropPointId,
    this.dropPointNama,
    this.fotoUrl,
  });

  // Membaca satu baris hasil select('*, categories(nama), drop_points(nama)').
  factory Item.fromMap(Map<String, dynamic> m) {
    final waktuRaw = m['waktu_kejadian'] ?? m['created_at'];
    return Item(
      id: m['id'] as String,
      tipe: ItemTypeDb.fromDb(m['tipe'] as String),
      judul: m['judul'] as String,
      deskripsi: (m['deskripsi'] as String?) ?? '',
      kategori: (m['categories'] as Map<String, dynamic>?)?['nama'] as String? ??
          'Lainnya',
      lokasi: (m['lokasi_nama'] as String?) ?? '-',
      waktu: waktuRaw == null
          ? DateTime.now()
          : DateTime.parse(waktuRaw as String).toLocal(),
      status: ItemStatusLabel.fromDb(m['status'] as String),
      userId: m['user_id'] as String?,
      categoryId: m['category_id'] as int?,
      dropPointId: m['drop_point_id'] as String?,
      dropPointNama:
          (m['drop_points'] as Map<String, dynamic>?)?['nama'] as String?,
      fotoUrl: m['foto_url'] as String?,
    );
  }
}

// Riwayat perubahan status satu barang (tabel status_history).
class StatusEntry {
  final String id;
  final ItemStatus status;
  final String? catatan;
  final DateTime waktu;

  const StatusEntry({
    required this.id,
    required this.status,
    required this.catatan,
    required this.waktu,
  });

  factory StatusEntry.fromMap(Map<String, dynamic> m) => StatusEntry(
        id: m['id'] as String,
        status: ItemStatusLabel.fromDb(m['status'] as String),
        catatan: m['catatan'] as String?,
        waktu: DateTime.parse(m['created_at'] as String).toLocal(),
      );
}

// Data pilihan untuk dropdown Form Laporan.
class ItemCategory {
  final int id;
  final String nama;
  const ItemCategory(this.id, this.nama);
}

class DropPoint {
  final String id;
  final String nama;
  final String? jamOperasional;
  const DropPoint(this.id, this.nama, this.jamOperasional);
}

// Format tanggal sederhana DD/MM/YYYY HH:MM tanpa paket intl.
String formatWaktu(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}
