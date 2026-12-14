import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import 'pressable.dart';

/// Tombol ikon bulat. Area sentuhnya minimal 44 px walau lingkarannya
/// lebih kecil. [tooltip] juga dibacakan oleh pembaca layar.
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final double size;
  final double? iconSize;
  final Color background;

  /// Kalau diisi, dipakai menggantikan [background].
  final Gradient? gradient;
  final Color foreground;
  /// Warna ikon selama ditekan. Bawaan: warna lingkaran dan ikon bertukar.
  final Color? pressedForeground;
  final bool shadow;

  /// Pengganti [AppShadows.subtle] kalau latarnya butuh bayangan lebih jelas.
  final List<BoxShadow>? shadows;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = AppLayout.minTouch,
    this.iconSize,
    this.background = AppColors.white,
    this.gradient,
    this.foreground = AppColors.primary,
    this.pressedForeground,
    this.shadow = true,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final touch = math.max(size, AppLayout.minTouch);
    // Lingkaran hijau menjadi putih bergaris hijau, yang lain menjadi hijau.
    final filled = gradient != null;
    final pressedFg = pressedForeground ??
        (filled
            ? AppColors.forest
            : background.a == 0
                ? AppColors.white
                : background);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: Pressable(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          builder: (_, pressed) => SizedBox(
            width: touch,
            height: touch,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: filled ? null : background,
                  gradient: gradient,
                  shape: BoxShape.circle,
                  boxShadow: shadow ? shadows ?? AppShadows.subtle : null,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: (filled ? AppColors.white : AppColors.forest)
                        .withValues(alpha: pressed),
                    shape: BoxShape.circle,
                    border: filled && pressed > 0
                        ? Border.all(
                            color: AppColors.forest.withValues(alpha: pressed),
                            width: 1.5)
                        : null,
                  ),
                  child: Icon(icon,
                      size: iconSize ?? size * 0.45,
                      color: Color.lerp(foreground, pressedFg, pressed)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
