import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import 'pressable_scale.dart';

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
    this.shadow = true,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final touch = math.max(size, AppLayout.minTouch);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: touch,
            height: touch,
            child: Center(
              child: PressableScale(
                enabled: onTap != null,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: gradient == null ? background : null,
                    gradient: gradient,
                    shape: BoxShape.circle,
                    boxShadow: shadow ? shadows ?? AppShadows.subtle : null,
                  ),
                  child: Icon(icon,
                      size: iconSize ?? size * 0.45, color: foreground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
