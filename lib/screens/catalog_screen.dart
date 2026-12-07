import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/book_model.dart';
import '../models/category_model.dart';
import '../services/book_service.dart';
import '../services/category_service.dart';
import '../widgets/book_card.dart';
import 'cart_screen.dart';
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Image.asset('alibooks/icon/logo.webp', width: 32, height: 32),
                  const SizedBox(width: 8),
                  Text(
                    'Catalog',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textDark),
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textGrey),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textGrey, size: 20),
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: catList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = catList[index];
                  final isSelected = _selectedCategory.toLowerCase() == cat.toLowerCase();
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.white,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? AppColors.white : AppColors.textDark,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : filtered.isEmpty
                      ? Center(
                          child: Text(
                            'Tidak ada buku ditemukan',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppColors.textGrey,
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _fetchBooks,
                          child: GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            itemCount: filtered.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.62,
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
