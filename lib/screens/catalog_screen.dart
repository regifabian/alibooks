import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_shadows.dart';
import '../constants/app_spacing.dart';
import '../models/book_model.dart';
import '../models/category_model.dart';
import '../services/book_service.dart';
import '../services/category_service.dart';
import '../widgets/book_card.dart';
import '../widgets/tab_header.dart';
import '../widgets/app_text_field.dart';
import '../widgets/choice_pill.dart';
import '../widgets/empty_state.dart';
import 'main_shell.dart';

class CatalogScreen extends StatefulWidget {
  /// Kategori yang langsung terpilih (mis. saat klik kategori di beranda).
  final String? initialCategory;

  const CatalogScreen({super.key, this.initialCategory});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<BookModel> _books = dummyBooks;
  List<CategoryModel> _categoryList = defaultCategories;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null &&
        widget.initialCategory!.trim().isNotEmpty) {
      _selectedCategory = widget.initialCategory!;
    }
    // Permintaan kategori dari Beranda (lewat MainShell.openTab).
    _consumeCategoryRequest(rebuild: false);
    catalogCategoryRequest.addListener(_consumeCategoryRequest);
    _fetchBooks();
  }

  void _consumeCategoryRequest({bool rebuild = true}) {
    final requested = catalogCategoryRequest.value;
    if (requested == null) return;
    catalogCategoryRequest.value = null;
    final category = requested.trim().isEmpty ? 'All' : requested;
    if (!rebuild) {
      _selectedCategory = category;
    } else if (mounted) {
      setState(() => _selectedCategory = category);
    }
  }

  Future<void> _fetchBooks() async {
    final results = await Future.wait([
      BookService.getBooks(),
      CategoryService.getCategories(),
    ]);
    if (mounted) {
      setState(() {
        _books = results[0] as List<BookModel>;
        _categoryList = results[1] as List<CategoryModel>;
        _isLoading = false;
        // Kalau kategori terpilih sudah dihapus admin, kembali ke "All".
        if (!_categories.any(
            (c) => c.toLowerCase() == _selectedCategory.toLowerCase())) {
          _selectedCategory = 'All';
        }
      });
    }
  }

  /// "All" + kategori dari admin (semua kategori tampil di katalog,
  /// pengaturan "tampil di beranda" hanya berlaku untuk beranda).
  List<String> get _categories {
    final result = <String>['All'];
    final seen = <String>{'all'};
    for (final c in _categoryList) {
      final name = c.name.trim();
      if (name.isNotEmpty && seen.add(name.toLowerCase())) result.add(name);
    }
    return result;
  }

  List<BookModel> get _filteredBooks {
    return _books.where((book) {
      final matchCategory =
          _selectedCategory == 'All' || book.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchSearch = _searchQuery.isEmpty ||
          book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.author.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchCategory && matchSearch;
    }).toList();
  }


  @override
  void dispose() {
    catalogCategoryRequest.removeListener(_consumeCategoryRequest);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredBooks;
    final catList = _categories;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const TabHeader(title: 'Catalog'),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  boxShadow: AppShadows.subtle,
                ),
                child: AppTextField(
                  controller: _searchController,
                  hint: 'Search',
                  icon: Icons.search,
                  onDark: true,
                  radius: AppRadius.pill,
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ChoicePillRow(
              children: [
                for (final cat in catList)
                  ChoicePill(
                    label: cat,
                    selected:
                        _selectedCategory.toLowerCase() == cat.toLowerCase(),
                    onTap: () => setState(() => _selectedCategory = cat),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : filtered.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.only(
                                bottom: MediaQuery.paddingOf(context).bottom),
                            child: const EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'Tidak ada buku ditemukan',
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _fetchBooks,
                          child: GridView.builder(
                            padding: EdgeInsets.fromLTRB(
                                AppSpacing.screen,
                                AppSpacing.xs,
                                AppSpacing.screen,
                                AppSpacing.lg +
                                    MediaQuery.paddingOf(context).bottom),
                            itemCount: filtered.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: AppLayout.bookCardAspectRatio,
                            ),
                            itemBuilder: (context, index) => BookCard(
                              book: filtered[index],
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
