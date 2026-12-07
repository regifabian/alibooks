import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../utils/nav_utils.dart';
import '../models/address_model.dart';
import '../services/address_service.dart';

/// Form tambah / edit alamat. Pop dengan `true` kalau berhasil disimpan.
class AddressFormScreen extends StatefulWidget {
  /// null = tambah alamat baru.
  final AddressModel? address;

  /// true = user belum punya alamat sama sekali. Alamat ini otomatis
  /// menjadi alamat utama (Default) dan pilihannya tidak bisa dimatikan.
  final bool isFirstAddress;

  const AddressFormScreen({
    super.key,
    this.address,
    this.isFirstAddress = false,
  });

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  static const _labelOptions = ['Home', 'Office', 'Other'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _customLabel;
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _street;
  late final TextEditingController _village;
  late final TextEditingController _rt;
  late final TextEditingController _rw;
  late final TextEditingController _district;
  late final TextEditingController _regency;
  late final TextEditingController _province;

  String _label = 'Home';
  bool _isDefault = false;
  bool _isSaving = false;

  bool get _isEdit => widget.address != null;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    final existingLabel = a?.label ?? 'Home';
    final isPreset = existingLabel == 'Home' || existingLabel == 'Office';
    _label = isPreset ? existingLabel : 'Other';
    _customLabel = TextEditingController(text: isPreset ? '' : existingLabel);
    _name = TextEditingController(text: a?.recipientName ?? '');
    _phone = TextEditingController(text: a?.phone ?? '');
    _street = TextEditingController(text: a?.street ?? '');
    _village = TextEditingController(text: a?.village ?? '');
    _rt = TextEditingController(text: a?.rt ?? '');
    _rw = TextEditingController(text: a?.rw ?? '');
    _district = TextEditingController(text: a?.district ?? '');
    _regency = TextEditingController(text: a?.regency ?? '');
    _province = TextEditingController(text: a?.province ?? '');
    _isDefault = widget.isFirstAddress || (a?.isDefault ?? false);
  }

  @override
  void dispose() {
    for (final c in [
      _customLabel, _name, _phone, _street, _village,
      _rt, _rw, _district, _regency, _province,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Rapikan RT/RW jadi 2 digit (3 → 03).
  String _pad(String v) {
    final t = v.trim();
    return t.length == 1 ? '0$t' : t;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final label = _label == 'Other' ? _customLabel.text.trim() : _label;
    final address = AddressModel(
      id: widget.address?.id ?? '',
      label: label,
      recipientName: _name.text.trim(),
      phone: _phone.text.trim(),
      street: _street.text.trim(),
      village: _village.text.trim(),
      rt: _pad(_rt.text),
      rw: _pad(_rw.text),
      district: _district.text.trim(),
      regency: _regency.text.trim(),
      province: _province.text.trim(),
      isDefault: _isDefault,
    );

    setState(() => _isSaving = true);
    try {
      if (_isEdit) {
        await AddressService.updateAddress(address);
      } else {
        await AddressService.addAddress(address);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Simpan alamat gagal: $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan alamat. Periksa koneksi lalu coba lagi.',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // AppBar (sama seperti halaman Address)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            size: 16, color: AppColors.primary),
                      ),
                    ),
                  ),
                  Text(
                    _isEdit ? 'Edit Address' : 'Add New Address',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    _card(
                      title: 'Label Alamat',
                      children: [
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final opt in _labelOptions) _labelChip(opt),
                          ],
                        ),
                        if (_label == 'Other') ...[
                          const SizedBox(height: 12),
                          _field(_customLabel, 'Nama label (mis. Kos, Rumah Ortu)'),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    _card(
                      title: 'Kontak Penerima',
                      children: [
                        _field(_name, 'Nama penerima'),
                        const SizedBox(height: 12),
                        _field(
                          _phone,
                          'Nomor handphone',
                          keyboard: TextInputType.phone,
                          formatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) {
                            final t = v?.trim() ?? '';
                            if (t.isEmpty) return 'Wajib diisi';
                            if (t.length < 10 || t.length > 14) {
                              return 'Nomor HP 10–14 digit';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _card(
                      title: 'Detail Alamat',
                      children: [
                        _field(_street, 'Nama jalan & nomor (mis. Jl. Pahlawan No. 11)'),
                        const SizedBox(height: 12),
                        _field(_village, 'Desa / Kelurahan'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _field(_rt, 'RT',
                                  keyboard: TextInputType.number,
                                  formatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(3),
                                  ]),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _field(_rw, 'RW',
                                  keyboard: TextInputType.number,
                                  formatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(3),
                                  ]),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _field(_district, 'Kecamatan'),
                        const SizedBox(height: 12),
                        _field(_regency, 'Kabupaten / Kota'),
                        const SizedBox(height: 12),
                        _field(_province, 'Provinsi'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      decoration: _cardDecoration(),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.isFirstAddress
                                  ? 'Alamat pertama otomatis jadi alamat utama (Default)'
                                  : 'Jadikan alamat utama (Default)',
                              style: GoogleFonts.poppins(
                                  fontSize: 13, color: AppColors.textDark),
                            ),
                          ),
                          Switch(
                            value: _isDefault,
                            activeThumbColor: AppColors.white,
                            activeTrackColor: AppColors.primary,
                            // Alamat pertama selalu jadi default.
                            onChanged: widget.isFirstAddress
                                ? null
                                : (v) => setState(() => _isDefault = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
            20, 14, 20, bottomBarPadding(context, min: 32)),
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.white),
                  )
                : Text(
                    'Save Address',
                    style: GoogleFonts.poppins(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      );

  Widget _card({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _labelChip(String option) {
    final selected = _label == option;
    return GestureDetector(
      onTap: () => setState(() => _label = option),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          option,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      inputFormatters: formatters,
      textCapitalization: keyboard == null
          ? TextCapitalization.words
          : TextCapitalization.none,
      style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textDark),
      validator: validator ??
          (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textGrey),
        filled: true,
        fillColor: AppColors.background.withValues(alpha: 0.5),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorStyle: GoogleFonts.poppins(fontSize: 11),
      ),
    );
  }
}
