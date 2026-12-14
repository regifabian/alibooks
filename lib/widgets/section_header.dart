import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import 'pressable.dart';

/// Judul section dengan tautan "See All".
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppText.section())),
        if (onSeeAll != null)
          Pressable.link(
            alignment: Alignment.centerRight,
            onTap: onSeeAll,
            behavior: HitTestBehavior.opaque,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppLayout.minTouch),
              alignment: Alignment.centerRight,
              child: Text('See All', style: AppText.label(AppColors.leaf)),
            ),
          ),
      ],
    );
  }
}
