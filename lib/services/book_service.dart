import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/book_model.dart';
import '../utils/supabase_config.dart';

class BookService {
  BookService._();

  static SupabaseClient get _client => SupabaseConfig.client;

  /// Mengambil semua buku dari database Supabase.
  /// Jika database kosong atau koneksi error, menggunakan dummyBooks sebagai fallback.
  static Future<List<BookModel>> getBooks() async {
    try {
      final data = await _client
          .from('books')
          .select('*')
          .order('id', ascending: true);

      final list = (data as List<dynamic>?)
              ?.map((item) => BookModel.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [];

      if (list.isNotEmpty) {
        return list;
      }
      return dummyBooks;
    } catch (_) {
      return dummyBooks;
    }
  }

  /// Stream realtime buku dari database Supabase.
  static Stream<List<BookModel>> streamBooks() {
    try {
      return _client
          .from('books')
          .stream(primaryKey: ['id'])
          .order('id', ascending: true)
          .map((data) {
            final list = data
                .map((item) => BookModel.fromMap(item))
                .toList();
            return list.isNotEmpty ? list : dummyBooks;
          });
    } catch (_) {
      return Stream.value(dummyBooks);
    }
  }
}
