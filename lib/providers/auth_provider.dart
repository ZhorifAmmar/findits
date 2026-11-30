import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../main.dart'; // variabel global `supabase`

// ===== providers/auth_provider.dart =====
// Menyimpan status login dan menjadi satu-satunya tempat yang memanggil
// Supabase Auth. Layar cukup membaca state ini lewat Provider.
class AuthProvider extends ChangeNotifier {
  // Sesi awal diambil dari penyimpanan lokal (dipulihkan otomatis oleh
  // supabase_flutter), jadi pengguna tetap login setelah aplikasi dibuka lagi.
  Session? session = supabase.auth.currentSession;
  bool isLoading = false;
  String? errorMessage;

  late final StreamSubscription<AuthState> _authSub;

  AuthProvider() {
    // Setiap login, logout, atau refresh token, perbarui state lalu
    // beri tahu widget yang mendengarkan (misalnya AuthGate).
    _authSub = supabase.auth.onAuthStateChange.listen((data) {
      session = data.session;
      notifyListeners();
    });
  }

  User? get user => session?.user;

  Future<bool> signIn(String email, String password) {
    return _jalankan(() async {
      final res = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      // Akun yang mendaftar saat konfirmasi email aktif belum punya baris
      // profiles (saat itu belum ada sesi). Buat sekarang dari metadata.
      final u = res.user;
      if (u != null) {
        await _simpanProfil(
          u.id,
          u.userMetadata?['nama'] as String? ?? '',
          u.userMetadata?['nrp'] as String? ?? '',
        );
      }
    });
  }

  /// Mengembalikan true jika akun berhasil dibuat. Cek [session] setelahnya:
  /// null berarti konfirmasi email aktif dan pengguna harus cek email dulu.
  Future<bool> signUp(String nama, String nrp, String email, String password) {
    return _jalankan(() async {
      final res = await supabase.auth.signUp(
        email: email,
        password: password,
        // Disimpan juga di metadata Auth, dipakai signIn() jika profil
        // belum sempat dibuat karena konfirmasi email.
        data: {'nama': nama, 'nrp': nrp},
      );
      // Jika konfirmasi email aktif, session null dan insert akan ditolak
      // RLS (auth.uid() kosong). Profil dibuat saat login pertama.
      if (res.session != null && res.user != null) {
        await _simpanProfil(res.user!.id, nama, nrp);
      }
    });
  }

  Future<bool> signOut() => _jalankan(() => supabase.auth.signOut());

  // Insert baris profiles. ignoreDuplicates = "ON CONFLICT DO NOTHING",
  // jadi aman dipanggil berkali-kali dan hanya butuh policy insert.
  Future<void> _simpanProfil(String id, String nama, String nrp) async {
    try {
      await supabase.from('profiles').upsert(
        {'id': id, 'nama': nama, 'nrp': nrp, 'role': 'user'},
        onConflict: 'id',
        ignoreDuplicates: true,
      );
    } on PostgrestException {
      // Profil gagal disimpan: batalkan sesi supaya pengguna tidak masuk
      // Beranda sambil melihat pesan error. Profil dicoba lagi saat login.
      await supabase.auth.signOut();
      rethrow;
    }
  }

  // Pola yang sama untuk semua aksi: nyalakan loading, tangkap error,
  // ubah error jadi pesan bahasa Indonesia. Hasil true = berhasil.
  Future<bool> _jalankan(Future<void> Function() aksi) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await aksi();
      return true;
    } on AuthException catch (e) {
      errorMessage = _pesanAuth(e);
    } on PostgrestException catch (e) {
      errorMessage = _pesanDb(e);
    } catch (_) {
      errorMessage =
          'Terjadi kesalahan. Periksa koneksi internet lalu coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  // Pesan dari Supabase berbahasa Inggris; cocokkan kata kuncinya.
  String _pesanAuth(AuthException e) {
    final m = e.message.toLowerCase();
    if (e is AuthRetryableFetchException) {
      return 'Tidak bisa terhubung ke server. Periksa koneksi internet.';
    }
    if (e.statusCode == '429' || m.contains('rate limit')) {
      return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
    }
    if (m.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (m.contains('already registered') || m.contains('already exists')) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }
    if (m.contains('not confirmed')) {
      return 'Email belum dikonfirmasi. Cek kotak masuk email kamu.';
    }
    if (m.contains('password')) {
      return 'Password tidak memenuhi syarat (minimal 6 karakter).';
    }
    if (m.contains('email')) return 'Format email tidak valid.';
    return 'Autentikasi gagal. Coba lagi.';
  }

  String _pesanDb(PostgrestException e) {
    switch (e.code) {
      case '42501': // ditolak Row Level Security
        return 'Akses database ditolak. Policy tabel profiles belum dibuat.';
      case '23505': // duplikat unique key, misalnya NRP sudah dipakai
        return 'Data profil sudah terdaftar.';
      default:
        return 'Gagal menyimpan data profil. Coba lagi.';
    }
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }
}
