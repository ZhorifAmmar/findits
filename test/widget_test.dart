// Tes unit untuk model Item. Tes bawaan template (counter MyApp) diganti
// karena aplikasi FindIts membutuhkan Supabase saat dijalankan penuh.
import 'package:flutter_test/flutter_test.dart';

import 'package:findits/models/item.dart';

void main() {
  test('Item.fromMap membaca baris tabel items beserta relasinya', () {
    final item = Item.fromMap({
      'id': 'abc',
      'tipe': 'temuan',
      'judul': 'Kunci motor',
      'deskripsi': 'Gantungan biru',
      'category_id': 3,
      'categories': {'nama': 'Kunci'},
      'lokasi_nama': 'Parkiran',
      'waktu_kejadian': '2026-12-01T03:00:00Z',
      'status': 'Dalam Verifikasi',
      'drop_point_id': 'dp1',
      'drop_points': {'nama': 'Perpustakaan Pusat ITS'},
    });

    expect(item.tipe, ItemType.temuan);
    expect(item.kategori, 'Kunci');
    expect(item.status, ItemStatus.dalamVerifikasi);
    expect(item.dropPointNama, 'Perpustakaan Pusat ITS');
  });

  test('Label status sama dengan nilai CHECK constraint di database', () {
    expect(ItemStatus.values.map((s) => s.label).toList(),
        ['Dilaporkan', 'Ditemukan', 'Dalam Verifikasi', 'Diserahkan']);
  });
}
