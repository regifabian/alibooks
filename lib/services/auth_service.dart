import 'package:flutter/foundation.dart';
import 'address_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/supabase_config.dart';

/// Membungkus pemanggilan Supabase Auth supaya screen tidak terikat langsung
/// ke detail library gotrue. Dipakai oleh Sign In, Sign Up, dan Profile.
class AuthService {
  AuthService._();

  static GoTrueClient get _auth => Supabase.instance.client.auth;

  /// Sesi yang sedang aktif. `null` kalau user belum login.
  static Session? get currentSession => _auth.currentSession;

  /// User yang sedang login. `null` kalau belum login.
  static User? get currentUser => _auth.currentUser;

  /// Username user yang sedang login (diambil dari user_metadata saat sign up).
  /// Fallback ke bagian depan email kalau kosong.
  static String get currentUsername {
    final user = currentUser;
    if (user == null) return '';
    final meta = user.userMetadata;
    final username = meta?['username'];
    if (username is String && username.trim().isNotEmpty) return username;
    final email = user.email ?? '';
    return email.contains('@') ? email.split('@').first : email;
  }

  /// Stream perubahan state auth (login / logout / refresh token).
  static Stream<AuthState> get onAuthStateChange => _auth.onAuthStateChange;

  /// Daftar akun baru dengan email + password + username.
  static Future<bool> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    final response = await _auth.signUp(
      email: email.trim(),
      password: password,
      data: {'username': username.trim()},
    );

    if (response.user == null) {
      throw const AuthException('Pendaftaran gagal. Coba lagi.');
    }
    return response.session != null;
  }

  /// Login dengan username atau email + password.
  /// Mendukung input berupa username langsung maupun format email.
  static Future<void> signIn({
    required String usernameOrEmail,
    required String password,
  }) async {
    final input = usernameOrEmail.trim();
    String targetEmail = input;

    // Jika input bukan format email (tidak ada @), cari email berdasarkan username di tabel customers
    if (!input.contains('@')) {
      final response = await SupabaseConfig.client
          .from('customers')
          .select('email')
          .ilike('username', input)
          .maybeSingle();

      if (response == null || response['email'] == null) {
        throw const AuthException('Username tidak ditemukan.');
      }
      targetEmail = response['email'] as String;
    }

    try {
      await _auth.signInWithPassword(
        email: targetEmail,
        password: password,
      );
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('invalid login credentials')) {
        throw const AuthException('Password salah. Silakan coba lagi.');
      }
      rethrow;
    }
  }

  /// Logout. Sesi di HP selalu dihapus lebih dulu, jadi gagal menghubungi
  /// server (mis. offline) tidak menahan user di halaman Profile.
  static Future<void> signOut() async {
    AddressService.clearCache();
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Logout di server gagal: $e');
    }
  }
}
