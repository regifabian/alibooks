import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_text.dart';

/// Label kecil berbentuk pill.
class AppBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const AppBadge({
    super.key,
    required this.label,
    this.bg = AppColors.mint,
    this.fg = AppColors.forest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: AppText.badge(fg)),
    );
  }
}
