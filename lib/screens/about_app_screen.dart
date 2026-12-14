import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../widgets/app_badge.dart';
import '../widgets/app_card.dart';
import '../widgets/icon_bubble.dart';
import '../widgets/page_header.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'About App',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen,
                    AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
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
        const SizedBox(height: AppSpacing.xs),
        const AppBadge(label: 'Version 1.1.0'),
      ],
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return AppCard(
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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Developers',
            style: AppText.section()),
          const SizedBox(height: AppSpacing.xs),
          _buildDeveloperItem('IR', 'IBNU RIZAL KHOIRRU ROKHIM', '23104410023'),
          _buildDeveloperItem('GH', 'GHEAN ANUNO HAFIDZ SANTOSO', '23104410030'),
          _buildDeveloperItem('MF', 'M. REGI FABIAN NASHFI', '23104410037'),
        ],
      ),
    );
  }

  Widget _buildDeveloperItem(String initial, String name, String nim) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
                gradient: AppGradients.brandSubtle, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(initial, style: AppText.label(AppColors.white)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.label()),
                Text(nim, style: AppText.caption()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Contact',
            style: AppText.section()),
          const SizedBox(height: AppSpacing.xs),
          _buildContactItem(Icons.phone_android_rounded, 'WhatsApp', '088217337350'),
          _buildContactItem(Icons.email_outlined, 'Email', 'alibooks@gmail.com'),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        children: [
          IconBubble(icon: icon),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.caption()),
                Text(value, style: AppText.label()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
