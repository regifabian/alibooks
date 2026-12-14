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
class SignInPanel extends StatefulWidget {
  /// Dipanggil saat klik "Sign Up" (pindah ke kolom daftar).
  final VoidCallback onSwitchToSignUp;

  const SignInPanel({super.key, required this.onSwitchToSignUp});

  @override
  State<SignInPanel> createState() => _SignInPanelState();
}

class _SignInPanelState extends State<SignInPanel> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      _showError('Username dan password harus diisi.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await AuthService.signIn(usernameOrEmail: username, password: password);
      if (!mounted) return;
      // Load wishlist dari Supabase setelah login berhasil
      await AppStateScope.of(context).loadWishlist();
      if (!mounted) return;
      MainShell.enter(context);
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Gagal masuk. Periksa koneksi internet kamu.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    showAppSnack(context, message, type: AppSnackType.error);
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
              'Welcome Back!',
              style: AppText.headline(AppColors.white),
            ),
          ),
          const SizedBox(height: 24),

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
            keyboardType: TextInputType.text,
          ),
          const SizedBox(height: 16),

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
          const SizedBox(height: 28),

          // Tombol Sign In
          AppButton(
            label: 'Sign In',
            variant: AppButtonVariant.onDarkAccent,
            isLoading: _isLoading,
            onPressed: _handleSignIn,
          ),
          const SizedBox(height: 16),

          // Link ke Sign Up
          Center(
            child: Pressable.link(
              onTap: widget.onSwitchToSignUp,
              child: Text.rich(
                TextSpan(
                  style: AppText.body(AppColors.white.withValues(alpha: 0.95)),
                  children: [
                    const TextSpan(text: "Don't have an account? "),
                    TextSpan(
                      text: 'Sign Up',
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
