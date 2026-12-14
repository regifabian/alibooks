import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';
import '../constants/app_text.dart';
import '../models/order_model.dart';
import '../utils/format_utils.dart';
import 'book_image.dart';

/// Header halaman: tombol back di kiri + judul di tengah
/// (sama dengan header Cart / Address).
class PageHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const PageHeader({super.key, required this.title, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (onBack != null)
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: onBack,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: AppShadows.subtle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new,
                      size: 16, color: AppColors.primary),
                ),
              ),
            ),
          Text(
            title,
            style: AppText.title(),
          ),
        ],
      ),
    );
  }
}

/// Badge status pesanan: Menunggu Pembayaran (biru), Diproses (kuning),
/// Selesai (hijau), Dibatalkan (merah), Kedaluwarsa (abu-abu).
class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;
  const OrderStatusBadge({super.key, required this.status});

  static (Color bg, Color fg) colorsFor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingPayment:
        return (AppColors.statusPendingSoft, AppColors.statusPending);
      case OrderStatus.processing:
        return (AppColors.statusProcessingSoft, AppColors.statusProcessing);
      case OrderStatus.completed:
        return (AppColors.statusCompletedSoft, AppColors.statusCompleted);
      case OrderStatus.cancelled:
        return (AppColors.statusCancelledSoft, AppColors.statusCancelled);
      case OrderStatus.expired:
        return (AppColors.statusExpiredSoft, AppColors.statusExpired);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colorsFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        status.label,
        style: AppText.badge(fg),
      ),
    );
  }
}

/// Kartu putih dengan sudut membulat, dipakai di detail transaksi.
class InfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const InfoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: child,
    );
  }
}

/// Satu baris buku yang dibeli.
class OrderItemTile extends StatelessWidget {
  final OrderItem item;
  const OrderItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 52,
            height: 68,
            color: AppColors.primary,
            child: BookImage(imagePath: item.imagePath, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(),
              ),
              Text(
                item.author,
                style: AppText.small(),
              ),
              const SizedBox(height: 4),
              Text(
                '${item.quantity} x ${formatRupiah(item.price)}',
                style: AppText.caption(),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          formatRupiah(item.totalPrice),
          style: AppText.label(),
        ),
      ],
    );
  }
}

/// Baris label – nilai untuk ringkasan pembayaran.
class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const SummaryRow(
      {super.key, required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppText.body(bold ? AppColors.textDark : AppColors.textGrey).copyWith(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style: AppText.body().copyWith(fontSize: bold ? 16 : 13, fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Info pembayaran sesuai status pesanan.
class PaymentInfoCard extends StatelessWidget {
  final OrderModel order;
  const PaymentInfoCard({super.key, required this.order});

  /// Ikon, warna, judul, keterangan. null = tidak ada yang perlu ditampilkan.
  (IconData, Color, String, String)? get _content {
    if (order.isPaidAfterClosed) {
      return (
        Icons.info_outline_rounded,
        AppColors.warning,
        'Pembayaran masuk setelah pesanan ditutup',
        'Hubungi admin untuk menanyakan pengembalian dana. '
            'Kontak ada di halaman About App.',
      );
    }
    final (_, statusColor) = OrderStatusBadge.colorsFor(order.status);
    switch (order.status) {
      case OrderStatus.pendingPayment:
        return (
          Icons.schedule_rounded,
          statusColor,
          'Menunggu pembayaran',
          order.isPaymentOverdue
              ? 'Batas waktu bayar sudah lewat.'
              : 'Selesaikan pembayaran sebelum batas waktu di bawah ini.',
        );
      case OrderStatus.processing:
      case OrderStatus.completed:
        // Pesanan lama (sebelum Midtrans) tidak punya data pembayaran.
        if (order.paidAt == null) return null;
        return (
          Icons.check_circle_outline_rounded,
          statusColor,
          'Pembayaran berhasil',
          order.status == OrderStatus.processing
              ? 'Pesananmu sedang diproses admin.'
              : 'Pesananmu sudah selesai.',
        );
      case OrderStatus.cancelled:
        return (
          Icons.cancel_outlined,
          statusColor,
          'Pesanan dibatalkan',
          'Jangan lanjutkan pembayaran untuk pesanan ini.',
        );
      case OrderStatus.expired:
        return (
          Icons.timer_off_outlined,
          statusColor,
          'Pesanan kedaluwarsa',
          'Batas waktu bayar sudah habis. Silakan pesan ulang.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = _content;
    if (content == null) return const SizedBox.shrink();
    final (icon, color, title, text) = content;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title,
                      style: AppText.bodyStrong(color)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(text,
                style: AppText.caption()),
            if (order.status == OrderStatus.pendingPayment &&
                order.paymentExpiresAt != null)
              SummaryRow(
                  label: 'Batas waktu',
                  value: formatDateTime(order.paymentExpiresAt!)),
            if (order.paidAt != null) ...[
              SummaryRow(label: 'Metode bayar', value: order.paymentTypeLabel),
              SummaryRow(
                  label: 'Dibayar pada', value: formatDateTime(order.paidAt!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Isi lengkap pesanan: info pesanan, pembayaran, dan ringkasannya.
/// Dipakai di halaman Detail Transaksi.
class OrderDetailBody extends StatelessWidget {
  final OrderModel order;
  const OrderDetailBody({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(order.orderCode,
                      style: AppText.bodyStrong()),
                  OrderStatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 6),
              SummaryRow(
                  label: 'Tanggal', value: formatDateTime(order.createdAt)),
              SummaryRow(label: 'Pemesan', value: order.customerUsername),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PaymentInfoCard(order: order),
        OrderSummaryCards(
          items: order.items,
          shippingAddress: order.shippingAddress,
          subtotal: order.subtotal,
          deliveryFee: order.deliveryFee,
          total: order.total,
        ),
      ],
    );
  }
}

/// Daftar buku, alamat, dan ringkasan biaya.
/// Dipakai di halaman Detail Transaksi.
class OrderSummaryCards extends StatelessWidget {
  final List<OrderItem> items;
  final String shippingAddress;
  final double subtotal;
  final double deliveryFee;
  final double total;

  const OrderSummaryCards({
    super.key,
    required this.items,
    required this.shippingAddress,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: AppText.bodyStrong()),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Buku yang dibeli (${items.fold(0, (sum, i) => sum + i.quantity)})'),
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(
                        color: AppColors.border, thickness: 1, height: 1),
                  ),
                OrderItemTile(item: items[i]),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Alamat Pengiriman'),
              Text(
                shippingAddress.isEmpty
                    ? 'Belum ada alamat pengiriman.'
                    : shippingAddress,
                style: AppText.caption(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        InfoCard(
          child: Column(
            children: [
              SummaryRow(
                  label: 'Subtotal', value: formatRupiah(subtotal)),
              SummaryRow(
                  label: 'Fee Delivery',
                  value: formatRupiah(deliveryFee)),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child:
                    Divider(color: AppColors.border, thickness: 1, height: 1),
              ),
              SummaryRow(
                  label: 'Total Amount',
                  value: formatRupiah(total),
                  bold: true),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tombol utama selebar layar dengan indikator loading.
class PrimaryActionButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.primary),
              )
            : Text(label,
                style: AppText.button()),
      ),
    );
  }
}
