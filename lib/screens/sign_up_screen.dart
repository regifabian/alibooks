import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_radius.dart';
import '../constants/app_text.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../widgets/pressable.dart';
import 'main_shell.dart';

/// Kolom hijau berisi form, ditampilkan di dalam [WelcomeScreen].
/// Animasi masuk/keluarnya diatur oleh WelcomeScreen.
class SignUpPanel extends StatefulWidget {
  /// Dipanggil saat klik "Sign In" atau setelah daftar tapi belum bisa login otomatis.
  final VoidCallback onSwitchToSignIn;

  const SignUpPanel({super.key, required this.onSwitchToSignIn});

  @override
  State<SignUpPanel> createState() => _SignUpPanelState();
}

class _SignUpPanelState extends State<SignUpPanel> {
  final _gmailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  @override
  void dispose() {
    _gmailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final email = _gmailController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (email.isEmpty ||
        username.isEmpty ||
        password.isEmpty ||
        confirm.isEmpty) {
      _showError('Semua kolom harus diisi.');
      return;
    }
    if (!_emailRegex.hasMatch(email)) {
      _showError('Format email tidak valid.');
      return;
    }
    if (password.length < 8) {
      _showError('Password minimal 8 karakter.');
      return;
    }
    if (password != confirm) {
      _showError('Konfirmasi password tidak cocok.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final loggedIn = await AuthService.signUp(
        email: email,
        password: password,
        username: username,
      );
      if (!mounted) return;

      if (loggedIn) {
        // Langsung login → ke Home.
        if (!mounted) return;
        await AppStateScope.of(context).loadWishlist();
        if (!mounted) return;
        MainShell.enter(context);
      } else {
        // Coba auto sign-in langsung (karena auto-confirm di database)
        try {
          await AuthService.signIn(usernameOrEmail: email, password: password);
          if (!mounted) return;
          await AppStateScope.of(context).loadWishlist();
          if (!mounted) return;
          MainShell.enter(context);
        } catch (_) {
          if (!mounted) return;
          _showMessage(
            'Pendaftaran berhasil! Silakan Sign In.',
            isError: false,
          );
          widget.onSwitchToSignIn();
        }
      }
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Gagal mendaftar. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) => _showMessage(message, isError: true);

  void _showMessage(String message, {required bool isError}) {
    showAppSnack(context, message,
        type: isError ? AppSnackType.error : AppSnackType.success);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          24, 32, 24, 36 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        gradient: AppGradients.brandVertical,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.panel)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Register!',
              style: AppText.headline(AppColors.white),
            ),
          ),
          const SizedBox(height: 24),

          // Gmail
          Text(
            'Gmail',
            style: AppText.label(AppColors.white),
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _gmailController,
            hint: 'nama@gmail.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),

          // Username
          Text(
            'Username',
            style: AppText.label(AppColors.white),
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _usernameController,
            hint: 'username',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 14),

          // Password
          Text(
            'Password',
            style: AppText.label(AppColors.white),
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _passwordController,
            hint: 'Minimal 8 karakter',
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: 14),

          // Confirm Password
          Text(
            'Confirm Password',
            style: AppText.label(AppColors.white),
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _confirmPasswordController,
            hint: 'Ulangi password',
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: 28),

          // Tombol Sign Up
          AppButton(
            label: 'Sign Up',
            variant: AppButtonVariant.onDarkAccent,
            isLoading: _isLoading,
            onPressed: _handleSignUp,
          ),
          const SizedBox(height: 16),

          // Link ke Sign In
          Center(
            child: Pressable.link(
              onTap: widget.onSwitchToSignIn,
              child: Text.rich(
                TextSpan(
                  style: AppText.body(AppColors.white.withValues(alpha: 0.95)),
                  children: [
                    const TextSpan(text: 'Already have an account? '),
                    TextSpan(
                      text: 'Sign In',
                      style: AppText.label(AppColors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return AppTextField(
      controller: controller,
      hint: hint,
      icon: icon,
      keyboardType: keyboardType,
      isPassword: isPassword,
      onDark: true,
      // Tanpa popup salin/tempel, pemeriksa ejaan, dan kaca pembesar.
      textTools: false,
    );
  }
}
