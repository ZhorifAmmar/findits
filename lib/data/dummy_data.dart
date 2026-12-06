import '../models/item.dart';

const List<String> kategoriList = [
  'Dompet',
  'HP',
  'Kunci',
  'Kartu',
  'Tas',
  'Laptop',
  'Lainnya',
];

// Data dummy sementara. Minggu 12-13 diganti data dari Supabase (tabel items).
final List<Item> dummyItems = [
  Item(
    id: '1',
    tipe: ItemType.hilang,
    judul: 'Dompet kulit hitam',
    deskripsi: 'Berisi KTM dan kartu ATM, hilang setelah kuliah pagi.',
    kategori: 'Dompet',
    lokasi: 'Gedung Departemen Sistem Informasi',
    waktu: DateTime(2026, 11, 13, 10, 30),
    status: ItemStatus.dilaporkan,
  ),
  Item(
    id: '2',
    tipe: ItemType.temuan,
    judul: 'Kunci motor Honda',
    deskripsi: 'Ditemukan di dekat parkiran, gantungan kunci warna biru.',
    kategori: 'Kunci',
    lokasi: 'Parkiran Gerbang Utama',
    waktu: DateTime(2026, 11, 13, 15, 0),
    status: ItemStatus.ditemukan,
  ),
  Item(
    id: '3',
    tipe: ItemType.hilang,
    judul: 'Laptop ASUS abu-abu',
    deskripsi: 'Tertinggal di meja baca lantai 2, ada stiker kucing.',
    kategori: 'Laptop',
    lokasi: 'Perpustakaan ITS',
    waktu: DateTime(2026, 11, 12, 16, 45),
    status: ItemStatus.dalamVerifikasi,
  ),
  Item(
    id: '4',
    tipe: ItemType.temuan,
    judul: 'Kartu Tanda Mahasiswa',
    deskripsi: 'KTM ditemukan di lantai koridor, sudah dititipkan ke satpam.',
    kategori: 'Kartu',
    lokasi: 'Koridor Gedung Teknik Informatika',
    waktu: DateTime(2026, 11, 12, 9, 15),
    status: ItemStatus.diserahkan,
  ),
  Item(
    id: '5',
    tipe: ItemType.hilang,
    judul: 'Tas ransel hitam',
    deskripsi: 'Ransel merk Eiger, berisi buku catatan dan charger.',
    kategori: 'Tas',
    lokasi: 'Kantin Pusat',
    waktu: DateTime(2026, 11, 11, 12, 0),
    status: ItemStatus.dilaporkan,
  ),
  Item(
    id: '6',
    tipe: ItemType.temuan,
    judul: 'HP Samsung layar retak',
    deskripsi: 'Ditemukan di bangku taman, casing transparan.',
    kategori: 'HP',
    lokasi: 'Taman Alumni',
    waktu: DateTime(2026, 11, 11, 17, 20),
    status: ItemStatus.ditemukan,
  ),
];

