import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.onRemove,
    this.min = 1,
    this.max = AppConstants.maxQuantity,
  });

  final int quantity;
  final ValueChanged<int> onChanged;
  final VoidCallback? onRemove;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final showRemove = onRemove != null && quantity <= min;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.fieldRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(showRemove
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded),
            color: showRemove ? AppColors.error : AppColors.primary,
            tooltip: showRemove ? 'Remove from cart' : 'Decrease',
            visualDensity: VisualDensity.compact,
            onPressed: showRemove
                ? onRemove
                : (quantity > min ? () => onChanged(quantity - 1) : null),
          ),
          SizedBox(
            width: 32,
            child: Text('$quantity',
                textAlign: TextAlign.center, style: AppTextStyles.labelLarge),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            color: AppColors.primary,
            tooltip: 'Increase',
            visualDensity: VisualDensity.compact,
            onPressed: quantity < max ? () => onChanged(quantity + 1) : null,
          ),
        ],
      ),
    );
  }
}
