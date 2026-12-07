import '../models/address_model.dart';
import '../utils/supabase_config.dart';

/// CRUD alamat pengiriman user (tabel `public.addresses`).
/// Setiap user hanya bisa melihat/mengubah alamat miliknya (RLS).
class AddressService {
  AddressService._();

  /// Cache "user sudah punya alamat?" agar cek sebelum ke keranjang tidak
  /// selalu memanggil server. Diperbarui setiap [getAddresses] dipanggil.
  static bool? _hasAddressCache;

  /// Kosongkan cache (dipanggil saat logout).
  static void clearCache() => _hasAddressCache = null;

  /// Apakah user punya minimal satu alamat.
  static Future<bool> hasAnyAddress() async {
    if (_hasAddressCache == true) return true;
    return (await getAddresses()).isNotEmpty;
  }

  static String _requireUserId() {
    final id = SupabaseConfig.client.auth.currentUser?.id;
    if (id == null) throw Exception('Silakan login terlebih dahulu.');
    return id;
  }

  /// Alamat milik user, alamat default di paling atas.
  static Future<List<AddressModel>> getAddresses() async {
    final userId = _requireUserId();
    final data = await SupabaseConfig.client
        .from('addresses')
        .select('*')
        .eq('user_id', userId)
        .order('is_default', ascending: false)
        .order('created_at', ascending: true);
    final list = (data as List)
        .map((row) => AddressModel.fromMap(row as Map<String, dynamic>))
        .toList();
    _hasAddressCache = list.isNotEmpty;
    return list;
  }

  /// Tambah alamat. Alamat pertama otomatis jadi default.
  static Future<void> addAddress(AddressModel address) async {
    final userId = _requireUserId();
    final existing = await getAddresses();
    final makeDefault = address.isDefault || existing.isEmpty;
    if (makeDefault) await _clearDefault(userId);
    await SupabaseConfig.client.from('addresses').insert({
      ...address.toMap(),
      'user_id': userId,
      'is_default': makeDefault,
    });
  }

  /// Update alamat.
  static Future<void> updateAddress(AddressModel address) async {
    final userId = _requireUserId();
    if (address.isDefault) await _clearDefault(userId);
    await SupabaseConfig.client
        .from('addresses')
        .update(address.toMap())
        .eq('id', address.id)
        .eq('user_id', userId);
    await _ensureOneDefault(userId);
  }

  /// Jadikan alamat ini sebagai alamat utama.
  static Future<void> setDefault(String id) async {
    final userId = _requireUserId();
    await _clearDefault(userId);
    await SupabaseConfig.client
        .from('addresses')
        .update({'is_default': true})
        .eq('id', id)
        .eq('user_id', userId);
  }

  /// Hapus alamat. Kalau yang dihapus alamat default, alamat lain
  /// otomatis dijadikan default.
  static Future<void> deleteAddress(String id) async {
    final userId = _requireUserId();
    await SupabaseConfig.client
        .from('addresses')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
    await _ensureOneDefault(userId);
  }

  static Future<void> _clearDefault(String userId) async {
    await SupabaseConfig.client
        .from('addresses')
        .update({'is_default': false})
        .eq('user_id', userId)
        .eq('is_default', true);
  }

  static Future<void> _ensureOneDefault(String userId) async {
    final list = await getAddresses();
    if (list.isNotEmpty && !list.any((a) => a.isDefault)) {
      await SupabaseConfig.client
          .from('addresses')
          .update({'is_default': true})
          .eq('id', list.first.id)
          .eq('user_id', userId);
    }
  }
}
