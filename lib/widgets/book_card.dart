import "package:material_ui/material_ui.dart";
import "../constants/app_colors.dart";
import "../constants/app_shadows.dart";
import "../constants/app_text.dart";
import "../models/book_model.dart";
import "../providers/cart_provider.dart";
import "../utils/nav_utils.dart";
import "../screens/book_detail_screen.dart";
import "book_image.dart";
import "../screens/cart_screen.dart";

class BookCard extends StatelessWidget {
  final BookModel book;
  final VoidCallback? onWishlistToggle;

  const BookCard({super.key, required this.book, this.onWishlistToggle});

  String _formatPrice(double price) {
    final formatted = price.toInt().toString();
    final buf = StringBuffer();
    int count = 0;
    for (int i = formatted.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write('.');
      buf.write(formatted[i]);
      count++;
    }
    final digits = buf.toString().split('').reversed.join();
    return "Rp $digits";
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isWishlisted = state.isWishlisted(book.id);

    return GestureDetector(
      onTap: () {
        Navigator.push(context, noAnimRoute(BookDetailScreen(book: book)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: Container(
                      width: double.infinity,
                      color: AppColors.primary,
                      child: BookImage(
                        imagePath: book.imagePath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: GestureDetector(
                      onTap: () => toggleWishlistWithFeedback(context, book),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: isWishlisted ? AppColors.danger : AppColors.textGrey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: AppText.caption(AppColors.textDark).copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    book.author,
                    style: AppText.small(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatPrice(book.price),
                        style: AppText.caption(AppColors.textDark).copyWith(fontWeight: FontWeight.w600),
                      ),
                      GestureDetector(
                        onTap: () => addBookToCart(context, book),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shopping_cart_outlined,
                            size: 14,
                            color: AppColors.white,
                          ),
                        ),
                      ),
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
