import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';
import '../constants/app_text.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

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
                          boxShadow: AppShadows.subtle,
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
                    'About App',
                    style: AppText.title(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildLogoSection(),
                    const SizedBox(height: 32),
                    _buildInfoCard('About', 'Ali Books adalah aplikasi toko buku online yang menyediakan beragam pilihan buku. Telusuri katalog, simpan buku incaranmu di wishlist, lalu pesan dengan mudah dari satu aplikasi.'),
                    const SizedBox(height: 16),
                    _buildDevelopersCard(),
                    const SizedBox(height: 16),
                    _buildContactCard(),
                    const SizedBox(height: 32),
                    Text('Made by Kelompok 1 | 2026',
                      style: AppText.caption(AppColors.textGrey)),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoSection() {
    return Column(
      children: [
        Container(
          width: 80, height: 80,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'alibooks/icon/logo.webp',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: AppColors.primary,
              child: const Icon(Icons.menu_book_rounded, color: AppColors.white, size: 40),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Ali Books',
          style: AppText.display()),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(20)),
          child: Text('Version 1.1.0',
            style: AppText.caption(AppColors.textGrey).copyWith(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
            style: AppText.section()),
          const SizedBox(height: 12),
          Text(content,
            style: AppText.body(AppColors.textGrey)),
        ],
      ),
    );
  }

  Widget _buildDevelopersCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Developers',
            style: AppText.section()),
          const SizedBox(height: 16),
          _buildDeveloperItem('IR', 'IBNU RIZAL KHOIRRU ROKHIM', '23104410023'),
          _buildDeveloperItem('GH', 'GHEAN ANUNO HAFIDZ SANTOSO', '23104410030'),
          _buildDeveloperItem('MF', 'M. REGI FABIAN NASHFI', '23104410037'),
        ],
      ),
    );
  }

  Widget _buildDeveloperItem(String initial, String name, String nim) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(initial, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.label()),
                Text(nim, style: AppText.small(AppColors.textGrey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contact',
            style: AppText.section()),
          const SizedBox(height: 16),
          _buildContactItem(Icons.phone_android_rounded, 'WhatsApp', '088217337350'),
          _buildContactItem(Icons.email_outlined, 'Email', 'alibooks@gmail.com'),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.caption(AppColors.textGrey)),
              Text(value, style: AppText.label()),
            ],
          ),
        ],
      ),
    );
  }
}