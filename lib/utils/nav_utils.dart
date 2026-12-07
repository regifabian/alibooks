import 'package:material_ui/material_ui.dart';

/// Route tanpa animasi untuk navigasi navbar
PageRouteBuilder<T> noAnimRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
}
/// Padding bawah untuk bar tombol yang menempel di dasar layar.
/// App berjalan edge-to-edge (menggambar sampai ke balik navigasi sistem),
/// jadi bar harus memberi ruang setinggi area navigasi sistem HP.
/// Minimal [min] agar tampilan di HP tanpa area navigasi tetap lega.
double bottomBarPadding(BuildContext context, {double min = 28}) {
  final inset = MediaQuery.paddingOf(context).bottom;
  return inset + 12 > min ? inset + 12 : min;
}

/// Route dengan animasi geser: halaman baru masuk dari kanan (bergeser ke
/// kiri), dan saat kembali halaman keluar ke kanan. Dipakai untuk Keranjang.
PageRouteBuilder<T> slideRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(curved),
        child: child,
      );
    },
  );
}
