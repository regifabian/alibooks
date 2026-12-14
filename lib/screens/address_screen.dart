import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text.dart';
import '../widgets/app_feedback.dart';
import '../widgets/page_header.dart';
import '../widgets/app_badge.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/icon_bubble.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/pressable.dart';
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
        padding: const EdgeInsets.symmetric(vertical: 80),
        children: [
          EmptyState(
            icon: Icons.location_off_outlined,
            title: _error ?? 'Belum ada alamat',
            message: _error == null
                ? 'Tekan tombol "Add New Address" untuk menambahkan alamat pengiriman.'
                : null,
          ),
        ],
      );
    } else {
      content = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm,
            AppSpacing.screen, AppSpacing.lg),
        itemCount: _addresses.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label & badge default
          Row(
            children: [
              const IconBubble(icon: Icons.location_on_outlined),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  address.label,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.section(),
                ),
              ),
              if (address.isDefault) ...[
                const SizedBox(width: AppSpacing.sm),
                const AppBadge(label: 'Default'),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Nama & nomor HP
          Text.rich(
            TextSpan(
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
          const SizedBox(height: AppSpacing.xs),
          // Alamat
          Text(
            address.fullAddress,
            style: AppText.body(AppColors.textGrey),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Tombol Edit, Delete, Set Default. Turun baris kalau tidak muat.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppButton(
                      label: 'Edit',
                      variant: AppButtonVariant.secondary,
                      compact: true,
                      expand: false,
                      onPressed: () => _openForm(address),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppButton(
                      label: 'Delete',
                      variant: AppButtonVariant.dangerSoft,
                      compact: true,
                      expand: false,
                      onPressed: () => _delete(address),
                    ),
                  ],
                ),
                if (!address.isDefault)
                  Pressable.link(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _setDefault(address),
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Text(
                        'Set as Default',
                        style: AppText.label(AppColors.leafText),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
