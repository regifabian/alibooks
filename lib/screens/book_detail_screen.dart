import "dart:math" as math;
import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";
import "../constants/app_colors.dart";
import "../constants/app_gradients.dart";
import "../constants/app_radius.dart";
import "../constants/app_shadows.dart";
import "../constants/app_spacing.dart";
import "../constants/app_system_ui.dart";
import "../constants/app_text.dart";
import "../models/book_model.dart";
import "../providers/cart_provider.dart";
import "../services/book_service.dart";
import "../utils/nav_utils.dart";
import "../utils/format_utils.dart";
import "../widgets/app_badge.dart";
import "../widgets/app_button.dart";
import "../widgets/book_image.dart";
import "../widgets/book_thumb.dart";
import "../widgets/bottom_action_bar.dart";
import "../widgets/circle_icon_button.dart";
import "../widgets/section_header.dart";
import "../widgets/quantity_stepper.dart";
import "../widgets/pressable.dart";
import "cart_screen.dart";
import "main_shell.dart";

class BookDetailScreen extends StatefulWidget {
  final BookModel book;
  const BookDetailScreen({super.key, required this.book});
  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  int _quantity = 1;
  List<BookModel> _allBooks = dummyBooks;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final list = await BookService.getBooks();
    if (mounted) {
      setState(() {
        _allBooks = list;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isWishlisted = state.isWishlisted(widget.book.id);
    final total = widget.book.price * _quantity;

    // Ikon status bar putih di atas header hijau.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.greenHeader,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _buildHeader(context, isWishlisted),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                    top: AppSpacing.xl, bottom: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screen),
                      child: _buildInfo(context),
                    ),
                    _buildRecommendList(),
                  ],
                ),
              ),
            ),
          ],
        ),
        // Sebagai bottomNavigationBar, snackbar otomatis muncul di atasnya.
        bottomNavigationBar: _buildBottomBar(context, total),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppBadge(
                      label: widget.book.category, fg: AppColors.leafText),
                  const SizedBox(height: AppSpacing.sm),
                  Text(widget.book.title, style: AppText.headline()),
                  const SizedBox(height: 2),
                  Text(widget.book.author,
                      style: AppText.body(AppColors.textGrey)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _buildQuantitySelector(),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text.rich(
          TextSpan(children: [
            TextSpan(
              text: formatRupiah(widget.book.price),
              style: AppText.title(),
            ),
            TextSpan(
              text: ' /buku',
              style: AppText.body(AppColors.textGrey),
            ),
          ]),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(_getDescription(), style: AppText.body()),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(
          title: 'Recommend',
          onSeeAll: () => MainShell.openTab(context, 1),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, bool isWishlisted) {
    // Sampul 55% lebar layar. Di layar pendek dibatasi tingginya supaya
    // keterangan buku di bawah header tetap kelihatan.
    final screen = MediaQuery.sizeOf(context);
    final coverWidth = math
        .min(screen.width * 0.55,
            screen.height * 0.36 * AppLayout.coverAspectRatio)
        .clamp(120.0, 260.0);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(AppRadius.panel)),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                  top: AppSpacing.md, bottom: AppSpacing.xxl),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.cover),
                  boxShadow: AppShadows.cover,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.cover),
                  child: BookImage(
                    imagePath: widget.book.imagePath,
                    width: coverWidth,
                    height: coverWidth / AppLayout.coverAspectRatio,
                  ),
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.sm,
              left: AppSpacing.screen,
              child: CircleIconButton(
                icon: Icons.arrow_back_ios_new,
                iconSize: 16,
                tooltip: 'Kembali',
                onTap: () => Navigator.pop(context),
              ),
            ),
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.screen,
              child: CircleIconButton(
                icon: isWishlisted ? Icons.favorite : Icons.favorite_border,
                tooltip:
                    isWishlisted ? 'Hapus dari wishlist' : 'Tambah ke wishlist',
                foreground:
                    isWishlisted ? AppColors.danger : AppColors.textGrey,
                pressedForeground:
                    isWishlisted ? AppColors.dangerLight : null,
                onTap: () => toggleWishlistWithFeedback(context, widget.book),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantitySelector() {
    return QuantityStepper(
      value: _quantity,
      onDecrease: () {
        if (_quantity > 1) setState(() => _quantity--);
      },
      onIncrease: () => setState(() => _quantity++),
    );
  }

  Widget _buildRecommendList() {
    final recommends =
        _allBooks.where((b) => b.id != widget.book.id).take(4).toList();
    const thumbWidth = 104.0;
    const shadowSpace = AppSpacing.lg;
    return SizedBox(
      height: thumbWidth / AppLayout.coverAspectRatio + shadowSpace,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        // Ruang bawah supaya bayangan sampul tidak terpotong.
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen, 0, AppSpacing.screen, shadowSpace),
        itemCount: recommends.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final book = recommends[index];
          return Pressable.surface(
            radius: AppRadius.thumb,
            onTap: () {
              Navigator.pushReplacement(
                context,
                noAnimRoute(BookDetailScreen(book: book)),
              );
            },
            child: BookThumb(imagePath: book.imagePath, size: thumbWidth),
          );
        },
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, double total) {
    return BottomActionBar(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total Amount', style: AppText.caption()),
                Text(formatRupiah(total), style: AppText.title()),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          AppButton(
            label: 'Add to Cart',
            icon: Icons.shopping_cart_outlined,
            expand: false,
            onPressed: () =>
                addBookToCart(context, widget.book, quantity: _quantity),
          ),
        ],
      ),
    );
  }

  String _getDescription() {
    if (widget.book.synopsis.isNotEmpty) {
      return widget.book.synopsis;
    }
    return "Atomic Habits karya James Clear adalah buku pengembangan diri yang membahas bagaimana perubahan kecil (atomis) yang dilakukan secara konsisten dapat menghasilkan perubahan besar dalam hidup. Melalui kerangka Four Laws of Behavior Change, Clear menjelaskan cara membangun kebiasaan baik dan menghilangkan kebiasaan buruk secara efektif.";
  }
}
