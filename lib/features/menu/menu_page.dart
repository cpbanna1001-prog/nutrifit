import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/app_state.dart';
import '../../models/food_filter.dart';
import '../../models/food_item.dart';
import '../../shared/widgets/app_actions.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_choice_chip.dart';
import '../../shared/widgets/app_dropdown.dart';
import '../../shared/widgets/app_search_bar.dart';
import '../../shared/widgets/calorie_filter.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/food_card.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/responsive_grid.dart';

enum _MenuSort {
  popular('Most Popular'),
  priceLow('Price: Low to High'),
  caloriesLow('Calories: Low to High'),
  proteinHigh('Protein: High to Low');

  const _MenuSort(this.label);
  final String label;
}

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _searchController = TextEditingController();
  final _itemsSectionKey = GlobalKey();
  FoodFilter _filter = FoodFilter.none;
  _MenuSort _sort = _MenuSort.popular;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  void _clear() {
    _searchController.clear();
    setState(() {
      _filter = FoodFilter.none;
      _sort = _MenuSort.popular;
    });
  }

  List<FoodItem> _visible(List<FoodItem> all) {
    final list = _filter.apply(all);
    switch (_sort) {
      case _MenuSort.popular:
        list.sort((a, b) =>
            (b.isPopular ? 1 : 0).compareTo(a.isPopular ? 1 : 0));
      case _MenuSort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _MenuSort.caloriesLow:
        list.sort((a, b) => a.calories.compareTo(b.calories));
      case _MenuSort.proteinHigh:
        list.sort((a, b) => b.protein.compareTo(a.protein));
    }
    return list;
  }

  Widget _label(String text, {bool first = false}) => Padding(
        padding: EdgeInsets.only(
            top: first ? 0 : AppSpacing.xl, bottom: AppSpacing.sm),
        child: Text(text, style: AppTextStyles.labelLarge),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final foods = _visible(AppState.instance.foods);
        final maxCal = _filter.maxCalories;

        return PageShell(
          route: AppRoutes.menu,
          title: 'Explore Our Menu',
          subtitle: 'Healthy meals with full nutrition details.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSearchBar(
                controller: _searchController,
                onChanged: (v) =>
                    setState(() => _filter = _filter.withQuery(v)),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Meal Time', first: true),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        AppChoiceChip(
                            label: 'All',
                            selected: _filter.mealTime == null,
                            onTap: () {
                              setState(() => _filter = _filter.withMealTime(null));
                              _scrollToItems();
                            }),
                        for (final t in MealTime.values)
                          AppChoiceChip(
                              label: t.label,
                              selected: _filter.mealTime == t,
                              onTap: () {
                                setState(() => _filter = _filter.withMealTime(t));
                                _scrollToItems();
                              }),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Divider(),
                    ),
                    _label('Nutrition Goal', first: true),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        AppChoiceChip(
                            label: 'Any',
                            selected: _filter.goal == null,
                            onTap: () => setState(
                                () => _filter = _filter.withGoal(null))),
                        for (final g in NutritionGoal.values)
                          AppChoiceChip(
                              label: g.label,
                              selected: _filter.goal == g,
                              onTap: () => setState(
                                  () => _filter = _filter.withGoal(g))),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Divider(),
                    ),
                    _label('Calories Range', first: true),
                    CalorieFilter(
                      selected: _filter.calorieRange,
                      onChanged: (r) => setState(
                          () => _filter = _filter.withCalorieRange(r)),
                    ),
                    _label(maxCal == null
                        ? 'Max calories: no limit'
                        : 'Max calories: $maxCal kcal'),
                    Row(
                      children: [
                        Text('100', style: AppTextStyles.bodySmall),
                        Expanded(
                          child: Slider(
                            min: 100,
                            max: 1000,
                            divisions: 18,
                            value: (maxCal ?? 1000).toDouble(),
                            label: maxCal == null ? 'No limit' : '$maxCal kcal',
                            onChanged: (v) => setState(() => _filter =
                                _filter.withMaxCalories(
                                    v >= 1000 ? null : v.round())),
                          ),
                        ),
                        Text('1000+', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              KeyedSubtree(
                key: _itemsSectionKey,
                child: Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                        '${foods.length} meal${foods.length == 1 ? '' : 's'} found',
                        style: AppTextStyles.titleMedium),
                    SizedBox(
                      width: 240,
                      child: AppDropdown<_MenuSort>(
                        value: _sort,
                        items: [
                          for (final s in _MenuSort.values)
                            DropdownMenuItem(value: s, child: Text(s.label)),
                        ],
                        onChanged: (v) =>
                            setState(() => _sort = v ?? _MenuSort.popular),
                      ),
                    ),
                    if (_filter.isActive)
                      TextButton.icon(
                        onPressed: _clear,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Clear filters'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (foods.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No meals match your filters',
                  message: 'Try a different meal time, goal or calorie range.',
                  actionLabel: 'Clear Filters',
                  onAction: _clear,
                )
              else
                ResponsiveGrid(
                  children: [
                    for (final food in foods)
                      FoodCard(
                        food: food,
                        onAddToCart: () => addFoodToCart(context, food),
                        onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.foodDetails,
                            arguments: food),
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
