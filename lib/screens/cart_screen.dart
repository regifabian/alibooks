import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../utils/nav_utils.dart';
import '../providers/cart_provider.dart';
import '../models/order_model.dart';
import '../models/book_model.dart';
import '../widgets/book_image.dart';
import '../widgets/app_feedback.dart';
import 'main_shell.dart';
import 'address_form_screen.dart';
import 'transaction_detail_screen.dart';
import '../services/address_service.dart';
import '../services/order_service.dart';

bool _checkingAddress = false;

/// Pastikan user sudah punya alamat pengiriman. Kalau belum, muncul popup
/// yang meminta menambahkan alamat dulu (dengan tombol ke form alamat).
/// Mengembalikan true kalau user sudah/baru saja punya alamat.
/// [action] melengkapi kalimat popup, mis. "membuka keranjang".
Future<bool> ensureHasAddress(BuildContext context,
    {required String action}) async {
  if (_checkingAddress) return false;
  _checkingAddress = true;
  try {
    final bool hasAddress;
    try {
      hasAddress = await AddressService.hasAnyAddress();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Gagal memeriksa alamat. Periksa koneksi internet kamu.'),
          behavior: SnackBarBehavior.floating,
        ));
      }
      return false;
    }
    if (hasAddress) return true;
    if (!context.mounted) return false;

    final addNow = await showConfirmDialog(
      context,
      icon: Icons.location_on_outlined,
      title: 'Alamat Belum Ada',
      message: 'Kamu harus menambahkan alamat pengiriman terlebih dahulu '
          'sebelum bisa $action.',
      cancelLabel: 'Nanti',
      confirmLabel: 'Tambah Alamat',
    );
    if (!addNow || !context.mounted) return false;
    final saved = await Navigator.push<bool>(
      context,
      slideRoute(const AddressFormScreen(isFirstAddress: true)),
    );
    return saved == true;
  } finally {
    _checkingAddress = false;
  }
}

/// Buka halaman Keranjang. Akun yang belum punya alamat harus menambahkan
/// alamat dulu; setelah alamat tersimpan langsung lanjut ke keranjang.
Future<void> openCart(BuildContext context) async {
  final ok = await ensureHasAddress(context, action: 'membuka keranjang');
  if (!ok || !context.mounted) return;
  await Navigator.push(context, slideRoute(const CartScreen()));
}

/// Tambah buku ke keranjang (tombol keranjang di buku). Akun yang belum
/// punya alamat harus menambahkan alamat dulu.
Future<void> addBookToCart(BuildContext context, BookModel book,
    {int quantity = 1}) async {
  final ok = await ensureHasAddress(context,
      action: 'menambahkan buku ke keranjang');
  if (!ok || !context.mounted) return;
  final state = AppStateScope.read(context);
  for (int i = 0; i < quantity; i++) {
    state.addToCart(book);
  }
  showAddedToCartSnack(context, book.title);
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  /// true saat server sedang membuat pesanan.
  bool _isCheckingOut = false;

  String _formatPrice(double price) {
    final parts = price.toInt().toString();
    final buf = StringBuffer();
    int count = 0;
    for (int i = parts.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write('.');
      buf.write(parts[i]);
      count++;
    }
    return 'Rp ${buf.toString().split('').reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cartItems = state.cartItems;
    final isEmpty = cartItems.isEmpty;

    final scaffold = Scaffold(
      backgroundColor: AppColors.background,
      // Bawah tidak dibungkus SafeArea kalau ada bar Total/Checkout,
      // karena bar itu sudah memberi ruang untuk navigasi sistem sendiri.
      body: SafeArea(
        bottom: isEmpty,
        child: Column(
          children: [
            // AppBar custom
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'My Cart',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            // Konten
            Expanded(
              child: isEmpty
                  ? _buildEmptyCart(context)
                  : _buildCartList(context, state),
            ),

            // Bottom bar checkout (hanya tampil kalau ada isi)
            if (!isEmpty) _buildBottomBar(context, state),
          ],
        ),
      ),
    );

    // Selama pesanan dibuat, user tidak bisa keluar atau mengubah keranjang.
    return PopScope(
      canPop: !_isCheckingOut,
      child: AbsorbPointer(absorbing: _isCheckingOut, child: scaffold),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('alibooks/icon/empty-cart.webp', width: 140, height: 140),
            const SizedBox(height: 24),
            Text(
              'Keranjangmu masih kosong',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Belum ada buku yang kamu pilih. Yuk, mulai cari buku yang kamu inginkan di katalog.',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textGrey, height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  MainShell.openTab(context, 1);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  'Lihat Katalog',
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartList(BuildContext context, AppState state) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: state.cartItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = state.cartItems[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              // Gambar buku
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 70,
                  height: 90,
                  color: AppColors.primary,
                  child: BookImage(imagePath: item.book.imagePath, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(width: 14),
              // Info buku
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.book.title,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        // Tombol hapus (X)
                        GestureDetector(
                          onTap: () => state.removeFromCart(item.book.id),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: AppColors.cardBackground,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 14, color: AppColors.textGrey),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.book.author,
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatPrice(item.book.price),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        // Quantity selector
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => state.decreaseQty(item.book.id),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.cardBackground,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Icon(Icons.remove, size: 14, color: AppColors.textDark),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                '${item.quantity}',
                                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => state.increaseQty(item.book.id),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.add, size: 14, color: AppColors.white),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Popup konfirmasi sebelum checkout. Kalau dikonfirmasi:
  /// 1. Server membuat pesanan (Menunggu Pembayaran) + halaman bayar Midtrans.
  /// 2. Keranjang dikosongkan.
  /// 3. Halaman Cart diganti Detail Transaksi, jadi tombol kembali di sana
  ///    menuju halaman sebelum Cart (Beranda / Katalog / Wishlist).
  Future<void> _confirmCheckout(AppState state) async {
    final total = state.cartTotal;
    final confirm = await showConfirmDialog(
      context,
      icon: Icons.shopping_bag_outlined,
      title: 'Konfirmasi Checkout',
      message: 'Apakah kamu yakin ingin checkout pesanan ini dengan total '
          '${_formatPrice(total)}?',
      cancelLabel: 'Batal',
      confirmLabel: 'Ya, Checkout',
    );
    if (!confirm || !mounted) return;

    setState(() => _isCheckingOut = true);
    try {
      final order = await OrderService.createPayment(
          state.cartItems.map(OrderItem.fromCartItem).toList());
      if (!mounted) return;
      state.clearCart();

      // Harga dihitung server, jadi bisa berbeda dari yang ada di keranjang.
      if (order.total != total) {
        _showSnack(
            'Harga buku berubah. Periksa total terbaru sebelum membayar.');
      }
      Navigator.pushReplacement(
        context,
        noAnimRoute(TransactionDetailScreen(order: order)),
      );
    } on OrderException catch (e) {
      if (!mounted) return;
      setState(() => _isCheckingOut = false);
      _showSnack(e.message);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Widget _buildBottomBar(BuildContext context, AppState state) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomBarPadding(context)),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, -4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal',
                  style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textGrey)),
              Text(_formatPrice(state.cartSubtotal),
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Fee Delivery',
                  style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textGrey)),
              Text(_formatPrice(state.deliveryFee),
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: AppColors.border, thickness: 1, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount',
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              Text(_formatPrice(state.cartTotal),
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isCheckingOut ? null : () => _confirmCheckout(state),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: _isCheckingOut
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.primary),
                    )
                  : Text(
                      'Checkout',
                      style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
