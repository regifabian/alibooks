import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_radius.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../utils/nav_utils.dart';
import 'pressable.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  // Ikon Iconsax: versi _copy = garis (tidak aktif), versi biasa = tebal (aktif).
  static const _items = [
    (label: 'Beranda', icon: Iconsax.home_2_copy, activeIcon: Iconsax.home_2),
    (label: 'Katalog', icon: Iconsax.book_1_copy, activeIcon: Iconsax.book_1),
    (label: 'Wishlist', icon: Iconsax.heart_copy, activeIcon: Iconsax.heart),
    (
      label: 'Profile',
      icon: Iconsax.profile_circle_copy,
      activeIcon: Iconsax.profile_circle
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Mengambang: jarak di sekelilingnya transparan, isi tab terlihat di baliknya.
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg,
          bottomBarPadding(context) + AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          gradient: AppGradients.brandSubtleHorizontal,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < _items.length; i++)
              _NavItem(
                label: _items[i].label,
                icon: _items[i].icon,
                activeIcon: _items[i].activeIcon,
                isActive: currentIndex == i,
                onTap: () => onTap(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: Pressable(
        scale: 0.9,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        builder: (_, __) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: isActive ? 16 : 12,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: isActive ? AppColors.mint : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? AppColors.forest : AppColors.white.withValues(alpha: 0.7),
                  size: 22,
                ),
                if (isActive) ...[
                  const SizedBox(width: 8),
                  Text(
                    label,
                    maxLines: 1,
                    style: AppText.label(AppColors.forest),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
