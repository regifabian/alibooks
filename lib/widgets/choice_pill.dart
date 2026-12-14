import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_radius.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import 'pressable_scale.dart';

/// Pilihan berbentuk pill, mis. kategori atau filter status.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Ikon kecil di kiri teks.
  final Widget? leading;

  /// true = dipakai di dalam card putih, jadi latarnya diberi warna tipis.
  final bool onCard;

  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.onCard = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: PressableScale(
          child: Container(
            constraints: const BoxConstraints(minHeight: AppLayout.minTouch),
            padding: EdgeInsets.fromLTRB(leading == null ? 18 : 8, 8, 18, 8),
            decoration: BoxDecoration(
              gradient: selected ? AppGradients.brandSubtle : null,
              color: selected
                  ? null
                  : onCard
                      ? AppColors.cardBackground
                      : AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: selected || onCard ? null : AppShadows.subtle,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  label,
                  style: AppText.label(
                      selected ? AppColors.white : AppColors.textDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Deretan [ChoicePill] yang bisa digeser ke samping. Tingginya mengikuti
/// isi, jadi tidak terpotong kalau ukuran huruf HP diperbesar.
class ChoicePillRow extends StatelessWidget {
  final List<Widget> children;

  const ChoicePillRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Ruang atas-bawah supaya bayangan pill tidak terpotong.
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screen, vertical: AppSpacing.sm),
      child: Row(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            children[i],
          ],
        ],
      ),
    );
  }
}
