import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../constants/app_colors.dart';

/// Warna pill menu aktif dan teks/ikon di dalamnya.
const Color _activePill = Color(0xFF4EDB7A);
const Color _activeContent = Color(0xFF0F2A18);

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
    // Ikon/garis navigasi sistem dibuat terang karena navbar berwarna gelap.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Container(
        color: AppColors.primary,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: isActive ? 16 : 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isActive ? _activePill : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? _activeContent : Colors.white70,
                  size: 22,
                ),
                if (isActive) ...[
                  const SizedBox(width: 8),
                  Text(
                    label,
                    maxLines: 1,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _activeContent,
                    ),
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
