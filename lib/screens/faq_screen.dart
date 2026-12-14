import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../widgets/app_card.dart';
import '../widgets/icon_bubble.dart';
import '../widgets/page_header.dart';
import '../widgets/pressable.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  final List<Map<String, String>> faqItems = const [
    {
      'question': 'Bagaimana cara memesan buku?',
      'answer': 'Pilih buku di halaman Beranda atau di Catalog untuk menemukan buku lebih banyak, tekan logo Keranjang, lalu buka Cart(logo keranjang di pojok kanan atas), lalu tekan Checkout dan Bayar Sekarang.',
    },
    {
      'question': 'Bagaimana cara membayar pesanan?',
      'answer': 'Pembayaran dilakukan lewat Midtrans. Kamu bisa memakai QRIS, e-wallet, atau virtual account. Selesaikan pembayaran dalam 60 menit. Statusnya berubah otomatis setelah pembayaran dikonfirmasi, dan bisa dicek di Transaction History.',
    },
    {
      'question': 'Bagaimana cara mencari buku?',
      'answer': 'Buka halaman Catalog, lalu ketik judul buku di kolom Search atau pilih kategori yang tersedia untuk menyaring daftar buku.',
    },
    {
      'question': 'Apa fungsi Wishlist?',
      'answer': 'Wishlist dipakai untuk menyimpan buku yang menarik perhatianmu. Tekan ikon hati pada buku, lalu semua buku yang kamu simpan akan muncul di halaman Wishlist agar mudah dicari nanti.',
    },
    {
      'question': 'Bagaimana cara mengubah alamat?',
      'answer': 'Buka halaman Profile, pilih Address, lalu tekan Edit pada alamat yang ingin diubah. Kamu juga bisa menambah alamat baru lewat tombol Add New Address.',
    },
    {
      'question': 'Di mana saya bisa melihat riwayat pesanan?',
      'answer': 'Buka halaman Profile, lalu pilih Transaction History. Di sana kamu bisa melihat daftar pesanan beserta tanggal, total, dan statusnya.',
    },
    {
      'question': 'Bagaimana menghubungi kami?',
      'answer': 'Kamu bisa menghubungi kami lewat WhatsApp atau Email untuk pertanyaan seputar buku atau pesananmu. Info Contact kami ada di halaman About App',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'FAQ',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen,
                    AppSpacing.sm, AppSpacing.screen, AppSpacing.xs),
                child: Column(
                  children: [
                    for (final item in faqItems)
                      _buildFaqItem(item['question']!, item['answer']!),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Pressable.passive(
        scale: Pressable.surfaceScale,
        builder: (_, pressed) => PressOverlay(
          pressed: pressed,
          radius: AppRadius.card,
          child: AppCard(
            padding: EdgeInsets.zero,
            child: Material(
              type: MaterialType.transparency,
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: ExpansionTile(
                // Tanpa garis atas-bawah bawaan saat dibuka.
                shape: const Border(),
                collapsedShape: const Border(),
                iconColor: AppColors.forest,
                collapsedIconColor: AppColors.forest,
                tilePadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.card, vertical: AppSpacing.xs),
                leading: const IconBubble(icon: Icons.help_outline_rounded),
                title:
                    Text(question, style: AppText.bodyStrong(AppColors.forest)),
                children: [
                  // Hanya pertanyaannya yang bisa diklik.
                  PressableBarrier(
                    child: Container(
                      width: double.infinity,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.card, 0, AppSpacing.card, AppSpacing.card),
                      child:
                          Text(answer, style: AppText.body(AppColors.textGrey)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
