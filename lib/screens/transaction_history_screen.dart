import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import '../utils/format_utils.dart';
import '../utils/nav_utils.dart';
import '../widgets/book_thumb.dart';
import '../widgets/choice_pill.dart';
import '../widgets/empty_state.dart';
import '../widgets/order_widgets.dart';
import '../widgets/soft_panel.dart';
import 'transaction_detail_screen.dart';

/// Riwayat transaksi user + filter status (Semua + setiap [OrderStatus]).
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
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  int _countOf(OrderStatus? status) => status == null
      ? _orders.length
      : _orders.where((o) => o.status == status).length;

  Widget _buildFilters() {
    final options = <(String, OrderStatus?)>[
      ('Semua', null),
      for (final s in OrderStatus.values) (s.label, s),
    ];
    return ChoicePillRow(
      children: [
        for (final (label, status) in options)
          ChoicePill(
            label: '$label (${_countOf(status)})',
            selected: _filter == status,
            onTap: () => setState(() => _filter = status),
          ),
      ],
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
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm,
            AppSpacing.screen, AppSpacing.xxl),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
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
      padding: const EdgeInsets.symmetric(vertical: 80),
      children: [EmptyState(icon: icon, title: title, message: subtitle)],
    );
  }

  /// Kartu preview: kode, tanggal, status, buku pertama, total.
  Widget _buildOrderCard(OrderModel order) {
    final first = order.items.isNotEmpty ? order.items.first : null;
    final others = order.items.length - 1;
    return GestureDetector(
      onTap: () => _openDetail(order),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.orderCode, style: AppText.bodyStrong()),
                      Text(formatDateTime(order.createdAt),
                          style: AppText.caption()),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OrderStatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (first != null)
              Row(
                children: [
                  BookThumb(imagePath: first.imagePath, size: 48),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(first.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.label()),
                        Text('${first.quantity} x ${formatRupiah(first.price)}',
                            style: AppText.caption()),
                        if (others > 0)
                          Text('+$others buku lainnya',
                              style: AppText.badge(AppColors.leafText)),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            SoftPanel(
              child: Row(
                children: [
                  Expanded(
                    child: Text('Total (${order.totalQuantity} buku)',
                        style: AppText.caption()),
                  ),
                  Text(formatRupiah(order.total), style: AppText.price()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
