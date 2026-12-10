import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(label,
                style: bold
                    ? AppTextStyles.titleMedium
                    : AppTextStyles.bodyMedium),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(value,
              style: bold
                  ? AppTextStyles.titleMedium.copyWith(color: AppColors.primary)
                  : AppTextStyles.labelLarge),
        ],
      ),
    );
  }
}
