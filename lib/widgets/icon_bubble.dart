import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

/// Ikon di dalam lingkaran, hanya hiasan (bukan tombol).
class IconBubble extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color foreground;

  const IconBubble({
    super.key,
    required this.icon,
    this.background = AppColors.mint,
    this.foreground = AppColors.forest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: 20, color: foreground),
    );
  }
}
