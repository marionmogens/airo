import 'package:supabase_flutter/supabase_flutter.dart';

const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

class AuthResult {
  final bool ok;
  final String? message;
  final bool needsConfirm;
  const AuthResult({required this.ok, this.message, this.needsConfirm = false});
}

/// Login memakai Supabase. Jika URL/kunci belum diberikan lewat --dart-define,
/// fitur login nonaktif dan aplikasi berjalan sebagai tamu.
class AuthService {
  static bool get enabled =>
      _supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty;

  static Future<void> init() async {
    if (!enabled) return;
    await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);
  }

  static SupabaseClient get _client => Supabase.instance.client;

  static User? get user => enabled ? _client.auth.currentUser : null;

  static Stream<AuthState> get changes => _client.auth.onAuthStateChange;

  static Future<AuthResult> signIn(String email, String password) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
      return const AuthResult(ok: true);
    } on AuthException catch (e) {
      return AuthResult(ok: false, message: _friendly(e.message));
    } catch (_) {
      return const AuthResult(
        ok: false,
        message: 'Tidak bisa terhubung. Periksa internet kamu.',
      );
    }
  }

  static Future<AuthResult> signUp(
    String email,
    String password,
    String name,
  ) async {
    try {
      final res = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );
      if (res.session == null) {
        return const AuthResult(
          ok: true,
          needsConfirm: true,
          message: 'Akun dibuat. Cek email kamu untuk konfirmasi, lalu masuk.',
        );
      }
      return const AuthResult(ok: true);
    } on AuthException catch (e) {
      return AuthResult(ok: false, message: _friendly(e.message));
    } catch (_) {
      return const AuthResult(
        ok: false,
        message: 'Tidak bisa terhubung. Periksa internet kamu.',
      );
    }
  }

  static Future<void> signOut() async {
    if (!enabled) return;
    await _client.auth.signOut();
  }

  static String _friendly(String raw) {
    final m = raw.toLowerCase();
    if (m.contains('invalid login')) return 'Email atau kata sandi salah.';
    if (m.contains('already registered') ||
        m.contains('already been registered')) {
      return 'Email ini sudah terdaftar. Coba masuk.';
    }
    if (m.contains('not confirmed')) {
      return 'Email belum dikonfirmasi. Cek kotak masuk kamu.';
    }
    if (m.contains('rate limit') || m.contains('too many')) {
      return 'Terlalu sering mencoba. Tunggu sebentar ya.';
    }
    if (m.contains('password'))
      return 'Kata sandi belum memenuhi syarat (minimal 6 karakter).';
    return 'Gagal: $raw';
  }
}
