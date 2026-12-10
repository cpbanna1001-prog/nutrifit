import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../data/app_state.dart';
import '../../models/food_item.dart';
import '../../shared/widgets/add_to_cart_button.dart';
import '../../shared/widgets/app_actions.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/food_card.dart';
import '../../shared/widgets/food_image.dart';
import '../../shared/widgets/nutrition_badge.dart';
import '../../shared/widgets/nutrition_card.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/quantity_selector.dart';
import '../../shared/widgets/rating_widget.dart';
import '../../shared/widgets/responsive_grid.dart';
import '../../shared/widgets/section_header.dart';

class FoodDetailsPage extends StatefulWidget {
  const FoodDetailsPage({super.key});

  @override
  State<FoodDetailsPage> createState() => _FoodDetailsPageState();
}

class _FoodDetailsPageState extends State<FoodDetailsPage> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final food = args is FoodItem ? (state.foodById(args.id)) : null;

        if (food == null) {
          return PageShell(
            route: AppRoutes.foodDetails,
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Meal not found',
              message: 'This meal is no longer available. Please pick another one.',
              actionLabel: 'Browse Menu',
              onAction: () =>
                  Navigator.of(context).pushReplacementNamed(AppRoutes.menu),
            ),
          );
        }

        final isDesktop = Responsive.isDesktop(context);
        final isMobile = Responsive.isMobile(context);
        final reviews = state.reviewsForFood(food.id);
        final avg = state.averageOf(reviews);
        final related = state.foods
            .where((f) => f.mealTime == food.mealTime && f.id != food.id)
            .take(4)
            .toList();

        final image = FoodImage(
          food: food,
          aspectRatio: 4 / 3,
          borderRadius: AppRadius.largeRadius,
        );

        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(food.categoryLabel,
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: AppSpacing.xs),
            Text(food.name,
                style: isMobile
                    ? AppTextStyles.headlineMedium
                    : AppTextStyles.headlineLarge),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                RatingWidget(rating: avg.round(), size: 20),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    reviews.isEmpty
                        ? 'No reviews yet'
                        : '${avg.toStringAsFixed(1)} (${reviews.length} review${reviews.length == 1 ? '' : 's'})',
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(food.priceLabel,
                style: AppTextStyles.headlineMedium
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: AppSpacing.lg),
            Text(food.description, style: AppTextStyles.bodyLarge),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (food.isLowCalorie)
                  const NutritionBadge(
                      icon: Icons.local_fire_department_rounded,
                      label: 'Low Calorie',
                      color: AppColors.accent),
                if (food.isHighProtein)
                  const NutritionBadge(
                      icon: Icons.fitness_center_rounded,
                      label: 'High Protein'),
                if (food.isHealthyChoice)
                  const NutritionBadge(
                      icon: Icons.eco_rounded,
                      label: 'Healthy Choice',
                      color: AppColors.secondary),
                if (food.isPopular)
                  const NutritionBadge(
                      icon: Icons.star_rounded,
                      label: 'Popular',
                      color: AppColors.accent),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            ResponsiveGrid(
              minItemWidth: 150,
              maxColumns: 3,
              spacing: AppSpacing.md,
              children: [
                NutritionCard(
                    icon: Icons.local_fire_department_rounded,
                    label: 'Calories',
                    value: food.calories,
                    unit: 'kcal',
                    color: AppColors.accent),
                NutritionCard(
                    icon: Icons.fitness_center_rounded,
                    label: 'Protein',
                    value: food.protein,
                    unit: 'g'),
                NutritionCard(
                    icon: Icons.grain_rounded,
                    label: 'Carbohydrates',
                    value: food.carbohydrates,
                    unit: 'g',
                    color: AppColors.secondary),
              ],
            ),
            const SizedBox(height: AppSpacing.x3l),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.md,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Quantity', style: AppTextStyles.labelLarge),
                QuantitySelector(
                  quantity: _quantity,
                  onChanged: (q) => setState(() => _quantity = q),
                ),
                Text('Total: ₹${(food.price * _quantity).toStringAsFixed(0)}',
                    style: AppTextStyles.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.md,
              children: [
                AddToCartButton(
                  food: food,
                  fullWidth: false,
                  onAddToCart: () =>
                      addFoodToCart(context, food, quantity: _quantity),
                ),
                AppButton(
                  label: 'BUY NOW',
                  type: AppButtonType.outlined,
                  onPressed: () {
                    state.addToCart(food, quantity: _quantity);
                    Navigator.of(context).pushNamed(AppRoutes.cart);
                  },
                ),
              ],
            ),
          ],
        );

        return PageShell(
          route: AppRoutes.foodDetails,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => Navigator.of(context).canPop()
                    ? Navigator.of(context).pop()
                    : Navigator.of(context).pushReplacementNamed(AppRoutes.menu),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back'),
              ),
              const SizedBox(height: AppSpacing.md),
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: image),
                    const SizedBox(width: AppSpacing.x4l),
                    Expanded(flex: 5, child: info),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    image,
                    const SizedBox(height: AppSpacing.xxl),
                    info,
                  ],
                ),
              if (related.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.x5l),
                SectionHeader(title: 'More ${food.categoryLabel} Meals'),
                const SizedBox(height: AppSpacing.xl),
                ResponsiveGrid(
                  children: [
                    for (final f in related)
                      FoodCard(
                        food: f,
                        onAddToCart: () => addFoodToCart(context, f),
                        onTap: () => Navigator.of(context).pushReplacementNamed(
                            AppRoutes.foodDetails,
                            arguments: f),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
