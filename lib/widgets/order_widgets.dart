import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../models/order_model.dart';
import '../utils/format_utils.dart';
import 'app_badge.dart';
import 'app_card.dart';
import 'book_thumb.dart';
import 'soft_panel.dart';
import 'summary_row.dart';

export 'app_card.dart';
export 'page_header.dart';
export 'summary_row.dart';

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
    return AppBadge(label: status.label, bg: bg, fg: fg);
  }
}

/// Nomor pesanan dan badge status. Badge turun baris kalau tidak muat,
/// supaya nomor pesanan tidak terpotong.
class OrderCodeRow extends StatelessWidget {
  final OrderModel order;
  const OrderCodeRow({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          Text(order.orderCode, style: AppText.bodyStrong()),
          OrderStatusBadge(status: order.status),
        ],
      ),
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
        BookThumb(imagePath: item.imagePath),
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
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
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
        AppCard(
          child: Column(
            children: [
              OrderCodeRow(order: order),
              const SizedBox(height: 6),
              SummaryRow(
                  label: 'Tanggal', value: formatDateTime(order.createdAt)),
              SummaryRow(label: 'Pemesan', value: order.customerUsername),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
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
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Buku yang dibeli (${items.fold(0, (sum, i) => sum + i.quantity)})'),
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.lg),
                OrderItemTile(item: items[i]),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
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
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            children: [
              SummaryRow(
                  label: 'Subtotal', value: formatRupiah(subtotal)),
              SummaryRow(
                  label: 'Fee Delivery',
                  value: formatRupiah(deliveryFee)),
              const SizedBox(height: AppSpacing.sm),
              SoftPanel(
                child: SummaryRow(
                    label: 'Total Amount',
                    value: formatRupiah(total),
                    bold: true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
