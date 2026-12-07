import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi Supabase untuk aplikasi Flutter Ali Books.
///
/// Nilai [supabaseUrl] & [supabaseAnonKey] diambil dari file `.env.local`
/// project alibooks-admin (NEXT_PUBLIC_SUPABASE_URL &
/// NEXT_PUBLIC_SUPABASE_ANON_KEY). Dua project (app Flutter + admin Next.js)
/// membaca dan menulis ke database yang sama.
///
/// Catatan keamanan: anon/publishable key memang didesain aman untuk berada
/// di sisi client (termasuk app mobile). Yang HARUS dirahasiakan adalah
/// service_role key — key itu hanya dipakai di sisi server (admin Next.js),
/// tidak pernah ada di app Flutter ini.
class SupabaseConfig {
  SupabaseConfig._();

  /// URL project Supabase.
  static const String supabaseUrl =
      'https://hezkitrixjiemzegtacg.supabase.co';

  /// Publishable / anon key. Aman ditaruh di client app.
  static const String supabaseAnonKey =
      'sb_publishable_DAtatlVrhbmI20zkyiLpwg_osJKVf2S';

  /// Inisialisasi client Supabase. Dipanggil sekali saat app start.
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
    );
  }

  /// Shortcut ke instance SupabaseClient setelah [initialize] dipanggil.
  static SupabaseClient get client => Supabase.instance.client;
}
