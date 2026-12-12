import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../utils/nav_utils.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../services/address_service.dart';
import '../services/order_service.dart';
import '../widgets/order_widgets.dart';
import 'transaction_detail_screen.dart';

/// Ringkasan pesanan sebelum membayar.
/// Tombol "Bayar Sekarang":
/// 1. Server membuat pesanan (Menunggu Pembayaran) + halaman bayar Midtrans.
/// 2. Keranjang dikosongkan.
/// 3. Pindah ke Detail Transaksi, yang langsung membuka halaman bayar dan
///    mengecek statusnya saat user kembali ke app.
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
  bool _isPaying = false;

  /// Alamat utama user. Server memakai alamat yang sama saat membuat pesanan.
  String _address = 'Memuat alamat...';

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    String text;
    try {
      final addresses = await AddressService.getAddresses();
      text = addresses.isEmpty
          ? ''
          : '${addresses.first.recipientName} (${addresses.first.phone})\n'
              '${addresses.first.fullAddress}';
    } catch (e) {
      debugPrint('Gagal memuat alamat: $e');
      text = 'Alamat utamamu akan dipakai untuk pengiriman.';
    }
    if (mounted) setState(() => _address = text);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _pay() async {
    setState(() => _isPaying = true);
    try {
      final order = await OrderService.createPayment(widget.items);
      if (!mounted) return;
      AppStateScope.read(context).clearCart();

      // Harga bisa berubah sejak buku dimasukkan ke keranjang. Kalau berbeda,
      // user melihat total barunya dulu sebelum membayar.
      final samePrice = order.total == widget.total;
      if (!samePrice) {
        _showSnack(
            'Harga buku berubah. Periksa total terbaru sebelum membayar.');
      }
      Navigator.pushReplacement(
        context,
        noAnimRoute(
            TransactionDetailScreen(order: order, openPayment: samePrice)),
      );
    } on OrderException catch (e) {
      if (!mounted) return;
      setState(() => _isPaying = false);
      _showSnack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Jangan bisa keluar saat pesanan sedang dibuat.
      canPop: !_isPaying,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(
                title: 'Checkout',
                onBack: _isPaying ? null : () => Navigator.pop(context),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: OrderSummaryCards(
                    items: widget.items,
                    shippingAddress: _address,
                    subtotal: widget.subtotal,
                    deliveryFee: widget.deliveryFee,
                    total: widget.total,
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildActions(),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Pembayaran lewat Midtrans: QRIS, e-wallet, atau virtual account.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textGrey),
          ),
          const SizedBox(height: 10),
          PrimaryActionButton(
            label: 'Bayar Sekarang',
            isLoading: _isPaying,
            onPressed: _pay,
          ),
        ],
      ),
    );
  }
}
