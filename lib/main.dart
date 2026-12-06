import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/item.dart';
import 'providers/auth_provider.dart';
import 'providers/item_provider.dart';
import 'screens/item_detail_screen.dart';
import 'screens/main_shell.dart';
import 'screens/report_form_screen.dart';

// ===== main.dart =====
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pyrbjwhiswevnzipbrkr.supabase.co',
    publishableKey: 'sb_publishable_r4K2bIUJUYe8IuU5JEzXVg_d4YJirUW',
  );

  runApp(const FindItsApp());
}

// Akses cepat ke Supabase dari file mana pun
final supabase = Supabase.instance.client;

class FindItsApp extends StatelessWidget {
  const FindItsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider di atas MaterialApp supaya semua layar bisa membaca
    // AuthProvider. Provider lain (misalnya items) nanti ditambah di sini.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ItemProvider()),
      ],
      child: MaterialApp(
        title: 'FindIts',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF8E2C55),
          useMaterial3: true,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

// Pemeriksa sesi: otomatis berganti layar saat login/logout karena
// AuthProvider memanggil notifyListeners() dari onAuthStateChange.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.select<AuthProvider, Session?>((a) => a.session);
    return session != null ? const MainShell() : const LoginScreen();
  }
}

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

// ===== widgets/status_badge.dart =====
class StatusBadge extends StatelessWidget {
  final ItemStatus status;

  const StatusBadge({super.key, required this.status});

