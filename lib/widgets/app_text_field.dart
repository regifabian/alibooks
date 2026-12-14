import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_text.dart';
import 'circle_icon_button.dart';

/// Input teks tanpa garis tepi.
class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final TextInputType? keyboardType;

  /// true = isi disembunyikan, dengan tombol mata untuk menampilkannya.
  final bool isPassword;
  final bool enabled;

  /// true = latar putih, untuk dipakai di luar card putih.
  final bool onDark;
  final double radius;

  /// false = menu salin/tempel, pemeriksa ejaan, dan kaca pembesar dimatikan.
  final bool textTools;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.keyboardType,
    this.isPassword = false,
    this.enabled = true,
    this.onDark = false,
    this.radius = AppRadius.inner,
    this.textTools = true,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
    this.onChanged,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  static Widget _noContextMenu(BuildContext _, EditableTextState __) =>
      const SizedBox.shrink();

  static Widget _contextMenu(BuildContext _, EditableTextState state) =>
      AdaptiveTextSelectionToolbar.editableText(editableTextState: state);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscure,
      keyboardType: widget.keyboardType,
      enabled: widget.enabled,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      validator: widget.validator,
      onChanged: widget.onChanged,
      style: AppText.bodyLarge(),
      contextMenuBuilder: widget.textTools ? _contextMenu : _noContextMenu,
      spellCheckConfiguration:
          widget.textTools ? null : const SpellCheckConfiguration.disabled(),
      magnifierConfiguration:
          widget.textTools ? null : TextMagnifierConfiguration.disabled,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AppText.bodyLarge(AppColors.textGrey),
        errorStyle: AppText.small(AppColors.danger),
        filled: true,
        fillColor: widget.onDark ? AppColors.white : AppColors.inputBackground,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.radius),
          borderSide: BorderSide.none,
        ),
        prefixIcon: widget.icon == null
            ? null
            : Icon(widget.icon, color: AppColors.textGrey, size: 20),
        suffixIcon: widget.isPassword
            ? CircleIconButton(
                tooltip:
                    _obscure ? 'Tampilkan password' : 'Sembunyikan password',
                icon: _obscure ? Icons.visibility_off : Icons.visibility,
                size: 36,
                iconSize: 20,
                background: Colors.transparent,
                foreground: AppColors.textGrey,
                shadow: false,
                onTap: () => setState(() => _obscure = !_obscure),
              )
            : null,
      ),
    );
  }
}
