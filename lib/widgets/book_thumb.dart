import 'package:material_ui/material_ui.dart';
import '../constants/app_radius.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import 'book_image.dart';

/// Sampul buku kecil rasio 2:3. [size] adalah lebarnya.
class BookThumb extends StatelessWidget {
  final String imagePath;
  final double size;

  const BookThumb({super.key, required this.imagePath, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final height = size / AppLayout.coverAspectRatio;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.thumb),
        boxShadow: AppShadows.subtle,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.thumb),
        child: BookImage(imagePath: imagePath, width: size, height: height),
      ),
    );
  }
}
