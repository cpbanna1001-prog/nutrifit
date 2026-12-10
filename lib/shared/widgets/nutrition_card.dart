import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_card.dart';

/// Shows one nutrition value (calories, protein, carbs) with an optional
/// progress bar towards a goal.
class NutritionCard extends StatelessWidget {
  const NutritionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    this.color = AppColors.primary,
    this.goal,
  });

  final IconData icon;
  final String label;
  final int value;
  final String unit;
  final Color color;
  final int? goal;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: AppRadius.badgeRadius,
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: '$value', style: AppTextStyles.headlineMedium),
              TextSpan(text: ' $unit', style: AppTextStyles.bodyMedium),
            ]),
          ),
          if (goal != null && goal! > 0) ...[
            const SizedBox(height: AppSpacing.md),
            LinearProgressIndicator(
              value: (value / goal!).clamp(0.0, 1.0).toDouble(),
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('of $goal $unit', style: AppTextStyles.bodySmall),
          ],
        ],
      ),
    );
  }
}
