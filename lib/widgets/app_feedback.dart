import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_radius.dart';
import '../constants/app_shadows.dart';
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
/// [icon] mengganti ikon bawaan [type].
void showAppSnackOn(ScaffoldMessengerState? messenger, String message,
    {AppSnackType type = AppSnackType.info, IconData? icon}) {
  final defaultIcon = switch (type) {
    AppSnackType.info => Icons.info_outline_rounded,
    AppSnackType.success => Icons.check_rounded,
    AppSnackType.error => Icons.error_outline_rounded,
  };
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      // SnackBar tidak menerima gradasi, jadi latarnya digambar di content.
      content: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          gradient: type == AppSnackType.error
              ? AppGradients.dangerUnderText
              : AppGradients.brandSubtle,
          borderRadius: BorderRadius.circular(AppRadius.inner),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon ?? defaultIcon,
                  color: AppColors.white, size: 18),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
                child: Text(message, style: AppText.body(AppColors.white))),
          ],
        ),
      ),
      padding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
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
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: AppColors.forest.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 220),
    transitionBuilder: (_, animation, __, child) {
      final curved =
          animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: curved.drive(Tween(begin: 0.94, end: 1.0)),
          child: child,
        ),
      );
    },
    pageBuilder: (ctx, _, __) => SafeArea(
      child: _ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
        destructive: destructive,
      ),
    ),
  );
  return result == true;
}

class _ConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData? icon;
  final bool destructive;

  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.icon,
    required this.destructive,
  });

  @override
  Widget build(BuildContext context) {
    final tint = destructive ? AppColors.dangerSoft : AppColors.mint;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.dialog),
        decoration: BoxDecoration(
          // Semburat tipis di 40% bagian atas.
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tint, AppColors.white],
            stops: const [0, 0.4],
          ),
          borderRadius: BorderRadius.circular(AppRadius.panel),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: destructive
                        ? AppGradients.danger
                        : AppGradients.brandSubtle,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.white, size: 28),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(title,
                textAlign: TextAlign.center, style: AppText.dialogTitle()),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.body(AppColors.textGrey),
            ),
            const SizedBox(height: AppSpacing.dialog),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: cancelLabel,
                    variant: AppButtonVariant.outline,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(
                    label: confirmLabel,
                    variant: destructive
                        ? AppButtonVariant.danger
                        : AppButtonVariant.primary,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
