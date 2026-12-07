import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_colors.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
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

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  @override
  void initState() {
    super.initState();

    // Listener agar icon hilang saat mengetik
    _gmailController.addListener(() => setState(() {}));
    _usernameController.addListener(() => setState(() {}));
    _passwordController.addListener(() => setState(() {}));
    _confirmPasswordController.addListener(() => setState(() {}));
  }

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor:
            isError ? Colors.red.shade700 : const Color(0xFF2D6A45),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          24, 32, 24, 36 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Register!',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Gmail
          Text(
            'Gmail',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.white,
              fontWeight: FontWeight.w500,
            ),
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
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.white,
              fontWeight: FontWeight.w500,
            ),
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
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _passwordController,
            hint: 'Minimal 8 karakter',
            icon: Icons.lock_outline,
            isPassword: true,
            obscure: _obscurePassword,
            onToggleObscure: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
          const SizedBox(height: 14),

          // Confirm Password
          Text(
            'Confirm Password',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _confirmPasswordController,
            hint: 'Ulangi password',
            icon: Icons.lock_outline,
            isPassword: true,
            obscure: _obscureConfirmPassword,
            onToggleObscure: () {
              setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword);
            },
          ),
          const SizedBox(height: 28),

          // Tombol Sign Up
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSignUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D6A45),
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.white),
                      ),
                    )
                  : Text(
                      'Sign Up',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Link ke Sign In
          Center(
            child: GestureDetector(
              onTap: widget.onSwitchToSignIn,
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                  children: [
                    const TextSpan(text: 'Already have an account? '),
                    TextSpan(
                      text: 'Sign In',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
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
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final bool isEmpty = controller.text.isEmpty;

    return TextField(
      controller: controller,
      obscureText: isPassword ? obscure : false,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: AppColors.textDark,
      ),
      // Nonaktifkan context menu (popup cut/copy/paste/mic/emoji)
      contextMenuBuilder: (context, editableTextState) {
        return const SizedBox.shrink();
      },
      // Nonaktifkan spellcheck toolbar
      spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
      // Nonaktifkan magnifier agar tidak memicu toolbar
      magnifierConfiguration: TextMagnifierConfiguration.disabled,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.textGrey,
        ),
        filled: true,
        fillColor: AppColors.inputBackground,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        // Icon hanya tampil saat field kosong
        prefixIcon: isEmpty
            ? Icon(
                icon,
                color: AppColors.textGrey,
                size: 20,
              )
            : null,
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textGrey,
                  size: 20,
                ),
                onPressed: onToggleObscure,
              )
            : null,
      ),
    );
  }
}
