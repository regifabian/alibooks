import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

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
                    'FAQ',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  children: [
                    for (final item in faqItems)
                      _buildFaqItem(context, item['question']!, item['answer']!),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqItem(BuildContext context, String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: AppColors.primary,
          collapsedIconColor: AppColors.primary,
          leading: const Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 22),
          title: Text(question,
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Text(answer,
                style: GoogleFonts.poppins(fontSize: 13, height: 1.5, color: Colors.black.withValues(alpha: 0.7))),
            ),
          ],
        ),
      ),
    );
  }
}