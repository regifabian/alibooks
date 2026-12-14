import 'package:material_ui/material_ui.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../models/book_model.dart';
import '../utils/format_utils.dart';
import 'app_card.dart';
import 'book_thumb.dart';
import 'pressable.dart';

/// Card satu buku berbentuk baris, untuk Wishlist dan Keranjang.
class BookRowTile extends StatelessWidget {
  final BookModel book;
  final VoidCallback? onTap;

  /// Tombol di kanan atas, sejajar judul.
  final Widget topAction;

  /// Tombol di kanan bawah, sejajar harga.
  final Widget bottomAction;

  const BookRowTile({
    super.key,
    required this.book,
    required this.topAction,
    required this.bottomAction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable.surface(
      radius: AppRadius.card,
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            BookThumb(imagePath: book.imagePath, size: 68),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(book.title, style: AppText.bookTitle()),
                              const SizedBox(height: 2),
                              Text(book.author, style: AppText.caption()),
                            ],
                          ),
                        ),
                      ),
                      topAction,
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: Text(formatRupiah(book.price),
                            style: AppText.price()),
                      ),
                      bottomAction,
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
