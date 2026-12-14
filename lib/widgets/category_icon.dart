import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_text.dart';
import '../models/category_model.dart';

/// Ikon kategori di beranda. Pakai gambar dari admin kalau ada;
/// kalau kosong / gagal dimuat → gambar default huruf awal kategori.
class CategoryIcon extends StatelessWidget {
  final CategoryModel category;

  const CategoryIcon({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final url = category.imageUrl.trim();
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }
    if (url.isNotEmpty) {
      return Image.asset(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        color: category.defaultColor,
        borderRadius: BorderRadius.circular(AppRadius.thumb),
      ),
      alignment: Alignment.center,
      child: Text(
        category.initial,
        style: AppText.headline(AppColors.white),
      ),
    );
  }
}
