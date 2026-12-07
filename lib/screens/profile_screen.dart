import 'dart:typed_data';
import 'dart:ui' show lerpDouble;
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../utils/nav_utils.dart';
import '../widgets/app_feedback.dart';
import 'faq_screen.dart';
import 'about_app_screen.dart';
import 'address_screen.dart';
import 'transaction_history_screen.dart';
import 'welcome_screen.dart';
import 'main_shell.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static const Color _accentGreen = Color(0xFF4EDB7A);

  /// 0 = header hijau biasa, 1 = panel hijau penuh (mode edit).
  late final AnimationController _editController;
  late final Animation<double> _editAnim;
  bool _editing = false;
  bool _saving = false;

  // Data profil yang tampil.
  String _username = '';
  String _email = '';
  String? _avatarUrl;

  // Isian form edit.
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  Uint8List? _pickedAvatar;
  String? _pickedAvatarExt;

  // Tinggi blok nama + email, diukur agar tinggi header pas.
  final _infoKey = GlobalKey();
  double _infoHeight = 56;

  @override
  void initState() {
    super.initState();
    _editController = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
    _editAnim = CurvedAnimation(
      parent: _editController,
      curve: Curves.easeInOutCubic,
    );
    _username =
        AuthService.currentUser == null ? '' : AuthService.currentUsername;
    _email = AuthService.currentUser?.email ?? '';
    _loadProfile();
  }

  @override
  void dispose() {
    _editController.dispose();
    for (final c in [_usernameCtrl, _emailCtrl, _passwordCtrl, _confirmCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ProfileService.getProfile();
      if (!mounted || profile == null) return;
      setState(() {
        if (profile.username.isNotEmpty) _username = profile.username;
        if (profile.email.isNotEmpty) _email = profile.email;
        _avatarUrl = profile.avatarUrl;
      });
    } catch (_) {
      // Tetap tampilkan data dari sesi login kalau gagal memuat.
    }
  }

  // ---------------------------------------------------------------------------
  // Edit profil
  // ---------------------------------------------------------------------------

  void _startEdit() {
    if (_editing) return;
    _usernameCtrl.text = _username;
    _emailCtrl.text = _email;
    _passwordCtrl.clear();
    _confirmCtrl.clear();
    _pickedAvatar = null;
    _pickedAvatarExt = null;
    setState(() => _editing = true);
    _editController.forward();
    MainShell.setNavbarVisible(false); // navbar turun keluar
  }

  Future<void> _closeEdit() async {
    FocusScope.of(context).unfocus();
    MainShell.setNavbarVisible(true); // navbar naik kembali
    await _editController.reverse();
    if (!mounted) return;
    setState(() {
      _editing = false;
      _pickedAvatar = null;
      _pickedAvatarExt = null;
    });
  }

  Future<void> _pickAvatar() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final name = file.name;
      if (!mounted) return;
      setState(() {
        _pickedAvatar = bytes;
        _pickedAvatarExt = name.contains('.') ? name.split('.').last : 'jpg';
      });
    } catch (_) {
      _showSnack('Gagal membuka galeri.', error: true);
    }
  }

  Future<void> _save() async {
    final username = _usernameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;

    if (username.isEmpty) return _showSnack('Username tidak boleh kosong.', error: true);
    if (username.contains('@')) {
      return _showSnack('Username tidak boleh mengandung @.', error: true);
    }
    if (!_emailRegex.hasMatch(email)) {
      return _showSnack('Format email tidak valid.', error: true);
    }
    if (password.isNotEmpty || confirm.isNotEmpty) {
      if (password.length < 8) {
        return _showSnack('Password minimal 8 karakter.', error: true);
      }
      if (password != confirm) {
        return _showSnack('Konfirmasi password tidak cocok.', error: true);
      }
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ProfileService.updateProfile(
        username: username,
        email: email,
        avatarBytes: _pickedAvatar,
        avatarExtension: _pickedAvatarExt,
        newPassword: password.isEmpty ? null : password,
      );
      await _loadProfile();
      if (!mounted) return;
      setState(() {
        _username = username;
        _email = email.toLowerCase();
      });
      await _closeEdit();
      _showSnack('Profil berhasil diperbarui');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: error ? Colors.red.shade700 : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ));
  }

  // ---------------------------------------------------------------------------
  // Logout
  // ---------------------------------------------------------------------------

  Future<void> _handleLogout() async {
    final confirm = await showConfirmDialog(
      context,
      icon: Icons.logout_rounded,
      title: 'Konfirmasi Logout',
      message: 'Apakah kamu yakin ingin keluar dari akun ini?',
      cancelLabel: 'Batal',
      confirmLabel: 'Ya, Logout',
      destructive: true,
    );
    if (!confirm || !mounted) return;
    final state = AppStateScope.read(context);
    state.clearWishlist();
    state.clearCart();
    await AuthService.signOut();
    if (!mounted) return;
    // Kembali ke welcome screen dan hapus semua route sebelumnya.
    Navigator.pushAndRemoveUntil(
      context,
      noAnimRoute(const WelcomeScreen()),
      (route) => false,
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  void _measureInfo() {
    final box = _infoKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final h = box.size.height;
    if ((h - _infoHeight).abs() > 0.5) setState(() => _infoHeight = h);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_editing) _measureInfo();
    });
    final topPad = MediaQuery.paddingOf(context).top + 24;
    // Tinggi header hijau saat tidak edit: padding atas + foto + jarak
    // + nama/email + padding bawah.
    final collapsedHeight = topPad + 90 + 14 + _infoHeight + 36;

    return PopScope(
      // Tombol kembali saat edit = Cancel.
      canPop: !_editing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _closeEdit();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              // Menu di bawah header.
              Positioned.fill(
                child: Column(
                  children: [
                    SizedBox(height: collapsedHeight),
                    Expanded(child: _buildMenu()),
                  ],
                ),
              ),
              // Panel hijau: header biasa ↔ panel edit penuh.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AnimatedBuilder(
                  animation: _editAnim,
                  builder: (context, _) => _buildGreenPanel(
                    t: _editAnim.value,
                    collapsedHeight: collapsedHeight,
                    fullHeight: constraints.maxHeight,
                    topPad: topPad,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreenPanel({
    required double t,
    required double collapsedHeight,
    required double fullHeight,
    required double topPad,
  }) {
    final height =
        lerpDouble(collapsedHeight, fullHeight.clamp(collapsedHeight, double.infinity), t)!;
    final radius = Radius.circular(28 * (1 - t));
    final fullyOpen = _editing && _editController.isCompleted;

    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(bottomLeft: radius, bottomRight: radius),
      ),
      child: SingleChildScrollView(
        physics: fullyOpen
            ? const ClampingScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        // Saat edit navbar disembunyikan, jadi beri ruang untuk garis
        // navigasi sistem HP di bawah form.
        padding: EdgeInsets.only(
          top: topPad,
          bottom: 24 +
              MediaQueryData.fromView(View.of(context)).padding.bottom * t,
        ),
        child: Column(
          children: [
            _buildAvatar(t),
            const SizedBox(height: 14),
            Stack(
              children: [
                // Nama + email (memudar saat masuk mode edit).
                IgnorePointer(
                  ignoring: t > 0.01,
                  child: Opacity(
                    opacity: (1 - t * 2).clamp(0.0, 1.0),
                    child: _buildInfo(),
                  ),
                ),
                // Form edit (muncul saat panel turun).
                if (t > 0)
                  IgnorePointer(
                    ignoring: !fullyOpen,
                    child: Opacity(
                      opacity: ((t - 0.3) / 0.7).clamp(0.0, 1.0),
                      child: _buildEditForm(),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(double t) {
    Widget image;
    if (_pickedAvatar != null) {
      image = Image.memory(_pickedAvatar!, fit: BoxFit.cover);
    } else if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      image = Image.network(
        _avatarUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _avatarPlaceholder(),
      );
    } else {
      image = _avatarPlaceholder();
    }

    return GestureDetector(
      onTap: _editing && !_saving ? _pickAvatar : null,
      child: SizedBox(
        width: 90,
        height: 90,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ClipOval(child: SizedBox(width: 90, height: 90, child: image)),
            // Badge kamera: tanda foto bisa diganti saat edit.
            Positioned(
              right: -2,
              bottom: -2,
              child: Opacity(
                opacity: t,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _accentGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 3),
                  ),
                  child: const Icon(Iconsax.camera,
                      size: 15, color: AppColors.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarPlaceholder() {
    return Container(
      color: Colors.grey.shade300,
      child: Icon(Icons.person, size: 52, color: Colors.grey.shade100),
    );
  }

  Widget _buildInfo() {
    return Padding(
      key: _infoKey,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Penyeimbang lebar tombol pensil agar nama tetap di tengah.
              const SizedBox(width: 38),
              Flexible(
                child: Text(
                  _username.isEmpty ? 'username' : _username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white),
                ),
              ),
              const SizedBox(width: 8),
              // Tombol edit profil.
              Semantics(
                button: true,
                label: 'Edit profil',
                child: GestureDetector(
                  onTap: _startEdit,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Iconsax.edit_2,
                        size: 15, color: AppColors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _email.isEmpty ? 'nama@gmail.com' : _email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppColors.white.withValues(alpha: 0.75)),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Ketuk foto untuk mengganti',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.white.withValues(alpha: 0.7)),
            ),
          ),
          const SizedBox(height: 18),
          _fieldLabel('Username'),
          _field(_usernameCtrl, hint: 'username', icon: Icons.person_outline),
          const SizedBox(height: 14),
          _fieldLabel('Gmail'),
          _field(_emailCtrl,
              hint: 'nama@gmail.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _fieldLabel('Password Baru'),
          _field(_passwordCtrl,
              hint: 'Kosongkan jika tidak diganti',
              icon: Icons.lock_outline,
              obscure: _obscurePassword,
              onToggleObscure: () =>
                  setState(() => _obscurePassword = !_obscurePassword)),
          const SizedBox(height: 14),
          _fieldLabel('Konfirmasi Password'),
          _field(_confirmCtrl,
              hint: 'Ulangi password baru',
              icon: Icons.lock_outline,
              obscure: _obscureConfirm,
              onToggleObscure: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm)),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : _closeEdit,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    backgroundColor: Colors.red.shade50,
                    side: BorderSide(color: Colors.red.shade400, width: 1.4),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50)),
                  ),
                  child: _buttonText('Cancel'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accentGreen,
                    foregroundColor: AppColors.primary,
                    disabledBackgroundColor: _accentGreen.withValues(alpha: 0.6),
                    elevation: 0,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        )
                      : _buttonText('Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buttonText(String text) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text,
            maxLines: 1,
            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
      );

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: GoogleFonts.poppins(
              fontSize: 13, color: AppColors.white, fontWeight: FontWeight.w500),
        ),
      );

  Widget _field(
    TextEditingController controller, {
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool? obscure,
    VoidCallback? onToggleObscure,
  }) {
    final isPassword = obscure != null;
    return TextField(
      controller: controller,
      obscureText: obscure ?? false,
      keyboardType: keyboardType,
      enabled: !_saving,
      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textGrey),
        filled: true,
        fillColor: AppColors.inputBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        prefixIcon: Icon(icon, color: AppColors.textGrey, size: 20),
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

  Widget _buildMenu() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        children: [
          _buildMenuItem(Icons.location_on_outlined, 'Address'),
          const SizedBox(height: 12),
          _buildMenuItem(Icons.receipt_long_outlined, 'Transaction History'),
          const SizedBox(height: 12),
          _buildMenuItem(Icons.help_outline_rounded, 'FAQ'),
          const SizedBox(height: 12),
          _buildMenuItem(Icons.info_outline_rounded, 'About App'),
          const SizedBox(height: 12),
          _buildMenuItem(Icons.logout_rounded, 'Logout', isDestructive: true),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, {bool isDestructive = false}) {
    final color = isDestructive ? Colors.red.shade600 : AppColors.primary;
    return GestureDetector(
      onTap: () {
        if (label == 'Address') {
          Navigator.push(context, noAnimRoute(const AddressScreen()));
        } else if (label == 'Transaction History') {
          Navigator.push(context, noAnimRoute(const TransactionHistoryScreen()));
        } else if (label == 'FAQ') {
          Navigator.push(context, noAnimRoute(const FaqScreen()));
        } else if (label == 'About App') {
          Navigator.push(context, noAnimRoute(const AboutAppScreen()));
        } else if (label == 'Logout') {
          _handleLogout();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label,
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
            ),
            if (!isDestructive)
              Icon(Icons.arrow_forward_ios_rounded, size: 15, color: AppColors.primary.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}
