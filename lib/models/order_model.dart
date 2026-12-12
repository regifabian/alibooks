import '../providers/cart_provider.dart';

/// Status pesanan. Nilai [value] sama dengan kolom `orders.status` di Supabase.
/// [processing] berarti pembayaran sudah dikonfirmasi Midtrans (lunas).
enum OrderStatus {
  pendingPayment('pending_payment', 'Menunggu Pembayaran'),
  processing('processing', 'Diproses'),
  completed('completed', 'Selesai'),
  cancelled('cancelled', 'Dibatalkan'),
  expired('expired', 'Kedaluwarsa');

  final String value;
  final String label;
  const OrderStatus(this.value, this.label);

  static OrderStatus fromValue(String? value) => OrderStatus.values.firstWhere(
        (s) => s.value == value,
        // Jangan anggap lunas kalau statusnya tidak dikenal.
        orElse: () => OrderStatus.pendingPayment,
      );
}

/// Snapshot satu buku di dalam pesanan (harga dikunci saat checkout).
class OrderItem {
  final String bookId;
  final String title;
  final String author;
  final double price;
  final int quantity;
  final String imagePath;

  const OrderItem({
    required this.bookId,
    required this.title,
    required this.author,
    required this.price,
    required this.quantity,
    required this.imagePath,
  });

  double get totalPrice => price * quantity;

  factory OrderItem.fromCartItem(CartItem item) => OrderItem(
        bookId: item.book.id,
        title: item.book.title,
        author: item.book.author,
        price: item.book.price,
        quantity: item.quantity,
        imagePath: item.book.imagePath,
      );

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        bookId: map['book_id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        author: map['author']?.toString() ?? '',
        price: (map['price'] as num?)?.toDouble() ?? 0,
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
        imagePath: map['image_url']?.toString() ?? '',
      );

  /// Data yang dikirim ke server saat checkout. Harga tidak dikirim karena
  /// server selalu memakai harga dari database.
  Map<String, dynamic> toPaymentMap() => {
        'book_id': bookId,
        'quantity': quantity,
      };
}

class OrderModel {
  final String id;
  final String orderCode;
  final String customerUsername;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String shippingAddress;
  final OrderStatus status;
  final DateTime createdAt;

  // Data pembayaran Midtrans (null kalau belum ada).
  final String? paymentUrl;
  final String? paymentType;
  final DateTime? paidAt;
  final DateTime? paymentExpiresAt;

  const OrderModel({
    required this.id,
    required this.orderCode,
    required this.customerUsername,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.shippingAddress,
    required this.status,
    required this.createdAt,
    this.paymentUrl,
    this.paymentType,
    this.paidAt,
    this.paymentExpiresAt,
  });

  int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);

  /// Masih bisa dibayar: belum lunas dan batas waktunya belum lewat.
  bool get canPay =>
      status == OrderStatus.pendingPayment &&
      (paymentUrl?.isNotEmpty ?? false) &&
      !isPaymentOverdue;

  bool get isPaymentOverdue =>
      paymentExpiresAt != null && DateTime.now().isAfter(paymentExpiresAt!);

  /// Uang masuk setelah pesanan dibatalkan / kedaluwarsa, perlu refund admin.
  bool get isPaidAfterClosed =>
      paidAt != null &&
      (status == OrderStatus.cancelled || status == OrderStatus.expired);

  /// Nama metode bayar yang mudah dibaca.
  String get paymentTypeLabel => switch (paymentType) {
        null || '' => '-',
        'qris' => 'QRIS',
        'gopay' => 'GoPay',
        'shopeepay' => 'ShopeePay',
        'bank_transfer' || 'echannel' || 'permata' => 'Virtual Account',
        'credit_card' => 'Kartu Kredit/Debit',
        'cstore' => 'Gerai Retail',
        final other => other.replaceAll('_', ' '),
      };

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    double num0(String key) => (map[key] as num?)?.toDouble() ?? 0;
    DateTime? date(String key) =>
        DateTime.tryParse(map[key]?.toString() ?? '')?.toLocal();
    final rawItems = map['items'];
    return OrderModel(
      id: map['id']?.toString() ?? '',
      orderCode: map['order_code']?.toString() ?? '',
      customerUsername: map['customer_username']?.toString() ?? '',
      items: rawItems is List
          ? rawItems
              .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : const [],
      subtotal: num0('subtotal'),
      deliveryFee: num0('delivery_fee'),
      total: num0('total'),
      shippingAddress: map['shipping_address']?.toString() ?? '',
      status: OrderStatus.fromValue(map['status']?.toString()),
      createdAt: date('created_at') ?? DateTime.now(),
      paymentUrl: map['payment_url']?.toString(),
      paymentType: map['payment_type']?.toString(),
      paidAt: date('paid_at'),
      paymentExpiresAt: date('payment_expires_at'),
    );
  }
}
