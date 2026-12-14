import 'package:material_ui/material_ui.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import 'circle_icon_button.dart';

/// Header halaman: tombol kembali di kiri, judul di tengah.
class PageHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const PageHeader({super.key, required this.title, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screen, vertical: AppSpacing.md),
      child: Row(
        children: [
          SizedBox(
            width: AppLayout.minTouch,
            height: AppLayout.minTouch,
            child: onBack == null
                ? null
                : CircleIconButton(
                    icon: Icons.arrow_back_ios_new,
                    iconSize: 16,
                    tooltip: 'Kembali',
                    onTap: onBack,
                  ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.title(),
            ),
          ),
          // Penyeimbang tombol kembali agar judul tetap di tengah.
          const SizedBox(width: AppLayout.minTouch),
        ],
      ),
    );
  }
}
