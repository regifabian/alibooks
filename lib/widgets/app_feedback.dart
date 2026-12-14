import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import 'app_button.dart';

enum AppSnackType { info, success, error }

/// Pesan singkat mengambang di bawah layar.
void showAppSnack(BuildContext context, String message,
        {AppSnackType type = AppSnackType.info}) =>
    showAppSnackOn(ScaffoldMessenger.maybeOf(context), message, type: type);

/// Sama dengan [showAppSnack], untuk pemanggil yang mengambil messenger
/// sebelum `await` karena layarnya bisa sudah ditutup.
void showAppSnackOn(ScaffoldMessengerState? messenger, String message,
    {AppSnackType type = AppSnackType.info}) {
  final icon = switch (type) {
    AppSnackType.info => null,
    AppSnackType.success => Icons.check_circle_rounded,
    AppSnackType.error => Icons.error_outline_rounded,
  };
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: AppColors.white, size: 20),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(message, style: AppText.body(AppColors.white))),
        ],
      ),
      backgroundColor:
          type == AppSnackType.error ? AppColors.danger : AppColors.forest,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.inner)),
    ));
}

/// Notifikasi setelah buku ditambahkan ke keranjang,
/// contoh: Buku "Atomic Habits" ditambahkan ke keranjang.
void showAddedToCartSnack(BuildContext context, String bookTitle) =>
    showAppSnack(context, 'Buku "$bookTitle" ditambahkan ke keranjang',
        type: AppSnackType.success);

/// Popup konfirmasi dengan dua tombol.
/// [destructive] = true membuat tombol konfirmasi merah (mis. Logout).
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
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.panel)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: destructive ? AppColors.dangerSoft : AppColors.mint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    color: destructive ? AppColors.dangerText : AppColors.forest,
                    size: 28),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(title, textAlign: TextAlign.center, style: AppText.title()),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.body(AppColors.textGrey),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: cancelLabel,
                    variant: AppButtonVariant.outline,
                    onPressed: () => Navigator.pop(ctx, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(
                    label: confirmLabel,
                    variant: destructive
                        ? AppButtonVariant.danger
                        : AppButtonVariant.primary,
                    onPressed: () => Navigator.pop(ctx, true),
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
