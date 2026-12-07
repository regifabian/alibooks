import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';
import '../utils/nav_utils.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import '../utils/format_utils.dart';
import '../widgets/order_widgets.dart';

/// Nomor WhatsApp admin (format internasional untuk wa.me: 0882… → 62882…).
const String adminWhatsAppNumber = '6288217337350';

/// Halaman setelah user konfirmasi checkout.
/// 1. Tampil loading sambil pesanan disimpan ke Supabase (status Diproses).
/// 2. Setelah berhasil, keranjang dikosongkan & detail pesanan ditampilkan.
/// 3. Tombol WhatsApp → kirim detail pesanan ke admin.
///    Tombol Selesai → kembali ke halaman sebelum Cart dibuka
///    (Beranda / Katalog / Wishlist).
class CheckoutScreen extends StatefulWidget {
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;

  const CheckoutScreen({
    super.key,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  OrderModel? _order;
  String? _error;

  @override
  void initState() {
    super.initState();
    _submit();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    try {
      final results = await Future.wait([
        OrderService.createOrder(
          items: widget.items,
          subtotal: widget.subtotal,
          deliveryFee: widget.deliveryFee,
          total: widget.total,
        ),
        // Loading minimal sebentar supaya transisinya terasa.
        Future.delayed(const Duration(milliseconds: 1200)),
      ]);
      if (!mounted) return;
      AppStateScope.read(context).clearCart();
      setState(() => _order = results[0] as OrderModel);
    } catch (e) {
      debugPrint('Checkout gagal: $e');
      if (mounted) {
        setState(() => _error =
            'Checkout gagal. Periksa koneksi internet lalu coba lagi.');
      }
    }
  }

  String _buildWhatsAppMessage(OrderModel order) {
    final buf = StringBuffer()
      ..writeln('Halo Admin Ali Books, saya ingin konfirmasi pesanan berikut:')
      ..writeln()
      ..writeln('*No. Pesanan:* ${order.orderCode}')
      ..writeln('*Nama:* ${order.customerUsername}')
      ..writeln('*Tanggal:* ${formatDateTime(order.createdAt)}')
      ..writeln()
      ..writeln('*Detail Pesanan:*');
    for (int i = 0; i < order.items.length; i++) {
      final item = order.items[i];
      buf.writeln('${i + 1}. ${item.title} (${item.quantity} x '
          '${formatRupiah(item.price)}) = ${formatRupiah(item.totalPrice)}');
    }
    buf
      ..writeln()
      ..writeln('Subtotal: ${formatRupiah(order.subtotal)}')
      ..writeln('Fee Delivery: ${formatRupiah(order.deliveryFee)}')
      ..writeln('*Total: ${formatRupiah(order.total)}*');
    if (order.shippingAddress.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('*Alamat Pengiriman:*')
        ..writeln(order.shippingAddress);
    }
    buf
      ..writeln()
      ..write('Terima kasih.');
    return buf.toString();
  }

  Future<void> _openWhatsApp() async {
    final order = _order;
    if (order == null) return;
    final uri = Uri.https('wa.me', '/$adminWhatsAppNumber', {
      'text': _buildWhatsAppMessage(order),
    });
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak bisa membuka WhatsApp.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _finish() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final isLoading = _order == null && _error == null;
    return PopScope(
      // Jangan bisa keluar saat pesanan sedang disimpan.
      canPop: !isLoading,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(
                title: 'Checkout',
                // Tombol back hanya saat gagal; setelah berhasil, keluar lewat
                // tombol "Selesai" di bawah.
                onBack: _error != null ? _finish : null,
              ),
              Expanded(
                child: _order != null
                    ? _buildSuccess(_order!)
                    : _error != null
                        ? _buildError()
                        : _buildLoading(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _order != null ? _buildActions() : null,
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 20),
          Text('Memproses pesananmu...',
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark)),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 64, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text(_error!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textGrey, height: 1.6)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text('Coba Lagi',
                    style: GoogleFonts.poppins(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess(OrderModel order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_rounded,
              size: 56, color: AppColors.primary),
          const SizedBox(height: 8),
          Text('Detail Pesanan',
              style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark)),
          const SizedBox(height: 4),
          Text(
            'Pesananmu sudah tercatat dan menunggu konfirmasi admin. '
            'Kirim detail pesanan ini lewat WhatsApp untuk melanjutkan '
            'proses pembayaran.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 12, color: AppColors.textGrey, height: 1.5),
          ),
          const SizedBox(height: 18),
          OrderDetailBody(order: order),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomBarPadding(context)),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _openWhatsApp,
              icon: const Icon(Icons.chat_rounded, size: 18),
              label: Text('WhatsApp',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _finish,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text('Selesai',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
