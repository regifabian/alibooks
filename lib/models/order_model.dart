import '../providers/cart_provider.dart';

/// Status pesanan. Nilai [value] sama dengan kolom `orders.status` di Supabase.
enum OrderStatus {
  processing('processing', 'Diproses'),
  completed('completed', 'Selesai'),
  cancelled('cancelled', 'Dibatalkan');

  final String value;
  final String label;
  const OrderStatus(this.value, this.label);

  static OrderStatus fromValue(String? value) => OrderStatus.values.firstWhere(
        (s) => s.value == value,
        orElse: () => OrderStatus.processing,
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

  Map<String, dynamic> toMap() => {
        'book_id': bookId,
        'title': title,
        'author': author,
        'price': price,
        'quantity': quantity,
        'image_url': imagePath,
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
  });

  int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    double num0(String key) => (map[key] as num?)?.toDouble() ?? 0;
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
      createdAt:
          DateTime.tryParse(map['created_at']?.toString() ?? '')?.toLocal() ??
              DateTime.now(),
    );
  }
}
