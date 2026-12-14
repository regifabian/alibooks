import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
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
import '../widgets/book_card.dart';
import 'cart_screen.dart';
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Image.asset('alibooks/icon/logo.webp', width: 32, height: 32),
                  const SizedBox(width: 8),
                  // "Ali Books" + username user yang sedang login di bawahnya.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Ali Books',
                          style: AppText.title(),
                        ),
                        if (AuthService.currentUsername.isNotEmpty)
                          Text(
                            AuthService.currentUsername,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption().copyWith(fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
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
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadBooks,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBanner(),
                      const SizedBox(height: 20),
                      // Bagian Categories hanya tampil kalau ada kategori
                      // yang diset "Tampil di beranda" dari admin.
                      if (_homeCategories.isNotEmpty) ...[
                        _buildSectionHeader(
                          'Categories',
                          () => MainShell.openTab(context, 1),
                        ),
                        const SizedBox(height: 12),
                        _buildCategories(),
                        const SizedBox(height: 20),
                      ],
                      _buildSectionHeader(
                        'Recommend',
                        () => MainShell.openTab(context, 1),
                      ),
                      const SizedBox(height: 12),
                      _buildBookGrid(),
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 20,
              top: 0,
              bottom: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Pilihan minggu ini',
                    style: AppText.small(AppColors.white.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '1% Lebih Baik\nSetiap Hari',
                    style: AppText.section(AppColors.white),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        noAnimRoute(BookDetailScreen(book: bannerBook)),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward, size: 14),
                    label: Text(
                      'View Book',
                      style: AppText.caption(AppColors.textDark).copyWith(fontWeight: FontWeight.w600),
                    ),
                    iconAlignment: IconAlignment.end,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.textDark,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                      elevation: 0,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 16,
              top: 12,
              bottom: 12,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'alibooks/buku/atomic-habits.png',
                  width: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppText.section(),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              'See All',
              style: AppText.label(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    final categories = _homeCategories;

    // Sampai 4 kategori: rata kiri-kanan seperti desain awal.
    if (categories.length <= 4) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: categories.length == 4
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          children: [
            for (final cat in categories)
              Padding(
                padding: EdgeInsets.only(
                    right: categories.length == 4 ? 0 : 18),
                child: _buildCategoryItem(cat),
              ),
          ],
        ),
      );
    }

    // Lebih dari 4: bisa digeser ke samping.
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 18),
        itemBuilder: (_, i) => _buildCategoryItem(categories[i]),
      ),
    );
  }

  Widget _buildCategoryItem(CategoryModel category) {
    final label = category.name;
    return GestureDetector(
      onTap: () {
        MainShell.openTab(context, 1, category: category.name);
      },
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppShadows.soft,
            ),
            child: CategoryIcon(category: category),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppText.badge(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _books.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: AppLayout.bookCardAspectRatio,
        ),
        itemBuilder: (context, index) {
          return BookCard(
            book: _books[index],
          );
        },
      ),
    );
  }
}
