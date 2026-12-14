/// Jarak standar.
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;

  /// Jarak isi ke tepi kiri-kanan layar.
  static const double screen = xl;

  /// Padding isi popup.
  static const double dialog = 24;

  /// Padding isi card.
  static const double card = lg;
}

/// Ukuran layout yang dipakai lebih dari satu layar.
class AppLayout {
  /// Lebar banding tinggi `BookCard`, dipakai Beranda dan Katalog.
  static const double bookCardAspectRatio = 0.5;

  /// Lebar banding tinggi sampul buku.
  static const double coverAspectRatio = 2 / 3;

  /// Ukuran sentuh minimal tombol ikon.
  static const double minTouch = 44;
}
