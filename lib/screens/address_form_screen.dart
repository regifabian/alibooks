import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../models/address_model.dart';
import '../services/address_service.dart';
import '../widgets/page_header.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/choice_pill.dart';
import '../widgets/pressable.dart';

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
      showAppSnack(
        context,
        'Gagal menyimpan alamat. Periksa koneksi lalu coba lagi.',
        type: AppSnackType.error,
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
            PageHeader(
              title: _isEdit ? 'Edit Address' : 'Add New Address',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen,
                      AppSpacing.sm, AppSpacing.screen, AppSpacing.xxl),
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
                          const SizedBox(height: AppSpacing.md),
                          _field(_customLabel, 'Nama label (mis. Kos, Rumah Ortu)'),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _card(
                      title: 'Kontak Penerima',
                      children: [
                        _field(_name, 'Nama penerima'),
                        const SizedBox(height: AppSpacing.md),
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
                    const SizedBox(height: AppSpacing.md),
                    _card(
                      title: 'Detail Alamat',
                      children: [
                        _field(_street, 'Nama jalan & nomor (mis. Jl. Pahlawan No. 11)'),
                        const SizedBox(height: AppSpacing.md),
                        _field(_village, 'Desa / Kelurahan'),
                        const SizedBox(height: AppSpacing.md),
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
                            const SizedBox(width: AppSpacing.md),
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
                        const SizedBox(height: AppSpacing.md),
                        _field(_district, 'Kecamatan'),
                        const SizedBox(height: AppSpacing.md),
                        _field(_regency, 'Kabupaten / Kota'),
                        const SizedBox(height: AppSpacing.md),
                        _field(_province, 'Provinsi'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.card, vertical: AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.isFirstAddress
                                  ? 'Alamat pertama otomatis jadi alamat utama (Default)'
                                  : 'Jadikan alamat utama (Default)',
                              style: AppText.body(),
                            ),
                          ),
                          Pressable.passive(
                            enabled: !widget.isFirstAddress,
                            builder: (_, __) => Switch(
                              value: _isDefault,
                              activeThumbColor: AppColors.white,
                              activeTrackColor: AppColors.primary,
                              // Alamat pertama selalu jadi default.
                              onChanged: widget.isFirstAddress
                                  ? null
                                  : (v) => setState(() => _isDefault = v),
                            ),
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
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: 'Save Address',
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ),
    );
  }

  Widget _card({required String title, required List<Widget> children}) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.bodyStrong(),
          ),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }

  Widget _labelChip(String option) => ChoicePill(
        label: option,
        selected: _label == option,
        onCard: true,
        onTap: () => setState(() => _label = option),
      );

  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
  }) {
    return AppTextField(
      controller: controller,
      hint: hint,
      keyboardType: keyboard,
      inputFormatters: formatters,
      textCapitalization: keyboard == null
          ? TextCapitalization.words
          : TextCapitalization.none,
      validator: validator ??
          (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
    );
  }
}
