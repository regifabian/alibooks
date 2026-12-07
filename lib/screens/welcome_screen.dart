import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import 'main_shell.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

enum _AuthPanel { welcome, signIn, signUp }

/// Satu layar untuk splash, welcome, sign in, dan sign up.
///
/// Alur animasi:
/// 1. (Splash) logo muncul di tengah, lalu teks "Ali Books" di bawahnya.
/// 2. Kolom hijau "Welcome" naik dari bawah; logo & teks ikut bergeser ke atas.
/// 3. Klik Sign In / Sign Up → kolom yang sekarang turun keluar, lalu kolom
///    berikutnya naik masuk.
/// Kalau user sudah login, setelah splash langsung memudar ke Beranda.
class WelcomeScreen extends StatefulWidget {
  /// true = putar animasi splash (logo lalu teks) dan cek sesi login.
  /// false = logo & teks langsung tampil, kolom Welcome langsung naik
  /// (dipakai setelah logout).
  final bool playIntro;

  const WelcomeScreen({super.key, this.playIntro = false});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _textController;

  /// 0 = kolom hijau tersembunyi di bawah, 1 = tampil penuh.
  late final AnimationController _sheetController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  _AuthPanel _panel = _AuthPanel.welcome;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _textController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _sheetController = AnimationController(vsync: this);

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );
    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeIn);
    _textFade = CurvedAnimation(parent: _textController, curve: Curves.easeIn);
    _textSlide =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    if (widget.playIntro) {
      _runIntro();
    } else {
      _logoController.value = 1;
      _textController.value = 1;
      Future.delayed(const Duration(milliseconds: 150), _showSheet);
    }
  }

  Future<void> _runIntro() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await _logoController.forward();
    if (!mounted) return;
    await _textController.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    // Sudah pernah login → langsung ke Beranda (memudar).
    if (AuthService.currentSession != null) {
      await AppStateScope.read(context).loadWishlist();
      if (!mounted) return;
      MainShell.enter(context);
      return;
    }
    _showSheet();
  }

  /// Kolom hijau naik dari bawah.
  Future<void> _showSheet() async {
    if (!mounted) return;
    await _sheetController.animateTo(
      1,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
    );
  }

  /// Kolom sekarang turun keluar, lalu kolom [next] naik masuk.
  Future<void> _switchTo(_AuthPanel next) async {
    if (_switching || next == _panel) return;
    _switching = true;
    FocusScope.of(context).unfocus();
    await _sheetController.animateTo(
      0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInCubic,
    );
    if (!mounted) return;
    setState(() => _panel = next);
    await _showSheet();
    _switching = false;
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Tombol kembali di Sign In / Sign Up → kembali ke kolom Welcome.
      canPop: _panel == _AuthPanel.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _switchTo(_AuthPanel.welcome);
      },
      // Layar penuh juga di layar pertama: navigasi sistem transparan,
      // ikonnya terang karena berada di atas kolom hijau.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
          systemNavigationBarContrastEnforced: false,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Logo + teks: mengisi sisa ruang di atas kolom hijau,
                      // jadi otomatis bergeser naik saat kolom hijau muncul.
                      Expanded(
                        child: SafeArea(
                          bottom: false,
                          child: Center(child: _buildBrand()),
                        ),
                      ),
                      // Kolom hijau: tingginya dibuka dari 0 → penuh sehingga
                      // terlihat naik dari bawah layar.
                      ClipRect(
                        child: AnimatedBuilder(
                          animation: _sheetController,
                          builder: (context, child) => Align(
                            alignment: Alignment.topCenter,
                            heightFactor: _sheetController.value,
                            child: child,
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(_panel),
                            child: _buildPanel(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: _logoFade,
          child: ScaleTransition(
            scale: _logoScale,
            child:
                Image.asset('alibooks/icon/logo.webp', width: 90, height: 90),
          ),
        ),
        // Gambar logo punya ruang kosong di bawahnya, jadi teks digeser
        // sedikit ke atas agar jaraknya dekat dengan logo.
        Transform.translate(
          offset: const Offset(0, -10),
          child: FadeTransition(
            opacity: _textFade,
            child: SlideTransition(
              position: _textSlide,
              child: Text(
                'Ali Books',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPanel() {
    switch (_panel) {
      case _AuthPanel.welcome:
        return _buildWelcomePanel();
      case _AuthPanel.signIn:
        return SignInPanel(
          onSwitchToSignUp: () => _switchTo(_AuthPanel.signUp),
        );
      case _AuthPanel.signUp:
        return SignUpPanel(
          onSwitchToSignIn: () => _switchTo(_AuthPanel.signIn),
        );
    }
  }

  Widget _buildWelcomePanel() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          28, 36, 28, 48 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Welcome!',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Dari satu halaman, banyak hal bisa berubah. Temukan bukumu dan pesan dengan mudah di Ali Books',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.white.withValues(alpha: 0.85),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 36),
          Row(
            children: [
              Expanded(
                child: _pillButton(
                  label: 'Sign In',
                  background: const Color(0xFF2D6A45),
                  foreground: AppColors.white,
                  onPressed: () => _switchTo(_AuthPanel.signIn),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _pillButton(
                  label: 'Sign Up',
                  background: AppColors.white,
                  foreground: AppColors.primary,
                  onPressed: () => _switchTo(_AuthPanel.signUp),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pillButton({
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        elevation: 0,
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }
}
