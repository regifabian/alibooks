import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_radius.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import 'pressable.dart';

/// Pilihan berbentuk pill, mis. kategori atau filter status.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Ikon kecil di kiri teks.
  final Widget? leading;

  /// true = dipakai di dalam card putih, jadi latarnya diberi warna tipis.
  final bool onCard;

  /// false = warnanya tetap saat ditekan, hanya dilapisi mint. Untuk pill
  /// bergambar.
  final bool swapOnPress;

  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.onCard = false,
    this.swapOnPress = true,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: swapOnPress
          ? Pressable(onTap: onTap, builder: _buildPill)
          : Pressable.surface(
              onTap: onTap,
              radius: AppRadius.pill,
              child: _buildPill(context, 0),
            ),
    );
  }

  Widget _buildPill(BuildContext context, double pressed) {
    final radius = BorderRadius.circular(AppRadius.pill);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: selected ? AppGradients.brandSubtle : null,
        color: selected
            ? null
            : onCard
                ? AppColors.cardBackground
                : AppColors.white,
        borderRadius: radius,
        boxShadow: selected || onCard ? null : AppShadows.subtle,
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppLayout.minTouch),
        padding: EdgeInsets.fromLTRB(leading == null ? 18 : 8, 8, 18, 8),
        decoration: BoxDecoration(
          color: (selected ? AppColors.white : AppColors.forest)
              .withValues(alpha: pressed),
          borderRadius: radius,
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
              style: AppText.label(Color.lerp(
                selected ? AppColors.white : AppColors.textDark,
                selected ? AppColors.forest : AppColors.white,
                pressed,
              )!),
            ),
          ],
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
