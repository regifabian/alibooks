import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';

/// Bidang hijau pudar di atas latar putih, mis. untuk total harga.
/// Pengganti garis pemisah.
class SoftPanel extends StatelessWidget {
  final Widget child;

  const SoftPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppRadius.inner),
      ),
      child: child,
    );
  }
}
