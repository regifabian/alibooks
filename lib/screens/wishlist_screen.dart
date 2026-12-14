import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';
import '../constants/app_text.dart';
import '../providers/cart_provider.dart';
import '../utils/nav_utils.dart';
import '../widgets/book_image.dart';
import 'cart_screen.dart';
import 'book_detail_screen.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  // Tidak pakai loading state — tampilkan konten yang ada langsung,
  // refresh dari Supabase di background setelah frame pertama selesai.
  @override
  void initState() {
    super.initState();
    // addPostFrameCallback memastikan context sudah bisa diakses
    // (AppStateScope.of(context) aman dipanggil).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppStateScope.read(context).loadWishlist();
      }
    });
  }

  Future<void> _loadWishlist() async {
    // Dipanggil saat pull-to-refresh.
    await AppStateScope.read(context).loadWishlist();
  }

  String _formatPrice(double price) {
    final parts = price.toInt().toString();
    final buf = StringBuffer();
    int count = 0;
    for (int i = parts.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write('.');
      buf.write(parts[i]);
      count++;
    }
    return 'Rp ${buf.toString().split('').reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final wishlistItems = state.wishlistItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Image.asset('alibooks/icon/logo.webp', width: 32, height: 32),
                  const SizedBox(width: 8),
                  Text(
                    'Wishlist',
                    style: AppText.title(),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => openCart(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        color: AppColors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Konten
            Expanded(
              child: wishlistItems.isEmpty
                  ? _buildEmptyWishlist()
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _loadWishlist,
                      child: _buildWishlistItems(state),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWishlist() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'alibooks/icon/empty-wishlist.webp',
              width: 140,
              height: 140,
            ),
            const SizedBox(height: 24),
            Text(
              'Wishlistmu masih kosong',
              style: AppText.section(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Simpan buku yang menarik perhatianmu dari katalog. Klik ikon hati di kartu buku untuk menambah ke wishlist.',
              style: AppText.body(AppColors.textGrey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWishlistItems(AppState state) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: state.wishlistItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final book = state.wishlistItems[index];
        // Klik kartu buku → buka detail buku (sama seperti di katalog).
        return GestureDetector(
          onTap: () => Navigator.push(
              context, noAnimRoute(BookDetailScreen(book: book))),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppShadows.soft,
            ),
            child: Row(
              children: [
                // Gambar buku
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 70,
                    height: 90,
                    color: AppColors.primary,
                    child: BookImage(
                      imagePath: book.imagePath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Info buku
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              book.title,
                              style: AppText.section(),
                            ),
                          ),
                          // Tombol hapus dari wishlist (hati terisi)
                          GestureDetector(
                            onTap: () =>
                                toggleWishlistWithFeedback(context, book),
                            child: const Icon(
                              Icons.favorite,
                              size: 22,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        style: AppText.body(AppColors.textGrey),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatPrice(book.price),
                            style: AppText.bodyStrong(),
                          ),
                          // Tombol add to cart
                          GestureDetector(
                            onTap: () => addBookToCart(context, book),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.shopping_cart_outlined,
                                size: 16,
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
      },
    );
  }
}
