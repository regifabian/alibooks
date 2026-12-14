import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../screens/cart_screen.dart';
import 'circle_icon_button.dart';

/// Header tab: logo, judul, dan tombol keranjang.
class TabHeader extends StatelessWidget {
  final String title;

  /// Teks kecil di bawah judul. Kosong = tidak tampil.
  final String subtitle;

  const TabHeader({super.key, required this.title, this.subtitle = ''});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screen, vertical: AppSpacing.md),
      child: Row(
        children: [
          Image.asset('alibooks/icon/logo.webp', width: 36, height: 36),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppText.title()),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption(),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          CircleIconButton(
            icon: Icons.shopping_cart_outlined,
            tooltip: 'Keranjang',
            gradient: AppGradients.brandSubtle,
            foreground: AppColors.white,
            onTap: () => openCart(context),
          ),
        ],
      ),
    );
  }
}
