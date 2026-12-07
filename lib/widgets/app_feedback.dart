import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Warna merah & hijau untuk tombol popup konfirmasi.
const Color _dangerRed = Color(0xFFD32F2F);
const Color _successGreen = Color(0xFF2E7D32);

/// Notifikasi (snackbar) setelah buku ditambahkan ke keranjang,
/// contoh: Buku "Atomic Habits" ditambahkan ke keranjang.
void showAddedToCartSnack(BuildContext context, String bookTitle) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Buku "$bookTitle" ditambahkan ke keranjang',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
}

/// Popup konfirmasi bergaya aplikasi dengan dua tombol:
/// tombol batal dan tombol konfirmasi.
/// [destructive] = true membuat tombol konfirmasi merah (mis. Logout),
/// false membuat tombol konfirmasi hijau (mis. Checkout).
/// Mengembalikan true jika pengguna menekan tombol konfirmasi.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  IconData? icon,
  bool destructive = false,
}) async {
  final confirmColor = destructive ? _dangerRed : _successGreen;
  // Pada aksi destruktif tombol batal dibuat hijau tema agar kontras
  // dengan tombol konfirmasi merah.
  final cancelColor = destructive ? AppColors.primary : _dangerRed;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: confirmColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: confirmColor, size: 28),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.textGrey, height: 1.5),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: cancelColor,
                      backgroundColor: cancelColor.withValues(alpha: 0.06),
                      side: BorderSide(color: cancelColor, width: 1.4),
                      padding:
                          const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _buttonLabel(cancelLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmColor,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      padding:
                          const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _buttonLabel(confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result == true;
}

/// Teks tombol popup: selalu satu baris & di tengah. Kalau ukuran huruf HP
/// besar, teks mengecil otomatis (tidak turun ke baris kedua).
Widget _buttonLabel(String text) {
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      textAlign: TextAlign.center,
      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
    ),
  );
}
