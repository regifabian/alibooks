import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/supabase_config.dart';

/// Data profil user yang sedang login (tabel `public.customers`).
class ProfileData {
  final String username;
  final String email;
  final String? avatarUrl;

  const ProfileData({
    required this.username,
    required this.email,
    this.avatarUrl,
  });
}

/// Baca & ubah profil: foto profil, username, email, password.
/// Butuh SQL `0006_profile_edit.sql` sudah dijalankan di Supabase.
class ProfileService {
  ProfileService._();

  static const _avatarBucket = 'avatars';

  static SupabaseClient get _client => SupabaseConfig.client;

  static String _requireUserId() {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw Exception('Silakan login terlebih dahulu.');
    return id;
  }

  /// Profil user dari tabel customers.
  static Future<ProfileData?> getProfile() async {
    final userId = _requireUserId();
    final row = await _client
        .from('customers')
        .select('username, email, avatar_url')
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    return ProfileData(
      username: (row['username'] as String?) ?? '',
      email: (row['email'] as String?) ?? '',
      avatarUrl: row['avatar_url'] as String?,
    );
  }

  /// Simpan perubahan profil.
  /// - [avatarBytes] diisi kalau user memilih foto baru.
  /// - [newPassword] diisi kalau password ingin diganti (kosong = tetap).
  static Future<void> updateProfile({
    required String username,
    required String email,
    Uint8List? avatarBytes,
    String? avatarExtension,
    String? newPassword,
  }) async {
    final userId = _requireUserId();

    String? avatarUrl;
    if (avatarBytes != null) {
      avatarUrl = await _uploadAvatar(userId, avatarBytes, avatarExtension);
    }

    try {
      await _client.rpc('update_my_profile', params: {
        'p_username': username.trim(),
        'p_email': email.trim(),
        'p_avatar_url': avatarUrl,
      });
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST202' || e.message.contains('update_my_profile')) {
        throw Exception(
            'Fitur edit profil belum aktif. Jalankan SQL 0006_profile_edit.sql di Supabase.');
      }
      throw Exception(e.message);
    }

    if (newPassword != null && newPassword.isNotEmpty) {
      try {
        await _client.auth.updateUser(UserAttributes(password: newPassword));
      } on AuthException catch (e) {
        if (e.message.toLowerCase().contains('different from the old')) {
          throw Exception('Password baru harus berbeda dari password lama.');
        }
        throw Exception('Profil tersimpan, tapi password gagal diganti: ${e.message}');
      }
    }

    // Ambil ulang data user (email & username baru) ke sesi aplikasi.
    try {
      await _client.auth.refreshSession();
    } catch (_) {
      // Tidak fatal: data baru tetap tersimpan di server.
    }
  }

  /// Unggah foto ke `avatars/{userId}/avatar_<waktu>.<ext>` lalu hapus foto
  /// lama. Nama file selalu baru supaya gambar tidak tertahan cache.
  static Future<String> _uploadAvatar(
      String userId, Uint8List bytes, String? extension) async {
    final ext = switch ((extension ?? 'jpg').toLowerCase()) {
      'png' => 'png',
      'webp' => 'webp',
      _ => 'jpg',
    };
    final contentType = ext == 'jpg' ? 'image/jpeg' : 'image/$ext';
    final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final path = '$userId/$fileName';
    final storage = _client.storage.from(_avatarBucket);

    try {
      await storage.uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: contentType, upsert: true),
      );
    } on StorageException catch (e) {
      throw Exception(
          'Gagal mengunggah foto profil: ${e.message}. Pastikan SQL 0006_profile_edit.sql sudah dijalankan.');
    }

    // Bersihkan foto lama (best effort).
    try {
      final files = await storage.list(path: userId);
      final old = files
          .where((f) => f.name != fileName)
          .map((f) => '$userId/${f.name}')
          .toList();
      if (old.isNotEmpty) await storage.remove(old);
    } catch (_) {}

    return storage.getPublicUrl(path);
  }
}
