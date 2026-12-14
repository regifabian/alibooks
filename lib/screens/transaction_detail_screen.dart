import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import '../widgets/order_widgets.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_button.dart';
import '../widgets/bottom_action_bar.dart';

/// Detail satu transaksi. Pesanan yang belum dibayar bisa dibayar, dicek
/// statusnya, atau dibatalkan. Status Selesai diatur oleh admin.
class TransactionDetailScreen extends StatefulWidget {
  final OrderModel order;

  const TransactionDetailScreen({super.key, required this.order});

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen>
    with WidgetsBindingObserver {
  late OrderModel _order = widget.order;
  bool _isCancelling = false;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// User kembali ke app, misalnya dari halaman bayar Midtrans.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isCancelling) _refresh();
  }

  /// Ambil status terbaru. Pesanan yang belum dibayar dicek ke Midtrans.
  Future<void> _refresh() async {
    try {
      final latest = _order.status == OrderStatus.pendingPayment
          ? await OrderService.checkPayment(_order.id)
          : await OrderService.getOrder(_order.id);
      if (mounted) setState(() => _order = latest);
    } catch (e) {
      debugPrint('Gagal refresh transaksi: $e');
    }
  }

  void _showSnack(String message) => showAppSnack(context, message);

  /// Buka halaman bayar di dalam app; kalau tidak bisa, di browser.
  Future<void> _openPayment() async {
    // Batas waktu bisa lewat saat layar ini masih terbuka.
    if (!_order.canPay) return _refresh();
    final uri = Uri.parse(_order.paymentUrl!);
    for (final mode in [
      LaunchMode.inAppBrowserView,
      LaunchMode.externalApplication,
    ]) {
      try {
        if (await launchUrl(uri, mode: mode)) return;
      } catch (e) {
        debugPrint('Gagal membuka halaman bayar ($mode): $e');
      }
    }
    if (mounted) _showSnack('Halaman pembayaran tidak bisa dibuka.');
  }

  /// Tombol "Cek Status Pembayaran": hasilnya selalu diberitahukan.
  Future<void> _check() async {
    setState(() => _isChecking = true);
    try {
      final latest = await OrderService.checkPayment(_order.id);
      if (!mounted) return;
      setState(() => _order = latest);
      _showSnack(switch (latest.status) {
        OrderStatus.pendingPayment => 'Pembayaran belum diterima.',
        OrderStatus.processing => 'Pembayaran berhasil.',
        final status => 'Status pesanan: ${status.label}.',
      });
    } on OrderException catch (e) {
      if (mounted) _showSnack(e.message);
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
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
    } on OrderException catch (e) {
      // Misalnya ternyata sudah dibayar: tampilkan status terbarunya.
      await _refresh();
      if (mounted) _showSnack(e.message);
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen,
                      AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
                  child: OrderDetailBody(order: _order),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _order.status == OrderStatus.pendingPayment
          ? _buildPendingActions()
          : null,
    );
  }

  Widget _buildPendingActions() {
    final busy = _isCancelling || _isChecking;
    return BottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_order.canPay) ...[
            AppButton(
              label: 'Bayar Sekarang',
              onPressed: busy ? null : _openPayment,
            ),
            const SizedBox(height: 10),
          ],
          AppButton(
            label: 'Cek Status Pembayaran',
            variant: AppButtonVariant.secondary,
            isLoading: _isChecking,
            onPressed: busy ? null : _check,
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Batalkan Pesanan',
            variant: AppButtonVariant.dangerSoft,
            isLoading: _isCancelling,
            onPressed: busy ? null : _cancel,
          ),
        ],
      ),
    );
  }
}
