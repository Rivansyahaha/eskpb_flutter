import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Kegagalan auth dengan pesan yang siap ditampilkan ke pengguna.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Pembungkus supabase.auth. Layar tidak memanggil Supabase langsung.
class AuthService {
  GoTrueClient get _auth => Supabase.instance.client.auth;

  Session? get currentSession => _auth.currentSession;
  User? get currentUser => _auth.currentUser;
  Stream<AuthState> get authChanges => _auth.onAuthStateChange;

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithPassword(email: email.trim(), password: password);
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyMessage(e));
    } on TimeoutException {
      throw const AuthFailure('Koneksi terlalu lama. Coba lagi sebentar.');
    } catch (_) {
      throw const AuthFailure(
        'Tidak dapat terhubung ke server. Periksa koneksi internetmu.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyMessage(e));
    } catch (_) {
      throw const AuthFailure('Gagal keluar. Coba lagi.');
    }
  }

  static String _friendlyMessage(AuthException e) {
    final msg = e.message.toLowerCase();
    if (e.statusCode == '429' || msg.contains('rate limit')) {
      return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email belum diverifikasi. Cek kotak masuk emailmu.';
    }
    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid credentials')) {
      return 'Email atau password salah.';
    }
    return 'Gagal masuk. Coba lagi.';
  }
}
