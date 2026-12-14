import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_gradients.dart';
import '../constants/app_text.dart';
import 'circle_icon_button.dart';

/// Pemilih jumlah buku.
class QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleIconButton(
          icon: Icons.remove,
          tooltip: 'Kurangi jumlah',
          size: 32,
          iconSize: 16,
          background: AppColors.mint,
          foreground: AppColors.forest,
          shadow: false,
          onTap: onDecrease,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 20),
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppText.section(),
          ),
        ),
        CircleIconButton(
          icon: Icons.add,
          tooltip: 'Tambah jumlah',
          size: 32,
          iconSize: 16,
          gradient: AppGradients.brandSubtle,
          foreground: AppColors.white,
          shadow: false,
          onTap: onIncrease,
        ),
      ],
    );
  }
}
