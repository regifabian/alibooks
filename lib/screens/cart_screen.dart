import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../utils/nav_utils.dart';
import '../utils/format_utils.dart';
import '../providers/cart_provider.dart';
import '../models/order_model.dart';
import '../models/book_model.dart';
import '../widgets/app_feedback.dart';
import '../widgets/page_header.dart';
import '../widgets/app_button.dart';
import '../widgets/book_row_tile.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/soft_panel.dart';
import '../widgets/summary_row.dart';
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
        showAppSnack(
          context,
          'Gagal memeriksa alamat. Periksa koneksi internet kamu.',
          type: AppSnackType.error,
        );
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
            PageHeader(
              title: 'My Cart',
              onBack: () => Navigator.pop(context),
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
    return Align(
      alignment: EmptyState.opticalCenter,
      child: SingleChildScrollView(
        child: EmptyState(
          image: 'alibooks/icon/empty-cart.webp',
          title: 'Keranjangmu masih kosong',
          message:
              'Belum ada buku yang kamu pilih. Yuk, mulai cari buku yang kamu inginkan di katalog.',
          action: AppButton(
            label: 'Lihat Katalog',
            onPressed: () => MainShell.openTab(context, 1),
          ),
        ),
      ),
    );
  }

  Widget _buildCartList(BuildContext context, AppState state) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screen, vertical: AppSpacing.sm),
      itemCount: state.cartItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final item = state.cartItems[index];
        return BookRowTile(
          key: ValueKey(item.book.id),
          book: item.book,
          topAction: CircleIconButton(
            icon: Icons.close,
            tooltip: 'Hapus dari keranjang',
            size: 28,
            iconSize: 14,
            background: AppColors.cardBackground,
            foreground: AppColors.textGrey,
            shadow: false,
            onTap: () => state.removeFromCart(item.book.id),
          ),
          bottomAction: QuantityStepper(
            value: item.quantity,
            onDecrease: () => state.decreaseQty(item.book.id),
            onIncrease: () => state.increaseQty(item.book.id),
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
          '${formatRupiah(total)}?',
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
      _showSnack(e.message, type: AppSnackType.error);
    }
  }

  void _showSnack(String message, {AppSnackType type = AppSnackType.info}) =>
      showAppSnack(context, message, type: type);

  Widget _buildBottomBar(BuildContext context, AppState state) {
    return BottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SummaryRow(
              label: 'Subtotal', value: formatRupiah(state.cartSubtotal)),
          SummaryRow(
              label: 'Fee Delivery', value: formatRupiah(state.deliveryFee)),
          const SizedBox(height: AppSpacing.sm),
          SoftPanel(
            child: SummaryRow(
                label: 'Total Amount',
                value: formatRupiah(state.cartTotal),
                bold: true),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Checkout',
            isLoading: _isCheckingOut,
            onPressed: () => _confirmCheckout(state),
          ),
        ],
      ),
    );
  }
}
