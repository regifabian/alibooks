import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'constants/app_colors.dart';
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
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Poppins',
        useMaterial3: true,
        // Hilangkan efek ripple berlebihan
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      ),
      home: const SplashScreen(),
      ),
    );
  }
}
