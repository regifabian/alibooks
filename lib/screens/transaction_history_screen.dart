import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import '../utils/format_utils.dart';
import '../utils/nav_utils.dart';
import '../widgets/book_image.dart';
import '../widgets/order_widgets.dart';
import 'transaction_detail_screen.dart';

/// Riwayat transaksi user + filter status (Semua / Diproses / Selesai / Dibatalkan).
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  List<OrderModel> _orders = [];
  bool _isLoading = true;
  String? _error;

  /// null = Semua.
  OrderStatus? _filter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final orders = await OrderService.getOrders();
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _error = null;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat transaksi: $e');
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat riwayat transaksi.';
        _isLoading = false;
      });
    }
  }

  List<OrderModel> get _filtered => _filter == null
      ? _orders
      : _orders.where((o) => o.status == _filter).toList();

  Future<void> _openDetail(OrderModel order) async {
    await Navigator.push(
      context,
      noAnimRoute(TransactionDetailScreen(order: order)),
    );
    // Status bisa berubah (dibatalkan user / diselesaikan admin).
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Transaction History',
              onBack: () => Navigator.pop(context),
            ),
            _buildFilters(),
            const SizedBox(height: 8),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final options = <(String, OrderStatus?)>[
      ('Semua', null),
      for (final s in OrderStatus.values) (s.label, s),
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (label, status) = options[i];
          final selected = _filter == status;
          final count = status == null
              ? _orders.length
              : _orders.where((o) => o.status == status).length;
          return GestureDetector(
            onTap: () => setState(() => _filter = status),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                '$label ($count)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.white : AppColors.textDark,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }

    final orders = _filtered;
    final Widget content;
    if (_error != null) {
      content = _buildMessage(Icons.cloud_off_rounded, _error!,
          'Tarik ke bawah untuk mencoba lagi.');
    } else if (orders.isEmpty) {
      content = _buildMessage(
        Icons.receipt_long_outlined,
        _filter == null
            ? 'Belum ada transaksi'
            : 'Tidak ada transaksi ${_filter!.label.toLowerCase()}',
        _filter == null
            ? 'Transaksi akan muncul di sini setelah kamu checkout.'
            : 'Coba pilih filter status yang lain.',
      );
    } else {
      content = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _buildOrderCard(orders[i]),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _load,
      child: content,
    );
  }

  Widget _buildMessage(IconData icon, String title, String subtitle) {
    // ListView supaya pull-to-refresh tetap bisa dipakai.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(32, 80, 32, 32),
      children: [
        Icon(icon, size: 72, color: AppColors.primary.withValues(alpha: 0.4)),
        const SizedBox(height: 16),
        Text(title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark)),
        const SizedBox(height: 6),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppColors.textGrey, height: 1.5)),
      ],
    );
  }

  /// Kartu preview: kode, tanggal, status, buku pertama, total.
  Widget _buildOrderCard(OrderModel order) {
    final first = order.items.isNotEmpty ? order.items.first : null;
    final others = order.items.length - 1;
    return GestureDetector(
      onTap: () => _openDetail(order),
      child: InfoCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.orderCode,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark)),
                      Text(formatDateTime(order.createdAt),
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textGrey)),
                    ],
                  ),
                ),
                OrderStatusBadge(status: order.status),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(color: AppColors.border, thickness: 1, height: 1),
            ),
            if (first != null)
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 44,
                      height: 58,
                      color: AppColors.primary,
                      child: BookImage(
                          imagePath: first.imagePath, fit: BoxFit.contain),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(first.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark)),
                        Text('${first.quantity} x ${formatRupiah(first.price)}',
                            style: GoogleFonts.poppins(
                                fontSize: 11, color: AppColors.textGrey)),
                        if (others > 0)
                          Text('+$others buku lainnya',
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total (${order.totalQuantity} buku)',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textGrey)),
                Text(formatRupiah(order.total),
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
