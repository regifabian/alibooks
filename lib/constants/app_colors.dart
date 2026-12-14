import 'package:material_ui/material_ui.dart';

/// Semua warna app. Jangan menulis hex atau `Colors.*` langsung di layar.
class AppColors {
  // ── Hijau ──────────────────────────────────────────────────────────────

  /// Warna utama: tombol dan bidang hijau.
  static const Color primary = Color(0xFF183C25);

  /// Navbar, judul besar, awal gradasi.
  static const Color forest = Color(0xFF14341F);

  /// Akhir gradasi, teks kategori.
  static const Color leaf = Color(0xFF2F7A4B);

  /// Teks hijau di atas [mint]. Kontras 5.4:1, [leaf] hanya 4.4:1.
  static const Color leafText = Color(0xFF256B3E);

  /// Gradasi kuat `AppGradients.brand`: gelap, tengah, terang.
  static const Color brandDark = Color(0xFF0F2A18);
  static const Color brandMid = Color(0xFF1E5A36);
  static const Color brandLight = Color(0xFF3A8F5B);

  /// Aksen kecil.
  static const Color moss = Color(0xFF7DB88A);

  /// Pill aktif, tombol sekunder, latar ikon.
  static const Color mint = Color(0xFFDDEFE2);

  // ── Emas (hanya panel Welcome, Sign In, dan Sign Up) ───────────────────

  static const Color goldLight = Color(0xFFF6D88A);
  static const Color gold = Color(0xFFE3B552);
  static const Color goldDeep = Color(0xFFC98F2E);

  /// Link emas. [goldLight] kurang kontras di ujung terang panel.
  static const Color goldLink = Color(0xFFFBE7B0);

  // ── Latar ──────────────────────────────────────────────────────────────

  /// Latar semua layar.
  static const Color background = Color(0xFFEEF4EF);

  static const Color white = Color(0xFFFFFFFF);

  /// Panel ringkasan di atas card putih.
  static const Color surfaceSoft = Color(0xFFF4F8F5);

  static const Color inputBackground = Color(0xFFF4F8F5);

  /// Tombol kecil netral.
  static const Color cardBackground = Color(0xFFEEF4EF);

  /// Hanya untuk kasus darurat, jangan dipakai sebagai garis pemisah.
  static const Color border = Color(0xFFE2EBE4);

  // ── Teks ───────────────────────────────────────────────────────────────

  static const Color textDark = Color(0xFF1A2A20);

  /// Teks sekunder. Kontras di atas putih 5.5:1.
  static const Color textGrey = Color(0xFF5F6B63);

  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Bahaya dan peringatan ──────────────────────────────────────────────

  /// Hapus, logout, hati aktif, error.
  static const Color danger = Color(0xFFD14343);
  static const Color dangerSoft = Color(0xFFFCE8E6);

  /// Teks dan ikon merah di atas [dangerSoft]. Kontras 5.6:1, [danger]
  /// hanya 3.9:1.
  static const Color dangerText = Color(0xFFB42318);

  /// Ujung gradasi `AppGradients.danger`.
  static const Color dangerDark = Color(0xFF9B1C1C);
  static const Color dangerLight = Color(0xFFE05252);

  /// Perlu perhatian user, mis. pembayaran masuk setelah pesanan ditutup.
  static const Color warning = Color(0xFFB45309);

  // ── Status pesanan (latar lembut + teks) ───────────────────────────────

  static const Color statusPendingSoft = Color(0xFFDBEAFE);
  static const Color statusPending = Color(0xFF1D4ED8);
  static const Color statusProcessingSoft = Color(0xFFFEF3C7);
  static const Color statusProcessing = Color(0xFFB45309);
  static const Color statusCompletedSoft = Color(0xFFDCFCE7);
  static const Color statusCompleted = Color(0xFF15803D);
  static const Color statusCancelledSoft = Color(0xFFFEE2E2);
  static const Color statusCancelled = dangerText;
  static const Color statusExpiredSoft = Color(0xFFE5E7EB);
  static const Color statusExpired = Color(0xFF4B5563);
}
