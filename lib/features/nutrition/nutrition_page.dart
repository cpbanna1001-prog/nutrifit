import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_state.dart';
import '../../shared/widgets/app_actions.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_dropdown.dart';
import '../../shared/widgets/nutrition_card.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/quantity_selector.dart';
import '../../shared/widgets/responsive_grid.dart';
import '../../shared/widgets/section_card.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  String? _logFoodId;
  int _logQuantity = 1;

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final user = state.currentUser!;
        final goal = user.dailyCalorieGoal;
        final proteinGoal = (goal * 0.25 / 4).round();
        final carbGoal = (goal * 0.5 / 4).round();
        final totals = state.todayTotals;
        final today = state.todayRecords;
        final week = state.weeklyCalories();
        final foods = state.foods;
        final logId = foods.any((f) => f.id == _logFoodId)
            ? _logFoodId
            : (foods.isEmpty ? null : foods.first.id);
        final remaining = goal - totals.calories;
        final over = remaining < 0;

        return PageShell(
          route: AppRoutes.nutrition,
          title: 'My Nutrition',
          subtitle: '${Formatters.date(DateTime.now())} · Goal: ${user.goal.label}',
          trailing: TextButton.icon(
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.profile),
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Edit goal'),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Today's Calories", style: AppTextStyles.bodyMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text.rich(TextSpan(children: [
                      TextSpan(
                          text: '${totals.calories}',
                          style: AppTextStyles.headlineLarge.copyWith(
                              color: over
                                  ? AppColors.error
                                  : AppColors.primary)),
                      TextSpan(
                          text: ' / $goal kcal',
                          style: AppTextStyles.titleMedium
                              .copyWith(color: AppColors.textSecondary)),
                    ])),
                    const SizedBox(height: AppSpacing.lg),
                    LinearProgressIndicator(
                      value: (totals.calories / goal).clamp(0.0, 1.0).toDouble(),
                      minHeight: 12,
                      color: over ? AppColors.error : AppColors.primary,
                      backgroundColor: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      over
                          ? '${-remaining} kcal over your daily goal'
                          : '$remaining kcal remaining today',
                      style: AppTextStyles.bodyMedium.copyWith(
                          color: over ? AppColors.error : AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                minItemWidth: 220,
                maxColumns: 3,
                children: [
                  NutritionCard(
                    icon: Icons.fitness_center_rounded,
                    label: 'Protein',
                    value: totals.protein,
                    unit: 'g',
                    goal: proteinGoal,
                  ),
                  NutritionCard(
                    icon: Icons.grain_rounded,
                    label: 'Carbohydrates',
                    value: totals.carbohydrates,
                    unit: 'g',
                    color: AppColors.secondary,
                    goal: carbGoal,
                  ),
                  NutritionCard(
                    icon: Icons.local_fire_department_rounded,
                    label: 'Calories',
                    value: totals.calories,
                    unit: 'kcal',
                    color: AppColors.accent,
                    goal: goal,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                  'Protein and carb targets are simple suggestions (25% and 50% of your calorie goal).',
                  style: AppTextStyles.bodySmall),
              const SizedBox(height: AppSpacing.x3l),
              SectionCard(
                title: 'Last 7 Days',
                icon: Icons.bar_chart_rounded,
                child: _WeeklyChart(data: week, goal: goal),
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                minItemWidth: 420,
                maxColumns: 2,
                children: [
                  SectionCard(
                    title: "Today's Nutrition Records",
                    icon: Icons.list_alt_rounded,
                    child: today.isEmpty
                        ? Text('No meals recorded today.',
                            style: AppTextStyles.bodyMedium)
                        : Column(
                            children: [
                              for (final r in today)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(r.foodName,
                                      style: AppTextStyles.labelLarge),
                                  subtitle: Text(
                                      '${r.mealTime.label} · ${r.calories} kcal · P ${r.protein}g · C ${r.carbohydrates}g\n${r.source}',
                                      style: AppTextStyles.bodySmall),
                                  isThreeLine: true,
                                  trailing: r.isRemovable
                                      ? IconButton(
                                          tooltip: 'Remove',
                                          icon: const Icon(
                                              Icons.delete_outline_rounded),
                                          color: AppColors.error,
                                          onPressed: () =>
                                              state.removeRecord(r.id),
                                        )
                                      : null,
                                ),
                            ],
                          ),
                  ),
                  SectionCard(
                    title: 'Log a Meal',
                    icon: Icons.add_circle_outline_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'Ate something outside NutriFit? Add a menu meal to today\'s record.',
                            style: AppTextStyles.bodyMedium),
                        const SizedBox(height: AppSpacing.lg),
                        AppDropdown<String>(
                          label: 'Meal',
                          value: logId,
                          items: [
                            for (final f in foods)
                              DropdownMenuItem(
                                value: f.id,
                                child: Text('${f.name} · ${f.calories} kcal',
                                    overflow: TextOverflow.ellipsis),
                              ),
                          ],
                          onChanged: (v) => setState(() => _logFoodId = v),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.lg,
                          runSpacing: AppSpacing.md,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('Servings', style: AppTextStyles.labelLarge),
                            QuantitySelector(
                              quantity: _logQuantity,
                              max: 10,
                              onChanged: (q) =>
                                  setState(() => _logQuantity = q),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppButton(
                          label: 'ADD TO TODAY',
                          icon: Icons.add_rounded,
                          onPressed: logId == null
                              ? null
                              : () {
                                  final food = state.foodById(logId);
                                  if (food == null) return;
                                  state.logMeal(food, quantity: _logQuantity);
                                  setState(() => _logQuantity = 1);
                                  showAppSnackBar(context,
                                      '${food.name} added to today\'s nutrition');
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.data, required this.goal});

  final List<MapEntry<DateTime, int>> data;
  final int goal;

  static const double _maxBarHeight = 140;

  @override
  Widget build(BuildContext context) {
    final maxValue = math
        .max(goal, data.fold<int>(0, (m, e) => math.max(m, e.value)))
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < data.length; i++)
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${data[i].value}', style: AppTextStyles.bodySmall),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        height: math.max(
                            4.0, _maxBarHeight * data[i].value / maxValue),
                        decoration: BoxDecoration(
                          color: data[i].value > goal
                              ? AppColors.accent
                              : AppColors.primary,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(AppRadius.badge)),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        i == data.length - 1
                            ? 'Today'
                            : Formatters.weekday(data[i].key),
                        style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: i == data.length - 1
                                ? FontWeight.w600
                                : FontWeight.w400),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Daily goal: $goal kcal · bars above your goal are shown in amber',
            style: AppTextStyles.bodySmall),
      ],
    );
  }
}
