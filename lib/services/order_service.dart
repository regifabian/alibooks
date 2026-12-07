import 'dart:math';
import '../models/order_model.dart';
import '../utils/supabase_config.dart';
import 'address_service.dart';
import 'auth_service.dart';

/// Checkout & riwayat transaksi (tabel `public.orders`).
/// User hanya bisa membaca/membuat pesanan miliknya (RLS) dan membatalkan
/// pesanan yang masih diproses lewat fungsi `cancel_order`.
class OrderService {
  OrderService._();

  static String _requireUserId() {
    final id = SupabaseConfig.client.auth.currentUser?.id;
    if (id == null) throw Exception('Silakan login terlebih dahulu.');
    return id;
  }

  /// Kode pesanan yang mudah dibaca, mis. AB-261128-4821.
  static String _generateOrderCode() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final date = '${two(now.year % 100)}${two(now.month)}${two(now.day)}';
    final rand = Random().nextInt(9000) + 1000;
    return 'AB-$date-$rand';
  }

  /// Buat pesanan baru berstatus "processing" dari isi keranjang.
  static Future<OrderModel> createOrder({
    required List<OrderItem> items,
    required double subtotal,
    required double deliveryFee,
    required double total,
  }) async {
    final userId = _requireUserId();

    // Alamat utama user (kalau ada) ikut disimpan sebagai alamat pengiriman.
    var shippingAddress = '';
    try {
      final addresses = await AddressService.getAddresses();
      if (addresses.isNotEmpty) {
        final a = addresses.first;
        shippingAddress =
            '${a.recipientName} (${a.phone})\n${a.fullAddress}';
      }
    } catch (_) {
      // Alamat opsional — checkout tetap jalan.
    }

    final row = await SupabaseConfig.client
        .from('orders')
        .insert({
          'order_code': _generateOrderCode(),
          'user_id': userId,
          'customer_username': AuthService.currentUsername,
          'customer_email': AuthService.currentUser?.email ?? '',
          'items': items.map((i) => i.toMap()).toList(),
          'subtotal': subtotal,
          'delivery_fee': deliveryFee,
          'total': total,
          'shipping_address': shippingAddress,
          'status': OrderStatus.processing.value,
        })
        .select()
        .single();
    return OrderModel.fromMap(row);
  }

  /// Semua pesanan milik user, terbaru di atas.
  static Future<List<OrderModel>> getOrders() async {
    final userId = _requireUserId();
    final data = await SupabaseConfig.client
        .from('orders')
        .select('*')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((row) => OrderModel.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Ambil satu pesanan (dipakai untuk refresh halaman detail).
  static Future<OrderModel> getOrder(String id) async {
    _requireUserId();
    final row = await SupabaseConfig.client
        .from('orders')
        .select('*')
        .eq('id', id)
        .single();
    return OrderModel.fromMap(row);
  }

  /// Batalkan pesanan (hanya bisa saat masih diproses).
  static Future<OrderModel> cancelOrder(String id) async {
    _requireUserId();
    final row = await SupabaseConfig.client
        .rpc('cancel_order', params: {'p_order_id': int.parse(id)});
    return OrderModel.fromMap(Map<String, dynamic>.from(row as Map));
  }
}
