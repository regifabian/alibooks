import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'constants/app_system_ui.dart';
import 'constants/app_theme.dart';
import 'providers/cart_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi koneksi Supabase (database yang sama dengan admin).
  await SupabaseConfig.initialize();

  // Paksa orientasi portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Tampilan layar penuh (edge-to-edge): app digambar sampai ke balik
  // status bar & navigasi sistem, jadi tidak ada strip hitam di bawah.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(AppSystemUi.light);
  runApp(const AliBooksApp());
}

class AliBooksApp extends StatelessWidget {
  const AliBooksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: AppState(),
      child: MaterialApp(
      title: 'Ali Books',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Bawaan semua layar. Layar berheader hijau menimpanya sendiri.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppSystemUi.light,
        child: child!,
      ),
      home: const SplashScreen(),
      ),
    );
  }
}
