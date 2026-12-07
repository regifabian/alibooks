import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../utils/supabase_config.dart';

/// Kategori diatur dari admin (tab Books → Categories) dan disimpan di
/// tabel `public.categories`.
class CategoryService {
  CategoryService._();

  /// Semua kategori, urut sesuai sort_order. Fallback ke 4 kategori bawaan
  /// kalau gagal (offline / tabel belum dibuat).
  static Future<List<CategoryModel>> getCategories() async {
    try {
      final data = await SupabaseConfig.client
          .from('categories')
          .select('*')
          .order('sort_order', ascending: true)
          .order('name', ascending: true);
      final list = (data as List)
          .map((row) => CategoryModel.fromMap(row as Map<String, dynamic>))
          .where((c) => c.name.trim().isNotEmpty)
          .toList();
      return list.isNotEmpty ? list : defaultCategories;
    } catch (e) {
      debugPrint('CategoryService.getCategories gagal: $e');
      return defaultCategories;
    }
  }
}
