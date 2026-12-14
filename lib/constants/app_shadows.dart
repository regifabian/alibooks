import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Bayangan lembut bertinta hijau (`AppColors.forest`), bukan hitam.
class AppShadows {
  static const Color _ink = Color(0xFF14341F);

  static BoxShadow _shadow(
          double opacity, double blur, double y, double spread) =>
      BoxShadow(
        color: _ink.withValues(alpha: opacity),
        blurRadius: blur,
        offset: Offset(0, y),
        spreadRadius: spread,
      );

  /// Card.
  static final List<BoxShadow> soft = [_shadow(0.18, 24, 8, -12)];

  /// Tombol bulat dan elemen kecil.
  static final List<BoxShadow> subtle = [_shadow(0.12, 16, 4, -8)];

  /// Tombol putih di atas sampul. [subtle] terlalu tipis untuk terlihat di
  /// sampul putih.
  static final List<BoxShadow> onCover = [_shadow(0.28, 10, 2, 0)];

  /// Sampul buku.
  static final List<BoxShadow> cover = [_shadow(0.28, 28, 14, -10)];

  /// Sampul di dalam card kecil.
  static final List<BoxShadow> coverSmall = [_shadow(0.28, 14, 7, -5)];

  /// Elemen merah penuh.
  static final List<BoxShadow> danger = [
    BoxShadow(
      color: AppColors.dangerText.withValues(alpha: 0.25),
      blurRadius: 20,
      offset: const Offset(0, 8),
      spreadRadius: -10,
    ),
  ];

  /// Tombol hijau segar.
  static final List<BoxShadow> fresh = [
    BoxShadow(
      color: AppColors.fresh.withValues(alpha: 0.4),
      blurRadius: 18,
      offset: const Offset(0, 6),
      spreadRadius: -6,
    ),
  ];

  /// Bar yang menempel di bawah layar.
  static final List<BoxShadow> bar = [_shadow(0.10, 24, -6, -8)];
}
