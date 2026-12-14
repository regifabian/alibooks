import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Satu-satunya sumber gradasi hijau. Pakai seperlunya, hanya untuk satu
/// elemen berani per layar.
class AppGradients {
  static const List<Color> _brandColors = [AppColors.forest, AppColors.leaf];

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
}
