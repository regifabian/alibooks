import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../widgets/bottom_navbar.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';
import 'wishlist_screen.dart';
import 'profile_screen.dart';

/// Kategori yang diminta untuk dibuka di tab Katalog
/// (mis. saat klik kategori di Beranda). Dibaca lalu dikosongkan
/// oleh CatalogScreen.
final ValueNotifier<String?> catalogCategoryRequest = ValueNotifier(null);

/// Halaman utama berisi 4 tab (Beranda, Katalog, Wishlist, Profile).
/// - Klik navbar  → pindah tab secara instan.
/// - Geser (swipe) horizontal → pindah ke tab sebelah dengan animasi geser.
class MainShell extends StatefulWidget {
  final int initialIndex;

  /// true = navbar muncul dengan animasi naik dari bawah.
  final bool animateNavbar;

  const MainShell({
    super.key,
    this.initialIndex = 0,
    this.animateNavbar = true,
  });

  static _MainShellState? _active;

  /// Masuk ke Beranda (setelah splash / sign in / sign up): halaman
  /// muncul memudar (fade), lalu navbar naik dari bawah.
  static void enter(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionDuration: const Duration(milliseconds: 500),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      ),
      (route) => false,
    );
  }

  /// Sembunyikan / tampilkan navbar (dipakai saat edit profil).
  /// Navbar turun keluar layar, atau naik kembali, dengan animasi.
  static void setNavbarVisible(bool visible) =>
      _active?._setNavbarVisible(visible);

  /// Buka tab tertentu dari mana saja (termasuk dari halaman yang di-push
  /// di atas shell, seperti detail buku atau keranjang). Halaman di atas
  /// shell akan ditutup. [category] hanya berlaku untuk tab Katalog.
  static void openTab(BuildContext context, int index, {String? category}) {
    if (index == 1) catalogCategoryRequest.value = category ?? 'All';

    final shell = _active;
    final shellRoute = shell?._route;
    if (shell != null && shellRoute != null && shellRoute.isActive) {
      Navigator.of(context).popUntil((route) => route == shellRoute);
      shell._jumpTo(index);
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) =>
              MainShell(initialIndex: index, animateNavbar: false),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ),
        (route) => false,
      );
    }
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _navbarController;
  late final Animation<Offset> _navbarSlide;

  /// 1 = navbar tampil, 0 = tersembunyi. Tinggi area navbar ikut mengecil,
  /// jadi halaman di atasnya mendapat ruang sampai ke bawah layar.
  late final AnimationController _navbarVisibility;
  bool _navbarHidden = false;
  late int _currentIndex;
  ModalRoute<dynamic>? _route;

  static const _pages = <Widget>[
    HomeScreen(),
    CatalogScreen(),
    WishlistScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    MainShell._active = this;

    _navbarController = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
    _navbarSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: _navbarController, curve: Curves.easeOutCubic),
    );
    _navbarVisibility = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
      value: 1,
    );
    if (widget.animateNavbar) {
      // Mulai sedikit setelah halaman memudar masuk.
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) _navbarController.forward();
      });
    } else {
      _navbarController.value = 1;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    if (MainShell._active == this) MainShell._active = null;
    _pageController.dispose();
    _navbarController.dispose();
    _navbarVisibility.dispose();
    super.dispose();
  }

  void _setNavbarVisible(bool visible) {
    if (!mounted) return;
    setState(() => _navbarHidden = !visible);
    _navbarVisibility.animateTo(
      visible ? 1 : 0,
      curve: Curves.easeInOutCubic,
    );
  }

  /// Pindah tab tanpa animasi (dipakai saat klik navbar).
  void _jumpTo(int index) {
    if (_pageController.hasClients) _pageController.jumpToPage(index);
    if (_currentIndex != index) setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Saat edit profil, layar sampai ke bawah berwarna hijau tua.
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            _navbarHidden ? Brightness.light : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        // Navbar mengambang di atas isi tab. Tinggi navbar diteruskan ke tab
        // sebagai MediaQuery padding bawah.
        extendBody: true,
        body: PageView(
          controller: _pageController,
          // Saat navbar disembunyikan (edit profil), halaman tidak bisa digeser.
          physics: _navbarHidden
              ? const NeverScrollableScrollPhysics()
              : const PageScrollPhysics(parent: ClampingScrollPhysics()),
          onPageChanged: (index) => setState(() => _currentIndex = index),
          children: [for (final page in _pages) _KeepAlivePage(child: page)],
        ),
        bottomNavigationBar: ClipRect(
          child: AnimatedBuilder(
            animation: _navbarVisibility,
            builder: (context, child) => Align(
              alignment: Alignment.topCenter,
              heightFactor: _navbarVisibility.value,
              child: child,
            ),
            child: SlideTransition(
              position: _navbarSlide,
              child: BottomNavBar(
                currentIndex: _currentIndex,
                onTap: _jumpTo,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Menjaga state tiap tab (posisi scroll, data yang sudah dimuat)
/// tetap tersimpan saat digeser ke tab lain.
class _KeepAlivePage extends StatefulWidget {
  final Widget child;
  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
