import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/auth_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/item_provider.dart';
import 'screens/admin_shell.dart';
import 'screens/main_shell.dart';
import 'screens/login_screen.dart';
import 'theme/theme.dart';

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
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: MaterialApp(
        title: 'FindIts',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.light,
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
    final auth = context.watch<AuthProvider>();
    if (auth.session == null) return const LoginScreen();
    if (!auth.roleLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.isAdmin ? const AdminShell() : const MainShell();
  }
}

