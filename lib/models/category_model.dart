import 'package:material_ui/material_ui.dart';

class CategoryModel {
  final String id;
  final String name;

  /// URL gambar (upload dari admin) atau path asset Flutter.
  /// Boleh kosong → tampil gambar default sesuai huruf awal nama.
  final String imageUrl;
  final bool showOnHome;
  final int sortOrder;

  const CategoryModel({
    required this.id,
    required this.name,
    this.imageUrl = '',
    this.showOnHome = true,
    this.sortOrder = 0,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      imageUrl: map['image_url']?.toString() ?? '',
      showOnHome: map['show_on_home'] != false,
      sortOrder: (map['sort_order'] is num)
          ? (map['sort_order'] as num).toInt()
          : int.tryParse(map['sort_order']?.toString() ?? '') ?? 0,
    );
  }

  /// Warna gambar default, ditentukan dari huruf awal nama kategori.
  /// Palet SAMA dengan admin (alibooks-admin/lib/images.ts).
  Color get defaultColor {
    const palette = [
      Color(0xFF183C25), Color(0xFF2E7D32), Color(0xFF00796B),
      Color(0xFF0277BD), Color(0xFF3949AB), Color(0xFF6A1B9A),
      Color(0xFFAD1457), Color(0xFFC62828), Color(0xFFEF6C00),
      Color(0xFFF9A825), Color(0xFF5D4037), Color(0xFF455A64),
    ];
    final trimmed = name.trim().toUpperCase();
    final code = trimmed.isEmpty ? 65 : trimmed.codeUnitAt(0);
    final idx = ((code - 65) % palette.length + palette.length) % palette.length;
    return palette[idx];
  }

  String get initial {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
  }
}

/// Fallback kalau offline / tabel categories belum dibuat.
const List<CategoryModel> defaultCategories = [
  CategoryModel(id: '1', name: 'Mindset', imageUrl: 'alibooks/icon/mindset.webp', sortOrder: 1),
  CategoryModel(id: '2', name: 'Communication', imageUrl: 'alibooks/icon/communication.webp', sortOrder: 2),
  CategoryModel(id: '3', name: 'Productivity', imageUrl: 'alibooks/icon/productivity.webp', sortOrder: 3),
  CategoryModel(id: '4', name: 'Finance', imageUrl: 'alibooks/icon/finance.webp', sortOrder: 4),
];
