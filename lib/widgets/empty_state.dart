import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';

/// Kondisi kosong atau gagal memuat.
class EmptyState extends StatelessWidget {
  static const double _imageSize = 140;
  static const double _textWidth = 280;

  /// Letak blok sedikit di atas tengah, supaya terlihat seimbang.
  static const Alignment opticalCenter = Alignment(0, -0.25);

  /// Path aset ilustrasi. Kalau null, dipakai [icon].
  final String? image;
  final IconData? icon;
  final String title;
  final String? message;
  final Widget? action;

  const EmptyState({
    super.key,
    this.image,
    this.icon,
    required this.title,
    this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (image != null)
            // Lingkaran latar supaya ilustrasi tidak melayang.
            Container(
              width: _imageSize * 1.4,
              height: _imageSize * 1.4,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.mint,
                shape: BoxShape.circle,
                boxShadow: AppShadows.subtle,
              ),
              child: Image.asset(image!, width: _imageSize, height: _imageSize),
            )
          else if (icon != null)
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: AppColors.mint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: AppColors.forest),
            ),
          const SizedBox(height: AppSpacing.xl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _textWidth),
            child: Column(
              children: [
                Text(title,
                    textAlign: TextAlign.center, style: AppText.title()),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: AppText.body(AppColors.textGrey),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.xxl),
            action!,
          ],
        ],
      ),
    );
  }
}