  Color get _color {
    switch (status) {
      case ItemStatus.dilaporkan:
        return Colors.blueGrey;
      case ItemStatus.ditemukan:
        return Colors.orange;
      case ItemStatus.dalamVerifikasi:
        return Colors.indigo;
      case ItemStatus.diserahkan:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

// ===== widgets/item_card.dart =====
class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback? onTap;

  const ItemCard({super.key, required this.item, this.onTap});

  IconData _icon(String kategori) {
    switch (kategori) {
      case 'Dompet':
        return Icons.account_balance_wallet;
      case 'HP':
        return Icons.smartphone;
      case 'Kunci':
        return Icons.vpn_key;
      case 'Kartu':
        return Icons.badge;
      case 'Tas':
        return Icons.backpack;
      case 'Laptop':
        return Icons.laptop;
      default:
        return Icons.inventory_2;
    }
  }

  String _fmt(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} $hh:$mi';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isLost = item.tipe == ItemType.hilang;
    final tipeColor = isLost ? Colors.red : Colors.teal;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _icon(item.kategori),
                  size: 32,
                  color: cs.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: tipeColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isLost ? 'HILANG' : 'TEMUAN',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(status: item.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.place, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.lokasi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          _fmt(item.waktu),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== screens/login_screen.dart =====
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signIn(_email.text.trim(), _password.text);
    // Kalau berhasil, AuthGate yang memindahkan ke Beranda.
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Gagal masuk')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: cs.primaryContainer,
                    child: Icon(Icons.search, size: 48, color: cs.primary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'FindIts',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cs.primary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  const Text('Temukan barangmu kembali di lingkungan ITS'),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Email wajib diisi';
                      }
                      if (!v.contains('@')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    obscureText: _hidePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_hidePassword
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password wajib diisi';
                      if (v.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      // null = tombol nonaktif selama proses login
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Masuk'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text('Belum punya akun? Daftar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===== screens/register_screen.dart =====
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nrp = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _nama.dispose();
    _nrp.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    // Diambil sebelum await agar tidak memakai context setelah async gap.
    final messenger = ScaffoldMessenger.of(context);
    final ok = await auth.signUp(
      _nama.text.trim(),
      _nrp.text.trim(),
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Gagal mendaftar')),
      );
      return;
    }
    // Ada sesi = langsung login, AuthGate di bawah halaman ini sudah
    // menampilkan Beranda. Tanpa sesi = konfirmasi email aktif.
    messenger.showSnackBar(SnackBar(
      content: Text(auth.session != null
          ? 'Akun berhasil dibuat. Selamat datang!'
          : 'Akun dibuat. Cek email untuk konfirmasi, lalu masuk.'),
    ));
    Navigator.pop(context);
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      );

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  decoration: _dec('Nama lengkap', Icons.person_outline),
                  validator: (v) => _required(v, 'Nama'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nrp,
                  keyboardType: TextInputType.number,
                  decoration: _dec('NRP / identitas', Icons.badge_outlined),
                  validator: (v) => _required(v, 'NRP'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _dec('Email', Icons.email_outlined),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Email wajib diisi';
                    }
                    if (!v.contains('@')) return 'Format email tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  obscureText: _hidePassword,
                  decoration: _dec('Password', Icons.lock_outline).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(_hidePassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password wajib diisi';
                    if (v.length < 6) return 'Minimal 6 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirm,
                  obscureText: true,
                  decoration:
                      _dec('Konfirmasi password', Icons.lock_reset_outlined),
                  validator: (v) =>
                      v != _password.text ? 'Password tidak sama' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: isLoading ? null : _submit,
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Daftar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===== screens/home_screen.dart =====
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _kategori = 'Semua';

  @override
  void initState() {
    super.initState();
    // Muat data asli + opsi kategori sekali saat Beranda dibuka.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<ItemProvider>();
      p.fetchItems();
      p.loadOptions();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Item> _filter(List<Item> source) {
    final q = _query.toLowerCase();
    return source.where((i) {
      final matchQuery = q.isEmpty ||
          i.judul.toLowerCase().contains(q) ||
          i.deskripsi.toLowerCase().contains(q);
      final matchKategori = _kategori == 'Semua' || i.kategori == _kategori;
      return matchQuery && matchKategori;
    }).toList();
  }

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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('FindIts'),
          actions: [
            IconButton(
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                if (!await auth.signOut() && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(auth.errorMessage ?? 'Gagal keluar'),
                    ),
                  );
                }
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Hilang'),
              Tab(text: 'Temuan'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _bukaFormLaporan,
          icon: const Icon(Icons.add),
          label: const Text('Lapor'),
        ),
        body: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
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

            // Category chips
            Consumer<ItemProvider>(
              builder: (context, provider, _) {
                final options = <String>[
                  'Semua',
                  ...provider.categories.map((c) => c.nama),
                ];
                if (provider.categories.isEmpty) {
                  options.addAll(const [
                    'Dompet',
                    'HP',
                    'Kunci',
                    'Kartu',
                    'Tas',
                    'Laptop',
                    'Lainnya',
                  ]);
                }
                return SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    itemCount: options.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final k = options[i];
                      return FilterChip(
                        label: Text(k),
                        selected: _kategori == k,
                        onSelected: (_) => setState(() => _kategori = k),
                      );
                    },
                  ),
                );
              },
            ),

            // Tab views: Hilang / Temuan
            Expanded(
              child: Consumer<ItemProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.items.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.errorMessage != null &&
                      provider.items.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, size: 48),
                            const SizedBox(height: 12),
                            Text(
                              provider.errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () => provider.fetchItems(),
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return TabBarView(
                    children: [
                      _ItemList(
                        items: _filter(
                          provider.items
                              .where((i) => i.tipe == ItemType.hilang)
                              .toList(),
                        ),
                        onRefresh: provider.fetchItems,
                      ),
                      _ItemList(
                        items: _filter(
                          provider.items
                              .where((i) => i.tipe == ItemType.temuan)
                              .toList(),
                        ),
                        onRefresh: provider.fetchItems,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Daftar barang dengan pull-to-refresh dan navigasi ke Detail.
class _ItemList extends StatelessWidget {
  final List<Item> items;
  final Future<void> Function() onRefresh;

  const _ItemList({required this.items, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Center(child: Text('Tidak ada laporan yang cocok')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          return ItemCard(
            item: item,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ItemDetailScreen(itemId: item.id),
              ),
            ),
          );
        },
      ),
    );
  }
}

