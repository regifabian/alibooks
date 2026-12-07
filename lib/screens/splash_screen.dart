import 'package:material_ui/material_ui.dart';
import 'welcome_screen.dart';

/// Layar pertama saat app dibuka.
///
/// Splash tidak lagi berpindah (fade) ke halaman lain: animasi logo → teks
/// → kolom Welcome naik dari bawah semuanya terjadi di [WelcomeScreen],
/// sehingga logo & teks tetap di tempat dan hanya bergeser ke atas.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WelcomeScreen(playIntro: true);
  }
}
