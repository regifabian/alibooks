import "package:material_ui/material_ui.dart";
import "../constants/app_colors.dart";
import "../constants/app_gradients.dart";
import "../constants/app_radius.dart";
import "../constants/app_shadows.dart";
import "../constants/app_spacing.dart";
import "../constants/app_text.dart";
import "../models/book_model.dart";
import "../providers/cart_provider.dart";
import "../utils/nav_utils.dart";
import "../utils/format_utils.dart";
import "../screens/book_detail_screen.dart";
import "app_card.dart";
import "book_image.dart";
import "circle_icon_button.dart";
import "pressable.dart";
import "../screens/cart_screen.dart";

/// Card buku untuk rak di Beranda dan grid di Katalog.
class BookCard extends StatelessWidget {
  static const double _padding = 10;

  final BookModel book;
  final VoidCallback? onWishlistToggle;

  const BookCard({super.key, required this.book, this.onWishlistToggle});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isWishlisted = state.isWishlisted(book.id);

    return Pressable.surface(
      radius: AppRadius.card,
      onTap: () {
        Navigator.push(context, noAnimRoute(BookDetailScreen(book: book)));
      },
      child: AppCard(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sampul mengisi sisa tinggi card, jadi teks tidak terpotong
            // kalau ukuran huruf HP diperbesar.
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: AppLayout.coverAspectRatio,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.cover),
                          boxShadow: AppShadows.coverSmall,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.cover),
                          child: BookImage(imagePath: book.imagePath),
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: CircleIconButton(
                          icon: isWishlisted
                              ? Icons.favorite
                              : Icons.favorite_border,
                          tooltip: isWishlisted
                              ? 'Hapus dari wishlist'
                              : 'Tambah ke wishlist',
                          size: 36,
                          iconSize: 18,
                          shadows: AppShadows.onCover,
                          foreground: isWishlisted
                              ? AppColors.danger
                              : AppColors.textGrey,
                          pressedForeground:
                              isWishlisted ? AppColors.dangerLight : null,
                          onTap: () =>
                              toggleWishlistWithFeedback(context, book),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              book.title,
              style: AppText.bookTitle(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              book.author,
              style: AppText.caption(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(formatRupiah(book.price),
                        maxLines: 1, style: AppText.price()),
                  ),
                ),
                CircleIconButton(
                  icon: Icons.shopping_cart_outlined,
                  tooltip: 'Tambah ke keranjang',
                  size: 40,
                  gradient: AppGradients.brandSubtle,
                  foreground: AppColors.white,
                  shadow: false,
                  onTap: () => addBookToCart(context, book),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
