import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_shadows.dart';
import '../constants/app_text.dart';
import 'pressable_scale.dart';

enum AppButtonVariant {
  primary,
  secondary,
  danger,
  dangerSoft,
  outline,

  /// Di atas bidang hijau: mint dengan teks hijau tua.
  onDark,

  /// Di atas bidang hijau: garis dan teks putih.
  onDarkOutline,

  /// Emas, untuk aksi utama di panel Welcome, Sign In, dan Sign Up saja.
  onDarkAccent,

  /// Garis emas, pendamping [onDarkAccent].
  onDarkOutlineAccent,
}

/// Tombol teks berbentuk pill. Saat [isLoading], tombol tidak bisa ditekan.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// true = ikon di kanan teks.
  final bool iconAtEnd;
  final bool isLoading;

  /// true = pill kecil untuk aksi di dalam card. Area sentuhnya tetap 48 px.
  final bool compact;

  /// true = selebar ruang yang tersedia.
  final bool expand;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.iconAtEnd = false,
    this.isLoading = false,
    this.compact = false,
    this.expand = true,
  });

  /// Latar bergradasi untuk varian berwarna penuh. null = warna polos.
  Gradient? get _gradient => switch (variant) {
        AppButtonVariant.primary => AppGradients.brandSubtle,
        AppButtonVariant.danger => AppGradients.dangerUnderText,
        AppButtonVariant.onDarkAccent => AppGradients.gold,
        _ => null,
      };

  bool get _isAccent =>
      variant == AppButtonVariant.onDarkAccent ||
      variant == AppButtonVariant.onDarkOutlineAccent;

  (Color bg, Color fg, Color? border) get _colors => switch (variant) {
        AppButtonVariant.primary => (AppColors.primary, AppColors.white, null),
        AppButtonVariant.secondary => (AppColors.mint, AppColors.forest, null),
        AppButtonVariant.danger => (AppColors.danger, AppColors.white, null),
        AppButtonVariant.dangerSoft => (
            AppColors.dangerSoft,
            AppColors.dangerText,
            null
          ),
        AppButtonVariant.outline => (
            AppColors.white,
            AppColors.textDark,
            AppColors.moss.withValues(alpha: 0.6)
          ),
        AppButtonVariant.onDark => (AppColors.mint, AppColors.forest, null),
        AppButtonVariant.onDarkOutline => (
            Colors.transparent,
            AppColors.white,
            AppColors.white.withValues(alpha: 0.8)
          ),
        AppButtonVariant.onDarkAccent => (AppColors.gold, AppColors.forest, null),
        AppButtonVariant.onDarkOutlineAccent => (
            AppColors.white.withValues(alpha: 0.08),
            AppColors.white,
            AppColors.goldLight
          ),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _colors;
    final gradient = _gradient;
    final gold = variant == AppButtonVariant.onDarkAccent;
    final enabled = onPressed != null && !isLoading;
    final iconWidget = icon == null ? null : Icon(icon, size: 18, color: fg);

    final Widget content = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        // Satu baris: kalau huruf HP besar, isi tombol mengecil.
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconWidget != null && !iconAtEnd) ...[
                  iconWidget,
                  const SizedBox(width: 8),
                ],
                Text(label, maxLines: 1, style: _isAccent
                        ? AppText.buttonStrong(fg)
                        : AppText.button(fg)),
                if (iconWidget != null && iconAtEnd) ...[
                  const SizedBox(width: 8),
                  iconWidget,
                ],
              ],
            ),
          );

    return PressableScale(
      enabled: enabled,
      child: Opacity(
        // Tombol nonaktif dipudarkan; saat loading warnanya tetap.
        opacity: onPressed == null && !isLoading ? 0.5 : 1,
        child: Container(
          width: expand ? double.infinity : null,
          decoration: gold
              ? ShapeDecoration(
                  shape: const StadiumBorder(), shadows: AppShadows.gold)
              : null,
          child: TextButton(
            onPressed: enabled ? onPressed : null,
            style: TextButton.styleFrom(
              backgroundColor: bg,
              disabledBackgroundColor: bg,
              backgroundBuilder: gradient == null
                  ? null
                  : (_, __, child) => DecoratedBox(
                        decoration: BoxDecoration(gradient: gradient),
                        child: gold
                            ? DecoratedBox(
                                decoration: BoxDecoration(
                                    gradient: AppGradients.goldShine),
                                child: child,
                              )
                            : child,
                      ),
              tapTargetSize: MaterialTapTargetSize.padded,
              minimumSize: compact ? const Size(56, 36) : const Size(64, 52),
              padding: compact
                  ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                  : const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: const StadiumBorder(),
              side: border == null
                  ? BorderSide.none
                  : BorderSide(color: border, width: _isAccent ? 1.5 : 1.4),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
