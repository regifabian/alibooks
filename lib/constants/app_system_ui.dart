import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Warna ikon status bar dan navigasi sistem. Dipasang lewat
/// `AnnotatedRegion`, jadi kembali sendiri saat layarnya ditutup.
class AppSystemUi {
  /// Bawaan semua layar: ikon gelap di atas latar terang.
  static const SystemUiOverlayStyle light = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  /// Bagian atas layar hijau: ikon status bar putih.
  static final SystemUiOverlayStyle greenHeader =
      light.copyWith(statusBarIconBrightness: Brightness.light);

  /// Seluruh layar hijau.
  static final SystemUiOverlayStyle green =
      greenHeader.copyWith(systemNavigationBarIconBrightness: Brightness.light);

  /// Hanya bagian bawah layar yang hijau.
  static final SystemUiOverlayStyle greenBottom =
      light.copyWith(systemNavigationBarIconBrightness: Brightness.light);
}
