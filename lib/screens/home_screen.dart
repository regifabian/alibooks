import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_radius.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../models/book_model.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';
import '../widgets/category_icon.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import '../services/book_service.dart';
import '../utils/nav_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/book_card.dart';
import '../widgets/book_image.dart';
import '../widgets/choice_pill.dart';
import '../widgets/section_header.dart';
import '../widgets/tab_header.dart';
import 'book_detail_screen.dart';
import 'main_shell.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<BookModel> _books = dummyBooks;
  List<CategoryModel> _categories = defaultCategories;

  List<CategoryModel> get _homeCategories =>
      _categories.where((c) => c.showOnHome).toList();

  @override
  void initState() {
    super.initState();
    _loadBooks();
    _loadWishlist();
  }

  Future<void> _loadBooks() async {
    // Buku & kategori dimuat bersamaan (juga dipakai pull-to-refresh).
    final results = await Future.wait([
      BookService.getBooks(),
      CategoryService.getCategories(),
    ]);
    if (mounted) {
      setState(() {
        _books = results[0] as List<BookModel>;
        _categories = results[1] as List<CategoryModel>;
      });
    }
  }

  Future<void> _loadWishlist() async {
    // Sync wishlist dari Supabase supaya icon hati di BookCard akurat.
    // Dipanggil di background — tidak perlu setState karena AppState
    // akan notify sendiri setelah selesai.
    // Pakai read() (bukan of()) karena dipanggil dari initState —
    // of() di initState akan error.
    await AppStateScope.read(context).loadWishlist();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            TabHeader(
              title: 'Ali Books',
              subtitle: AuthService.currentUsername,
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadBooks,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                      bottom: AppSpacing.lg +
                          MediaQuery.paddingOf(context).bottom),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBanner(),
                      const SizedBox(height: AppSpacing.lg),
                      // Bagian Categories hanya tampil kalau ada kategori
                      // yang diset "Tampil di beranda" dari admin.
                      if (_homeCategories.isNotEmpty) ...[
                        _buildSectionHeader('Categories'),
                        _buildCategories(),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      _buildSectionHeader('Recommend'),
                      _buildBookShelf(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    final bannerBook = _books.firstWhere(
      (b) => b.title.toLowerCase().contains('atomic'),
      orElse: () => _books.isNotEmpty ? _books.first : dummyBooks.first,
    );

    const coverWidth = 112.0;

    return Padding(
      // Ruang di atas kartu untuk sampul yang menonjol keluar.
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl,
                AppSpacing.xl + coverWidth + AppSpacing.lg, AppSpacing.xl),
            decoration: BoxDecoration(
              gradient: AppGradients.brand,
              borderRadius: BorderRadius.circular(AppRadius.panel),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilihan minggu ini',
                  style:
                      AppText.caption(AppColors.white.withValues(alpha: 0.95)),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '1% Lebih Baik\nSetiap Hari',
                  style: AppText.headline(AppColors.white),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'View Book',
                  icon: Icons.arrow_forward,
                  iconAtEnd: true,
                  expand: false,
                  variant: AppButtonVariant.onDark,
                  onPressed: () {
                    Navigator.push(
                      context,
                      noAnimRoute(BookDetailScreen(book: bannerBook)),
                    );
                  },
                ),
              ],
            ),
          ),
          Positioned(
            right: AppSpacing.xl,
            top: -AppSpacing.md,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: -6 * math.pi / 180,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.cover),
                    boxShadow: AppShadows.cover,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.cover),
                    child: const BookImage(
                      imagePath: 'alibooks/buku/atomic-habits.png',
                      width: coverWidth,
                      height: coverWidth / AppLayout.coverAspectRatio,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: SectionHeader(
        title: title,
        onSeeAll: () => MainShell.openTab(context, 1),
      ),
    );
  }

  Widget _buildCategories() {
    return ChoicePillRow(
      children: [
        for (final category in _homeCategories)
          ChoicePill(
            label: category.name,
            selected: false,
            swapOnPress: false,
            leading: ClipOval(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CategoryIcon(category: category),
              ),
            ),
            onTap: () =>
                MainShell.openTab(context, 1, category: category.name),
          ),
      ],
    );
  }

  /// Rak buku yang digeser ke samping.
  Widget _buildBookShelf() {
    const cardWidth = 160.0;
    const topSpace = AppSpacing.xs;
    const shadowSpace = AppSpacing.xl;

    return SizedBox(
      height: cardWidth / AppLayout.bookCardAspectRatio +
          topSpace +
          shadowSpace,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        // Ruang bawah supaya bayangan card tidak terpotong.
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen, topSpace, AppSpacing.screen, shadowSpace),
        itemCount: _books.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, index) => SizedBox(
          width: cardWidth,
          child: BookCard(book: _books[index]),
        ),
      ),
    );
  }
}
