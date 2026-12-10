import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/order.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.placed => AppColors.accent,
      OrderStatus.packed => AppColors.secondary,
      OrderStatus.outForDelivery => AppColors.primary,
      OrderStatus.completed => AppColors.success,
    };
    final textColor = switch (status) {
      OrderStatus.placed || OrderStatus.packed => AppColors.textPrimary,
      _ => color,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: AppRadius.badgeRadius,
      ),
      child: Text(status.label,
          style: AppTextStyles.labelMedium.copyWith(color: textColor)),
    );
  }
}
