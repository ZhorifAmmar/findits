import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../main.dart'; // variabel global `supabase`

// ===== screens/drop_point_map_screen.dart =====
// Peta titik serah barang temuan (Fitur B). Data dari tabel drop_points,
// peta dari OpenStreetMap lewat flutter_map.
class DropPointMapScreen extends StatefulWidget {
  const DropPointMapScreen({super.key});

  @override
  State<DropPointMapScreen> createState() => _DropPointMapScreenState();
}

class _DropPointMapScreenState extends State<DropPointMapScreen> {
  // Pusat awal: kampus ITS Sukolilo.
  static const _pusatIts = LatLng(-7.2819, 112.7948);

  late Future<List<Map<String, dynamic>>> _dropPoints;

  @override
  void initState() {
    super.initState();
    _dropPoints = _ambil();
  }

  Future<List<Map<String, dynamic>>> _ambil() async {
    final rows = await supabase.from('drop_points').select().order('nama');
    // Lewati baris yang belum punya koordinat supaya marker tidak error.
    return rows
        .where((m) => m['latitude'] != null && m['longitude'] != null)
        .toList();
  }

  void _cobaLagi() => setState(() => _dropPoints = _ambil());

  void _tampilkanDetail(Map<String, dynamic> dp) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dp['nama'] as String? ?? 'Drop point',
                style: Theme.of(ctx).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _baris(Icons.place, dp['deskripsi'] as String? ?? '-'),
              if (dp['jam_operasional'] != null)
                _baris(Icons.schedule, dp['jam_operasional'] as String),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baris(IconData icon, String teks) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(teks)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Peta Drop Point')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _dropPoints,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            debugPrint('DropPointMapScreen: ${snap.error}');
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat drop point'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _cobaLagi,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }
          final data = snap.data!;
          if (data.isEmpty) {
            // RLS tanpa policy select juga menghasilkan daftar kosong.
            return const Center(child: Text('Belum ada drop point'));
          }

          return FlutterMap(
            options: const MapOptions(
              initialCenter: _pusatIts,
              initialZoom: 16,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.findits',
              ),
              MarkerLayer(
                markers: [
                  for (final dp in data)
                    Marker(
                      // latitude/longitude bisa int atau double dari JSON.
                      point: LatLng(
                        (dp['latitude'] as num).toDouble(),
                        (dp['longitude'] as num).toDouble(),
                      ),
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () => _tampilkanDetail(dp),
                        child: Icon(
                          Icons.location_on,
                          size: 44,
                          color: cs.primary,
                          semanticLabel: dp['nama'] as String?,
                        ),
                      ),
                    ),
                ],
              ),
              // Atribusi wajib menurut kebijakan tile OpenStreetMap.
              SimpleAttributionLayer(
                builder: (_) => const Text('© OpenStreetMap contributors'),
              ),
            ],
          );
        },
      ),
    );
  }
}
