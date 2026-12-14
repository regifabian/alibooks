import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_spacing.dart';
import '../providers/cart_provider.dart';
import '../utils/nav_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/tab_header.dart';
import '../widgets/book_row_tile.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/empty_state.dart';
import 'cart_screen.dart';
import 'book_detail_screen.dart';
import 'main_shell.dart';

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

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final wishlistItems = state.wishlistItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            const TabHeader(title: 'Wishlist'),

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
    return Align(
      alignment: EmptyState.opticalCenter,
      child: SingleChildScrollView(
        padding:
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: EmptyState(
          image: 'alibooks/icon/empty-wishlist.webp',
          title: 'Wishlistmu masih kosong',
          message:
              'Simpan buku yang menarik perhatianmu dari katalog. Klik ikon hati di kartu buku untuk menambah ke wishlist.',
          action: AppButton(
            label: 'Jelajahi Katalog',
            onPressed: () => MainShell.openTab(context, 1),
          ),
        ),
      ),
    );
  }

  Widget _buildWishlistItems(AppState state) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm,
          AppSpacing.screen, AppSpacing.lg + MediaQuery.paddingOf(context).bottom),
      itemCount: state.wishlistItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final book = state.wishlistItems[index];
        // Klik kartu buku → buka detail buku (sama seperti di katalog).
        return BookRowTile(
          key: ValueKey(book.id),
          book: book,
          onTap: () => Navigator.push(
              context, noAnimRoute(BookDetailScreen(book: book))),
          topAction: CircleIconButton(
            icon: Icons.favorite,
            iconSize: 22,
            tooltip: 'Hapus dari wishlist',
            foreground: AppColors.danger,
            pressedForeground: AppColors.dangerLight,
            shadow: false,
            onTap: () => toggleWishlistWithFeedback(context, book),
          ),
          bottomAction: CircleIconButton(
            icon: Icons.shopping_cart_outlined,
            tooltip: 'Tambah ke keranjang',
            size: 40,
            gradient: AppGradients.brandSubtle,
            foreground: AppColors.white,
            shadow: false,
            onTap: () => addBookToCart(context, book),
          ),
        );
      },
    );
  }
}
