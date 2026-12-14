import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Satu-satunya sumber gradasi.
///
/// [brand] dan [brandVertical] (kuat) hanya untuk satu elemen berani per
/// layar. [brandSubtle] (halus) untuk tombol dan elemen hijau penuh lainnya.
class AppGradients {
  static const List<Color> _brandColors = [AppColors.forest, AppColors.leaf];
  static const List<Color> _subtleColors = [AppColors.forest, AppColors.pine];

  /// Diagonal: hero Beranda, header Detail Buku, header dan edit Profile.
  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: _brandColors,
  );

  /// Atas ke bawah: panel Welcome, Sign In, dan Sign Up.
  static const LinearGradient brandVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: _brandColors,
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

  /// Tombol dan elemen merah penuh. Teks di atasnya harus putih penuh.
  static const LinearGradient danger = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.dangerText, AppColors.danger],
  );
}
