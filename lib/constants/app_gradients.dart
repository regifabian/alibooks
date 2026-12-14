import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Satu-satunya sumber gradasi.
///
/// [brand] dan [brandVertical] (kuat) hanya untuk satu elemen berani per
/// layar. [brandSubtle] (lebih sempit) untuk tombol dan elemen hijau penuh lainnya.
class AppGradients {
  static const List<Color> _brandColors = [
    AppColors.brandDark,
    AppColors.brandMid,
    AppColors.brandLight,
  ];
  static const List<Color> _subtleColors = [AppColors.forest, AppColors.leaf];

  /// Diagonal: hero Beranda, header Detail Buku, header dan edit Profile.
  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: _brandColors,
    stops: [0, 0.5, 1],
  );

  /// Atas ke bawah: panel Welcome, Sign In, dan Sign Up.
  static const LinearGradient brandVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: _brandColors,
    // Warna tengah digeser turun supaya tombol dan tautan di bawah form
    // tetap jelas terhadap panel.
    stops: [0, 0.82, 1],
  );

  /// Tombol utama, pill aktif, tombol keranjang, snackbar.
  static const LinearGradient brandSubtle = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: _subtleColors,
  );

  /// [brandSubtle] dari kiri ke kanan, untuk navbar.
  static const LinearGradient brandSubtleHorizontal =
      LinearGradient(colors: _subtleColors);

  /// Card Logout dan ikon popup. Teks putih hanya di sisi kiri.
  static const LinearGradient danger = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.dangerDark, AppColors.dangerLight],
  );

  /// [danger] dengan ujung terang di luar bidang, untuk tombol dan snackbar
  /// yang teksnya sampai ke sisi kanan.
  static const LinearGradient dangerUnderText = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment(1.5, 1),
    colors: [AppColors.dangerDark, AppColors.dangerLight],
  );

  /// Tombol utama di panel Welcome, Sign In, dan Sign Up.
  static const LinearGradient fresh = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.freshLight, AppColors.fresh],
  );

  /// Kilau putih tipis di bagian atas, ditumpuk di atas [fresh].
  static final LinearGradient freshShine = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.white.withValues(alpha: 0.22),
      AppColors.white.withValues(alpha: 0),
    ],
    stops: const [0, 0.45],
  );
}
