import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Gaya teks app. Skala ukuran: 11, 12, 13, 14, 16, 18, 20, 22, 26.
///
/// Bricolage Grotesque untuk judul, harga, dan angka besar.
/// Plus Jakarta Sans untuk teks lain.
class AppText {
  static TextStyle _display(double size, Color color) =>
      GoogleFonts.bricolageGrotesque(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.25,
      );

  static TextStyle _text(double size, FontWeight weight, Color? color,
          [double height = 1.4]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  // ── Bricolage Grotesque ────────────────────────────────────────────────

  /// Nama app.
  static TextStyle display([Color color = AppColors.forest]) =>
      _display(26, color);

  /// Judul buku di detail, judul panel, angka besar.
  static TextStyle headline([Color color = AppColors.forest]) =>
      _display(22, color);

  /// Judul popup.
  static TextStyle dialogTitle([Color color = AppColors.forest]) =>
      _display(20, color);

  /// Judul layar.
  static TextStyle title([Color color = AppColors.forest]) =>
      _display(18, color);

  /// Judul section.
  static TextStyle section([Color color = AppColors.forest]) =>
      _display(16, color);

  /// Harga di card.
  static TextStyle price([Color color = AppColors.forest]) =>
      _display(14, color);

  // ── Plus Jakarta Sans ──────────────────────────────────────────────────

  /// Isi input.
  static TextStyle bodyLarge([Color color = AppColors.textDark]) =>
      _text(14, FontWeight.w400, color);

  static TextStyle body([Color color = AppColors.textDark]) =>
      _text(13, FontWeight.w400, color, 1.5);

  /// Judul buku di card dan baris buku, dan label tebal di atas warna.
  static TextStyle bookTitle([Color color = AppColors.textDark]) =>
      _text(14, FontWeight.w700, color);

  /// Judul kecil: judul card, baris menu.
  static TextStyle bodyStrong([Color color = AppColors.textDark]) =>
      _text(14, FontWeight.w600, color);

  /// Label form, chip, link.
  static TextStyle label([Color color = AppColors.textDark]) =>
      _text(13, FontWeight.w600, color);

  static TextStyle caption([Color color = AppColors.textGrey]) =>
      _text(12, FontWeight.w400, color);

  /// Tanpa warna, supaya mengikuti `foregroundColor` tombol.
  static TextStyle button([Color? color]) =>
      _text(14, FontWeight.w600, color, 1.2);

  /// Teks tombol di panel Welcome, Sign In, dan Sign Up.
  static TextStyle buttonStrong([Color? color]) =>
      _text(14, FontWeight.w700, color, 1.2);

  static TextStyle badge([Color color = AppColors.textDark]) =>
      _text(11, FontWeight.w600, color, 1.3);

  /// Teks terkecil: tanggal, keterangan pendek.
  static TextStyle small([Color color = AppColors.textGrey]) =>
      _text(11, FontWeight.w400, color);
}
