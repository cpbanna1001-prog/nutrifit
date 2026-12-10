import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../data/app_state.dart';
import '../../models/food_filter.dart';
import '../../models/food_item.dart';
import '../../shared/widgets/app_actions.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_search_bar.dart';
import '../../shared/widgets/calorie_filter.dart';
import '../../shared/widgets/category_card.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/food_card.dart';
import '../../shared/widgets/page_scaffold.dart';
import '../../shared/widgets/responsive_grid.dart';
import '../../shared/widgets/section_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  final _itemsSectionKey = GlobalKey();
  FoodFilter _filter = FoodFilter.none;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning!';
    if (hour < 17) return 'Good Afternoon!';
    return 'Good Evening!';
  }

  void _scrollToItems() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = _itemsSectionKey.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
          alignment: 0.0,
        );
      }
    });
  }

  void _toggleMealTime(MealTime value) {
    setState(() => _filter =
        _filter.withMealTime(_filter.mealTime == value ? null : value));
    _scrollToItems();
  }

  void _toggleGoal(NutritionGoal value) {
    setState(() =>
        _filter = _filter.withGoal(_filter.goal == value ? null : value));
    _scrollToItems();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() => _filter = FoodFilter.none);
  }

  void _openDetails(FoodItem food) =>
      Navigator.of(context).pushNamed(AppRoutes.foodDetails, arguments: food);

  Widget _foodGrid(List<FoodItem> foods) => ResponsiveGrid(
        children: [
          for (final food in foods)
            FoodCard(
              food: food,
              onAddToCart: () => addFoodToCart(context, food),
              onTap: () => _openDetails(food),
            ),
        ],
      );

  Widget _groupLabel(String text) => Padding(
        padding:
            const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.md),
        child: Text(text, style: AppTextStyles.titleMedium),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final showPopular = !_filter.isActive;
        final results = showPopular
            ? state.foods.where((f) => f.isPopular).toList()
            : _filter.apply(state.foods);

        final recommended = (state.foods
              .where((f) => f.calories <= 500)
              .toList()
          ..sort((a, b) => b.protein.compareTo(a.protein)))
            .take(4)
            .toList();

        return PageScaffold(
          currentRoute: AppRoutes.home,
          child: ContentContainer(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xxl),
                  _WelcomeBanner(
                      greeting: _greeting,
                      name: state.currentUser?.firstName ?? ''),
                  const SizedBox(height: AppSpacing.xl),
                  const _ActiveOrderBanner(),
                  const _TodayNutritionSummary(),
                  const SizedBox(height: AppSpacing.xxl),
                  AppSearchBar(
                    controller: _searchController,
                    onChanged: (v) =>
                        setState(() => _filter = _filter.withQuery(v)),
                  ),
                  const SizedBox(height: AppSpacing.x3l),

                  // ---- Explore Menu ----
                  const SectionHeader(
                    title: 'Explore Menu',
                    subtitle:
                        'Pick a meal time, a goal and a calorie range. They work together.',
                  ),
                  _groupLabel('Meal Time'),
                  ResponsiveGrid(
                    minItemWidth: 150,
                    maxColumns: 4,
                    spacing: AppSpacing.md,
                    children: [
                      for (final t in MealTime.values)
                        CategoryCard(
                          emoji: t.emoji,
                          label: t.label,
                          subtitle: t.subtitle,
                          selected: _filter.mealTime == t,
                          onTap: () => _toggleMealTime(t),
                        ),
                    ],
                  ),
                  _groupLabel('Nutrition Goal'),
                  ResponsiveGrid(
                    minItemWidth: 150,
                    maxColumns: 3,
                    spacing: AppSpacing.md,
                    children: [
                      for (final g in NutritionGoal.values)
                        CategoryCard(
                          emoji: g.emoji,
                          label: g.label,
                          subtitle: g.subtitle,
                          selected: _filter.goal == g,
                          onTap: () => _toggleGoal(g),
                        ),
                    ],
                  ),
                  _groupLabel('Calorie Range'),
                  CalorieFilter(
                    selected: _filter.calorieRange,
                    onChanged: (range) {
                      setState(() => _filter = _filter.withCalorieRange(range));
                      _scrollToItems();
                    },
                  ),
                  const SizedBox(height: AppSpacing.x4l),

                  // ---- Results ----
                  KeyedSubtree(
                    key: _itemsSectionKey,
                    child: SectionHeader(
                      title: showPopular ? 'Popular Healthy Meals' : 'Matching Meals',
                      subtitle: showPopular
                          ? 'Loved by NutriFit customers.'
                          : '${results.length} meal${results.length == 1 ? '' : 's'} found',
                      trailing: showPopular
                          ? null
                          : TextButton.icon(
                              onPressed: _clearFilters,
                              icon: const Icon(Icons.close_rounded, size: 18),
                              label: Text('Clear',
                                  style: AppTextStyles.labelMedium
                                      .copyWith(color: AppColors.primary)),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (results.isEmpty)
                    EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No meals match these filters',
                      message: 'Try a different calorie range or goal.',
                      actionLabel: 'Clear Filters',
                      onAction: _clearFilters,
                    )
                  else
                    _foodGrid(results),
                  const SizedBox(height: AppSpacing.x4l),

                  // ---- Recommended ----
                  const SectionHeader(
                    title: 'Recommended Meals',
                    subtitle: 'High-protein meals under 500 kcal.',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _foodGrid(recommended),
                  const SizedBox(height: AppSpacing.x4l),

                  // ---- Nutrition highlight ----
                  const _NutritionHighlight(),
                  const SizedBox(height: AppSpacing.x5l),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.greeting, required this.name});

  final String greeting;
  final String name;

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return ClipRRect(
      borderRadius: AppRadius.largeRadius,
      child: Container(
        width: double.infinity,
        color: AppColors.primary,
        padding: EdgeInsets.all(isMobile ? AppSpacing.xxl : AppSpacing.x4l),
        child: Stack(
          children: [
            Positioned(
              right: -AppSpacing.x3l,
              bottom: -AppSpacing.x3l,
              child: Icon(Icons.eco_rounded,
                  size: 180, color: AppColors.white.withValues(alpha: 0.12)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name.isEmpty ? greeting : '$greeting $name',
                    style: (isMobile
                            ? AppTextStyles.titleLarge
                            : AppTextStyles.headlineMedium)
                        .copyWith(color: AppColors.white)),
                const SizedBox(height: AppSpacing.sm),
                Text(AppConstants.tagline,
                    style: (isMobile
                            ? AppTextStyles.titleMedium
                            : AppTextStyles.titleLarge)
                        .copyWith(color: AppColors.accent)),
                const SizedBox(height: AppSpacing.sm),
                Text('Find healthy meals that fit your lifestyle.',
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: AppColors.lightGreen)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionHighlight extends StatelessWidget {
  const _NutritionHighlight();

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Know what you eat',
            style: isMobile
                ? AppTextStyles.titleLarge
                : AppTextStyles.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Track your daily calories, protein and carbohydrates and see how each meal fits your goal.',
          style: AppTextStyles.bodyMedium,
        ),
      ],
    );

    final button = AppButton(
      label: 'Open Nutrition',
      icon: Icons.monitor_heart_rounded,
      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.nutrition),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? AppSpacing.xxl : AppSpacing.x4l),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: AppRadius.largeRadius,
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                text,
                const SizedBox(height: AppSpacing.xl),
                button,
              ],
            )
          : Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: AppSpacing.x3l),
                button,
              ],
            ),
    );
  }
}

