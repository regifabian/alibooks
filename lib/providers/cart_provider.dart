import 'package:material_ui/material_ui.dart';
import '../models/book_model.dart';
import '../services/wishlist_service.dart';
import '../widgets/app_feedback.dart';

// Model item di cart
class CartItem {
  final BookModel book;
  int quantity;

  CartItem({required this.book, this.quantity = 1});

  double get totalPrice => book.price * quantity;
}

// State global untuk Cart & Wishlist menggunakan InheritedWidget
class AppState extends ChangeNotifier {
  // ── Cart ────────────────────────────────────────────────────────────────

  final List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => List.unmodifiable(_cartItems);

  double get cartSubtotal =>
      _cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee => _cartItems.isEmpty ? 0 : 12000;

  double get cartTotal => cartSubtotal + deliveryFee;

  void addToCart(BookModel book) {
    final index = _cartItems.indexWhere((item) => item.book.id == book.id);
    if (index >= 0) {
      _cartItems[index].quantity++;
    } else {
      _cartItems.add(CartItem(book: book));
    }
    notifyListeners();
  }

  void increaseQty(String bookId) {
    final index = _cartItems.indexWhere((item) => item.book.id == bookId);
    if (index >= 0) {
      _cartItems[index].quantity++;
      notifyListeners();
    }
  }

  void decreaseQty(String bookId) {
    final index = _cartItems.indexWhere((item) => item.book.id == bookId);
    if (index >= 0) {
      if (_cartItems[index].quantity > 1) {
        _cartItems[index].quantity--;
      } else {
        _cartItems.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeFromCart(String bookId) {
    _cartItems.removeWhere((item) => item.book.id == bookId);
    notifyListeners();
  }

  bool isInCart(String bookId) =>
      _cartItems.any((item) => item.book.id == bookId);

  // ── Wishlist ─────────────────────────────────────────────────────────────
  // Supabase (tabel `wishlists`) adalah sumber kebenaran, jadi wishlist tetap
  // ada setelah logout → login lagi. Data in-memory di sini hanya cache
  // supaya UI (ikon hati & halaman Wishlist) langsung responsif.

  final Set<String> _wishlistedIds = {};
  final List<BookModel> _wishlistItems = [];

  /// Antrian operasi tulis ke Supabase. loadWishlist() menunggu antrian ini
  /// selesai dulu supaya tambah/hapus yang baru dilakukan tidak tertimpa
  /// data lama dari server.
  Future<void> _pendingWrites = Future.value();

  List<BookModel> get wishlistItems => List.unmodifiable(_wishlistItems);

  bool isWishlisted(String bookId) => _wishlistedIds.contains(bookId);

  /// Ambil wishlist user dari Supabase dan sinkronkan ke in-memory.
  /// Dipanggil setelah login, saat app dibuka (sesi tersimpan), dan saat
  /// halaman Home / Wishlist dibuka.
  Future<void> loadWishlist() async {
    await _pendingWrites;
    try {
      final books = await WishlistService.getWishlist();
      _wishlistItems
        ..clear()
        ..addAll(books);
      _wishlistedIds
        ..clear()
        ..addAll(books.map((b) => b.id));
      for (final book in _wishlistItems) {
        book.isWishlisted = true;
      }
      notifyListeners();
    } catch (e) {
      // Gagal (mis. offline) → biarkan data yang sudah tampil di layar.
      debugPrint('loadWishlist gagal: $e');
    }
  }

  /// Tambah/hapus wishlist. UI langsung berubah (optimistic), lalu disimpan
  /// ke Supabase. Kalau gagal tersimpan, perubahan dibatalkan dan
  /// mengembalikan false supaya pemanggil bisa menampilkan pesan.
  Future<bool> toggleWishlist(BookModel book) {
    final adding = !_wishlistedIds.contains(book.id);

    if (adding) {
      _addLocal(book);
    } else {
      _removeLocal(book);
    }
    notifyListeners();

    final result = _pendingWrites.then((_) async {
      final ok = adding
          ? await WishlistService.addToWishlist(book.id)
          : await WishlistService.removeFromWishlist(book.id);
      if (!ok) {
        // Rollback ke kondisi sebelumnya.
        if (adding) {
          _removeLocal(book);
        } else {
          _addLocal(book);
        }
        notifyListeners();
      }
      return ok;
    });
    _pendingWrites = result.then((_) {});
    return result;
  }

  void _addLocal(BookModel book) {
    if (_wishlistedIds.add(book.id)) {
      // Taruh paling atas, sama seperti urutan dari server (terbaru dulu).
      _wishlistItems.insert(0, book);
    }
    book.isWishlisted = true;
  }

  void _removeLocal(BookModel book) {
    _wishlistedIds.remove(book.id);
    _wishlistItems.removeWhere((b) => b.id == book.id);
    book.isWishlisted = false;
  }

  /// Kosongkan wishlist in-memory saat user logout.
  /// Data di Supabase TIDAK dihapus, jadi akan muncul lagi saat login.
  void clearWishlist() {
    for (final book in _wishlistItems) {
      book.isWishlisted = false;
    }
    _wishlistedIds.clear();
    _wishlistItems.clear();
    notifyListeners();
  }

  /// Kosongkan cart in-memory saat user logout.
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}

/// Toggle wishlist dari tombol hati, lalu tampilkan hasilnya. Gagal tersimpan
/// mis. karena belum login, offline, atau tabel wishlists belum dibuat.
Future<void> toggleWishlistWithFeedback(
    BuildContext context, BookModel book) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final state = AppStateScope.read(context);
  final adding = !state.isWishlisted(book.id);
  final ok = await state.toggleWishlist(book);
  if (ok) {
    showAppSnackOn(
      messenger,
      adding
          ? 'Buku "${book.title}" ditambahkan ke wishlist'
          : 'Buku "${book.title}" dihapus dari wishlist',
      type: AppSnackType.success,
      icon: adding ? Icons.favorite : Icons.favorite_border,
    );
  } else {
    showAppSnackOn(
      messenger,
      'Gagal menyimpan wishlist. Periksa koneksi lalu coba lagi.',
      type: AppSnackType.error,
    );
  }
}

// InheritedNotifier agar widget bisa listen AppState
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope tidak ditemukan di widget tree');
    return scope!.notifier!;
  }

  /// Ambil AppState tanpa mendaftarkan dependency (tidak ikut rebuild).
  /// Aman dipanggil dari initState / callback async.
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope tidak ditemukan di widget tree');
    return scope!.notifier!;
  }
}
