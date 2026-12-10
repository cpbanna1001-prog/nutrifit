import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/food_item.dart';
import 'app_choice_chip.dart';

/// Calorie range chips. Tap a selected chip again to clear it.
class CalorieFilter extends StatelessWidget {
  const CalorieFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final CalorieRange? selected;
  final ValueChanged<CalorieRange?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final range in CalorieRange.values)
          AppChoiceChip(
            label: range.label,
            selected: selected == range,
            onTap: () => onChanged(selected == range ? null : range),
          ),
      ],
    );
  }
}
