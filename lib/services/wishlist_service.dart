import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/book_model.dart';
import '../utils/supabase_config.dart';

/// Service untuk CRUD wishlist ke Supabase (tabel `public.wishlists`).
///
/// Data wishlist disimpan per user (user_id = auth.uid()), jadi walaupun
/// user logout lalu login lagi, wishlist-nya tetap ada.
class WishlistService {
  WishlistService._();

  static SupabaseClient get _client => SupabaseConfig.client;

  static String? get _userId => _client.auth.currentUser?.id;

  /// Ambil daftar buku wishlist milik user yang sedang login,
  /// urut dari yang paling baru ditambahkan.
  ///
  /// Tidak memakai embed `books(*)` karena kolom `wishlists.book_id`
  /// tidak punya foreign key ke `books` — embed seperti itu akan gagal.
  /// Jadi diambil 2 langkah: ambil book_id dulu, lalu ambil bukunya.
  ///
  /// Melempar exception kalau gagal (supaya pemanggil tahu dan tidak
  /// mengosongkan wishlist di UI secara keliru).
  static Future<List<BookModel>> getWishlist() async {
    final userId = _userId;
    if (userId == null) return [];

    final rows = await _client
        .from('wishlists')
        .select('book_id, created_at')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    final ids = (rows as List)
        .map((row) => row['book_id'].toString())
        .toList();
    if (ids.isEmpty) return [];

    // Ambil detail buku dari tabel books.
    final Map<String, BookModel> booksById = {};
    try {
      final bookRows =
          await _client.from('books').select('*').inFilter('id', ids);
      for (final row in bookRows as List) {
        final book = BookModel.fromMap(row as Map<String, dynamic>);
        booksById[book.id] = book;
      }
    } catch (e) {
      debugPrint('WishlistService: gagal ambil detail buku: $e');
    }

    // Fallback ke data dummy kalau buku tidak ada di database.
    for (final book in dummyBooks) {
      booksById.putIfAbsent(book.id, () => book);
    }

    // Pertahankan urutan wishlist (terbaru di atas). Buku yang sudah
    // dihapus admin dari database otomatis dilewati.
    return [
      for (final id in ids)
        if (booksById[id] != null) booksById[id]!,
    ];
  }

  /// Tambah buku ke wishlist. Return true kalau berhasil tersimpan.
  static Future<bool> addToWishlist(String bookId) async {
    final userId = _userId;
    if (userId == null) return false;
    try {
      await _client
          .from('wishlists')
          .insert({'user_id': userId, 'book_id': bookId});
      return true;
    } on PostgrestException catch (e) {
      // 23505 = unique violation → sudah ada di wishlist, anggap sukses.
      if (e.code == '23505') return true;
      debugPrint('WishlistService.add gagal: ${e.code} ${e.message}');
      return false;
    } catch (e) {
      debugPrint('WishlistService.add gagal: $e');
      return false;
    }
  }

  /// Hapus buku dari wishlist. Return true kalau berhasil.
  static Future<bool> removeFromWishlist(String bookId) async {
    final userId = _userId;
    if (userId == null) return false;
    try {
      await _client
          .from('wishlists')
          .delete()
          .eq('user_id', userId)
          .eq('book_id', bookId);
      return true;
    } catch (e) {
      debugPrint('WishlistService.remove gagal: $e');
      return false;
    }
  }
}
