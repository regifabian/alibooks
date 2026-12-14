import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_text.dart';

/// Baris label dan nilai, mis. ringkasan biaya. [bold] untuk baris total.
class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const SummaryRow(
      {super.key, required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label,
              style: bold ? AppText.label() : AppText.body(AppColors.textGrey)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                style: bold ? AppText.section() : AppText.label()),
          ),
        ],
      ),
    );
  }
}
