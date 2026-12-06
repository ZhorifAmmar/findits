import '../widgets/item_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart'; // variabel global `supabase`, ItemCard
import '../models/item.dart';
import '../providers/auth_provider.dart';
import 'item_detail_screen.dart';

// ===== screens/profile_screen.dart =====
// Profil pengguna yang sedang login (tabel profiles) dan daftar laporan
// miliknya (tabel items, kolom user_id).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>?> _profil;
  late Future<List<Item>> _laporan;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  void _muat() {
    final uid = supabase.auth.currentUser!.id; // tab ini hanya ada saat login
    // maybeSingle: null (bukan error) jika baris profil belum dibuat,
    // misalnya akun masih menunggu konfirmasi email.
    _profil = supabase.from('profiles').select().eq('id', uid).maybeSingle();
    _laporan = supabase
        .from('items')
        .select('*, categories(nama), drop_points(nama)')
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .then((rows) => rows.map(Item.fromMap).toList());
  }

  Future<void> _segarkan() async {
    setState(_muat);
    await Future.wait([_profil, _laporan]);
  }

  Future<void> _bukaDetail(Item item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id)),
    );
    // Laporan mungkin diubah atau dihapus di Detail, jadi muat ulang.
    if (mounted) setState(_muat);
  }

  Future<void> _keluar() async {
    final auth = context.read<AuthProvider>();
    // AuthGate otomatis menampilkan Login setelah sesi hilang.
    if (!await auth.signOut() && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Gagal keluar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: RefreshIndicator(
        onRefresh: _segarkan,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            FutureBuilder<Map<String, dynamic>?>(
              future: _profil,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) debugPrint('ProfileScreen: ${snap.error}');
                return _KartuProfil(profil: snap.data, gagal: snap.hasError);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: isLoading ? null : _keluar,
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
              child: Text(
                'Laporan saya',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            FutureBuilder<List<Item>>(
              future: _laporan,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) {
                  debugPrint('ProfileScreen: ${snap.error}');
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text('Gagal memuat laporan'),
                        TextButton(
                          onPressed: () => setState(_muat),
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  );
                }
                final items = snap.data!;
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('Belum ada laporan')),
                  );
                }
                return Column(
                  children: [
                    for (final item in items)
                      ItemCard(item: item, onTap: () => _bukaDetail(item)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _KartuProfil extends StatelessWidget {
  final Map<String, dynamic>? profil;
  final bool gagal;

  const _KartuProfil({required this.profil, required this.gagal});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final user = supabase.auth.currentUser;
    // Fallback ke metadata Auth (diisi saat registrasi) jika baris
    // profiles belum ada atau gagal dimuat.
    final meta = user?.userMetadata ?? {};
    final nama = profil?['nama'] ?? meta['nama'] ?? 'Pengguna';
    final nrp = profil?['nrp'] ?? meta['nrp'] ?? '-';

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: cs.primaryContainer,
              child: Icon(Icons.person, size: 40, color: cs.primary),
            ),
            const SizedBox(height: 12),
            Text(
              '$nama',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ListTile(
              dense: true,
              leading: const Icon(Icons.badge_outlined),
              title: Text('$nrp'),
              subtitle: const Text('NRP'),
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.email_outlined),
              title: Text(user?.email ?? '-'),
              subtitle: const Text('Email'),
            ),
            if (profil?['no_hp'] != null)
              ListTile(
                dense: true,
                leading: const Icon(Icons.phone_outlined),
                title: Text('${profil!['no_hp']}'),
                subtitle: const Text('No. HP'),
              ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.verified_user_outlined),
              title: Text('${profil?['role'] ?? 'user'}'),
              subtitle: const Text('Peran'),
            ),
            if (profil == null)
              Text(
                gagal
                    ? 'Profil gagal dimuat, data diambil dari akun.'
                    : 'Profil belum tersimpan di database.',
                style: TextStyle(color: cs.error, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }
}
