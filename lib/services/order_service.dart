import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';
import '../utils/supabase_config.dart';

/// Error dengan pesan yang siap ditampilkan ke user.
class OrderException implements Exception {
  final String message;
  const OrderException(this.message);

  @override
  String toString() => message;
}

/// Checkout, pembayaran & riwayat transaksi (tabel `public.orders`).
/// User hanya bisa membaca pesanan miliknya (RLS). Membuat, mengecek, dan
/// membatalkan pesanan dilakukan Edge Function di server, jadi app tidak bisa
/// menentukan harga atau menandai pesanan sebagai lunas.
class OrderService {
  OrderService._();

  static String _requireUserId() {
    final id = SupabaseConfig.client.auth.currentUser?.id;
    if (id == null) {
      throw const OrderException('Silakan login terlebih dahulu.');
    }
    return id;
  }

  /// Panggil Edge Function dan ambil pesanan terbaru dari balasannya.
  static Future<OrderModel> _invoke(
      String function, Map<String, dynamic> body) async {
    _requireUserId();
    try {
      final res =
          await SupabaseConfig.client.functions.invoke(function, body: body);
      return OrderModel.fromMap(
          Map<String, dynamic>.from((res.data as Map)['order'] as Map));
    } on FunctionException catch (e) {
      // Pesan berbahasa Indonesia dari function: { "error": "..." }.
      final details = e.details;
      final message = details is Map ? details['error'] : null;
      throw OrderException(message is String
          ? message
          : 'Server sedang bermasalah. Coba lagi sebentar lagi.');
    } catch (_) {
      throw const OrderException(
          'Tidak bisa terhubung ke server. Periksa koneksi internet kamu.');
    }
  }

  /// Buat pesanan "Menunggu Pembayaran" beserta halaman bayar Midtrans.
  static Future<OrderModel> createPayment(List<OrderItem> items) => _invoke(
      'create-payment', {'items': items.map((i) => i.toPaymentMap()).toList()});

  /// Cek status pembayaran langsung ke Midtrans.
  static Future<OrderModel> checkPayment(String orderId) =>
      _invoke('check-payment', {'order_id': int.parse(orderId)});

  /// Batalkan pesanan (hanya bisa saat belum dibayar).
  static Future<OrderModel> cancelOrder(String orderId) =>
      _invoke('cancel-payment', {'order_id': int.parse(orderId)});

  /// Semua pesanan milik user, terbaru di atas.
  static Future<List<OrderModel>> getOrders() async {
    final userId = _requireUserId();
    final data = await SupabaseConfig.client
        .from('orders')
        .select('*')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    final orders = (data as List)
        .map((row) => OrderModel.fromMap(row as Map<String, dynamic>))
        .toList();

    // Midtrans tidak memberi tahu server kalau user tidak pernah memilih
    // metode bayar, jadi pesanan yang lewat batas waktu dicek dari sini.
    return Future.wait(orders.map((order) async {
      if (order.status != OrderStatus.pendingPayment ||
          !order.isPaymentOverdue) {
        return order;
      }
      try {
        return await checkPayment(order.id);
      } catch (_) {
        return order;
      }
    }));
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
}
