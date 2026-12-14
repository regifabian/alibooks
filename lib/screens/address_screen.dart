import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';
import '../constants/app_text.dart';
import '../widgets/app_feedback.dart';
import '../widgets/page_header.dart';
import '../widgets/app_badge.dart';
import '../widgets/app_button.dart';
import '../widgets/bottom_action_bar.dart';
import '../models/address_model.dart';
import '../services/address_service.dart';
import '../utils/nav_utils.dart';
import 'address_form_screen.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  List<AddressModel> _addresses = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await AddressService.getAddresses();
      if (!mounted) return;
      setState(() {
        _addresses = list;
        _error = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat alamat. Tarik ke bawah untuk mencoba lagi.';
        _isLoading = false;
      });
      debugPrint('AddressScreen load gagal: $e');
    }
  }

  void _showSnack(String msg, {AppSnackType type = AppSnackType.success}) =>
      showAppSnack(context, msg, type: type);

  Future<void> _openForm([AddressModel? address]) async {
    final saved = await Navigator.push<bool>(
      context,
      noAnimRoute(AddressFormScreen(
        address: address,
        isFirstAddress: address == null && _addresses.isEmpty,
      )),
    );
    if (saved == true) {
      await _load();
      if (mounted) {
        _showSnack(address == null
            ? 'Alamat berhasil ditambahkan'
            : 'Alamat berhasil diperbarui');
      }
    }
  }

  Future<void> _delete(AddressModel address) async {
    final confirm = await showConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: 'Hapus Alamat',
      message: 'Yakin ingin menghapus alamat "${address.label}"?',
      cancelLabel: 'Batal',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!confirm || !mounted) return;
    try {
      await AddressService.deleteAddress(address.id);
      await _load();
      if (mounted) _showSnack('Alamat dihapus');
    } catch (e) {
      if (mounted) {
        _showSnack('Gagal menghapus alamat', type: AppSnackType.error);
      }
    }
  }

  Future<void> _setDefault(AddressModel address) async {
    try {
      await AddressService.setDefault(address.id);
      await _load();
      if (mounted) _showSnack('Alamat utama diperbarui');
    } catch (e) {
      if (mounted) {
        _showSnack('Gagal mengubah alamat utama', type: AppSnackType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // AppBar
            PageHeader(
              title: 'Address',
              onBack: () => Navigator.pop(context),
            ),

            // Daftar alamat
            Expanded(child: _buildBody()),
          ],
        ),
      ),

      // Tombol Add New Address di bawah
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: 'Add New Address',
          icon: Icons.add,
          onPressed: () => _openForm(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final Widget content;
    if (_error != null || _addresses.isEmpty) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          const Icon(Icons.location_off_outlined,
              size: 64, color: AppColors.textGrey),
          const SizedBox(height: 16),
          Text(
            _error ?? 'Belum ada alamat',
            textAlign: TextAlign.center,
            style: AppText.section(),
          ),
          if (_error == null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Tekan tombol "Add New Address" untuk menambahkan alamat pengiriman.',
                textAlign: TextAlign.center,
                style: AppText.body(AppColors.textGrey),
              ),
            ),
          ],
        ],
      );
    } else {
      content = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: _addresses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _buildAddressCard(_addresses[i]),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _load,
      child: content,
    );
  }

  Widget _buildAddressCard(AddressModel address) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label & badge default
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.primary, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  address.label,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.section(),
                ),
              ),
              if (address.isDefault) ...[
                const SizedBox(width: 10),
                const AppBadge(label: 'Default'),
              ],
            ],
          ),
          const SizedBox(height: 10),
          // Nama & nomor HP
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: address.recipientName,
                  style: AppText.label(),
                ),
                TextSpan(
                  text: '  |  ${address.phone}',
                  style: AppText.body(AppColors.textGrey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Alamat
          Text(
            address.fullAddress,
            style: AppText.body(AppColors.textGrey),
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.border, thickness: 1, height: 1),
          const SizedBox(height: 12),
          // Tombol Edit, Delete, Set Default
          Row(
            children: [
              GestureDetector(
                onTap: () => _openForm(address),
                child: Text(
                  'Edit',
                  style: AppText.label(),
                ),
              ),
              const SizedBox(width: 20),
              GestureDetector(
                onTap: () => _delete(address),
                child: Text(
                  'Delete',
                  style: AppText.label(AppColors.danger),
                ),
              ),
              const Spacer(),
              if (!address.isDefault)
                GestureDetector(
                  onTap: () => _setDefault(address),
                  child: Text(
                    'Set as Default',
                    style: AppText.label(AppColors.primary),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
