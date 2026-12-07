import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../utils/nav_utils.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import '../widgets/order_widgets.dart';
import '../widgets/app_feedback.dart';

/// Detail satu transaksi. User hanya bisa membatalkan pesanan yang masih
/// diproses (tidak bisa mengedit). Status Selesai diatur oleh admin.
class TransactionDetailScreen extends StatefulWidget {
  final OrderModel order;
  const TransactionDetailScreen({super.key, required this.order});

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late OrderModel _order = widget.order;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// Ambil status terbaru (mis. baru saja diselesaikan admin).
  Future<void> _refresh() async {
    try {
      final latest = await OrderService.getOrder(_order.id);
      if (mounted) setState(() => _order = latest);
    } catch (e) {
      debugPrint('Gagal refresh transaksi: $e');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _cancel() async {
    final confirm = await showConfirmDialog(
      context,
      icon: Icons.cancel_outlined,
      title: 'Batalkan Pesanan',
      message: 'Yakin ingin membatalkan pesanan ${_order.orderCode}? '
          'Pesanan yang sudah dibatalkan tidak bisa dikembalikan.',
      cancelLabel: 'Tidak',
      confirmLabel: 'Ya, Batalkan',
      destructive: true,
    );
    if (!confirm || !mounted) return;

    setState(() => _isCancelling = true);
    try {
      final updated = await OrderService.cancelOrder(_order.id);
      if (!mounted) return;
      setState(() => _order = updated);
      _showSnack('Pesanan dibatalkan');
    } catch (e) {
      debugPrint('Gagal membatalkan pesanan: $e');
      await _refresh();
      if (mounted) {
        _showSnack(_order.status == OrderStatus.processing
            ? 'Gagal membatalkan pesanan. Coba lagi.'
            : 'Pesanan sudah ${_order.status.label.toLowerCase()}, '
                'tidak bisa dibatalkan.');
      }
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canCancel = _order.status == OrderStatus.processing;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Detail Transaksi',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: OrderDetailBody(order: _order),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: canCancel
          ? Container(
              padding: EdgeInsets.fromLTRB(
                  20, 14, 20, bottomBarPadding(context)),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, -4)),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isCancelling ? null : _cancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(color: Colors.red.shade600),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isCancelling
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.red.shade600),
                        )
                      : Text('Batalkan Pesanan',
                          style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            )
          : null,
    );
  }
}