class _ActiveOrderBanner extends StatelessWidget {
  const _ActiveOrderBanner();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final activeOrder = AppState.instance.currentUserOrders
            .where((o) => !o.status.isFinished)
            .firstOrNull;

        if (activeOrder == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.paleSage,
              borderRadius: AppRadius.cardRadius,
              border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delivery_dining_rounded,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Active Order',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '#${activeOrder.orderId}',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Status: ${activeOrder.status.label}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.tracking,
                    arguments: activeOrder,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonRadius,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                  child: const Text('Track Order'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodayNutritionSummary extends StatelessWidget {
  const _TodayNutritionSummary();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final user = state.currentUser;
        if (user == null) return const SizedBox.shrink();

        final totals = state.todayTotals;
        final target = user.dailyCalorieGoal > 0 ? user.dailyCalorieGoal : 2000;
        final progress = (totals.calories / target).clamp(0.0, 1.0);

        return AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's Nutrition",
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Target: $target kcal · ${user.goal.label}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.nutrition),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('View Log'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: AppColors.paleSage,
                  color: progress >= 1.0 ? AppColors.accent : AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  _MacroPill(
                    icon: Icons.local_fire_department_rounded,
                    label: 'Calories',
                    value: '${totals.calories} / $target kcal',
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _MacroPill(
                    icon: Icons.fitness_center_rounded,
                    label: 'Protein',
                    value: '${totals.protein}g',
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _MacroPill(
                    icon: Icons.grain_rounded,
                    label: 'Carbs',
                    value: '${totals.carbohydrates}g',
                    color: AppColors.secondary,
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

class _MacroPill extends StatelessWidget {
  const _MacroPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.paleSage,
          borderRadius: AppRadius.fieldRadius,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: AppTextStyles.labelSmall.copyWith(fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTextStyles.labelMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
