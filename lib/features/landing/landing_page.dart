import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../data/app_state.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/food_card.dart';
import '../../shared/widgets/footer.dart';
import '../../shared/widgets/public_navbar.dart';
import '../../shared/widgets/responsive_grid.dart';
import '../../shared/widgets/section_header.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PublicNavbar(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _Hero(),
                    _CategoryStrip(),
                    _Benefits(),
                    _HowItWorks(),
                    _PopularFoods(),
                    _CallToAction(),
                    Footer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

EdgeInsets _sectionPadding(BuildContext context) => EdgeInsets.symmetric(
    vertical: Responsive.value(context,
        mobile: AppSpacing.x3l, desktop: AppSpacing.x5l));

// ---------------------------------------------------------------- Hero
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: AppRadius.buttonRadius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.eco_rounded,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text('Healthy food · Nutrition · Ordering',
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.primary)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Eat Smart.\nLive Healthy.',
            style: isDesktop
                ? AppTextStyles.displayLarge
                : AppTextStyles.headlineLarge),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Discover healthy meals, understand your nutrition, and order food that fits your lifestyle.',
          style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.x3l),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            AppButton(
              label: 'Explore Menu',
              icon: Icons.restaurant_menu_rounded,
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.menu),
            ),
            AppButton(
              label: 'Get Started',
              type: AppButtonType.outlined,
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.signup),
            ),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: _sectionPadding(context),
      child: ContentContainer(
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: text),
                  const SizedBox(width: AppSpacing.x5l),
                  const Expanded(flex: 5, child: _HeroVisual()),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  text,
                  const SizedBox(height: AppSpacing.x3l),
                  const _HeroVisual(),
                ],
              ),
      ),
    );
  }
}

/// Hero visual featuring a high-quality fresh gourmet nutrition bowl image
/// surrounded by key nutrition highlight chips.
class _HeroVisual extends StatelessWidget {
  const _HeroVisual();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.15,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.lightGreen,
          borderRadius: AppRadius.largeRadius,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final circle = constraints.maxWidth * 0.62;
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: circle,
                  height: circle,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        blurRadius: 36,
                        spreadRadius: 2,
                      ),
                    ],
                    border: Border.all(
                      color: AppColors.white,
                      width: 4,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/hero_bowl.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.primary,
                        child: Icon(Icons.rice_bowl_rounded,
                            color: AppColors.white, size: circle * 0.5),
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  top: AppSpacing.xxl,
                  left: AppSpacing.xxl,
                  child: _FloatingChip(
                      icon: Icons.local_fire_department_rounded,
                      label: '450 kcal',
                      color: AppColors.accent),
                ),
                const Positioned(
                  bottom: AppSpacing.x3l,
                  right: AppSpacing.xl,
                  child: _FloatingChip(
                      icon: Icons.fitness_center_rounded,
                      label: 'Protein 35g',
                      color: AppColors.primary),
                ),
                const Positioned(
                  top: AppSpacing.x4l,
                  right: AppSpacing.lg,
                  child: _FloatingChip(
                      icon: Icons.eco_rounded,
                      label: 'Fresh & Healthy',
                      color: AppColors.secondary),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip(
      {required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.fieldRadius,
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }
}

// -------------------------------------------------------- Meal Categories
class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.paleSage,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x3l),
      child: ContentContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Browse by Meal Time',
                        style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Tailored nutrition for every time of day',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed(AppRoutes.menu),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: const Text('View All'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            ResponsiveGrid(
              minItemWidth: 200,
              children: [
                for (final meal in [
                  ('Breakfast', '🍳', 'Morning energy', Icons.wb_sunny_outlined),
                  ('Lunch', '🥗', 'Midday fuel', Icons.restaurant_outlined),
                  ('Snacks', '🥪', 'Clean bites', Icons.energy_savings_leaf_outlined),
                  ('Dinner', '🍲', 'Light & wholesome', Icons.nightlight_outlined),
                ])
                  AppCard(
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.menu),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.softSage,
                            borderRadius: AppRadius.fieldRadius,
                          ),
                          alignment: Alignment.center,
                          child: Text(meal.$2, style: const TextStyle(fontSize: 24)),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(meal.$1, style: AppTextStyles.labelLarge),
                              Text(meal.$3, style: AppTextStyles.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Benefits
class _Benefit {
  const _Benefit(this.icon, this.title, this.text);
  final IconData icon;
  final String title;
  final String text;
}

// ---------------------------------------------------------- How It Works
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: _sectionPadding(context),
      child: ContentContainer(
        child: Column(
          children: [
            const SectionHeader(
              title: 'How NutriFit Works',
              subtitle: 'From craving to calorie-counted nutrition in three simple steps.',
            ),
            const SizedBox(height: AppSpacing.xxl),
            ResponsiveGrid(
              minItemWidth: 260,
              children: [
                for (final step in [
                  (
                    '01',
                    'Choose Your Meal',
                    'Explore transparent calorie, protein, and carb counts for every single dish.',
                    Icons.touch_app_outlined
                  ),
                  (
                    '02',
                    'Chef Prepared',
                    'Prepared fresh with healthy cooking oils, lean proteins, and organic greens.',
                    Icons.outdoor_grill_outlined
                  ),
                  (
                    '03',
                    'Track & Flourish',
                    'Enjoy doorstep delivery and track your daily nutrition goals automatically.',
                    Icons.trending_up_rounded
                  ),
                ])
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.softSage,
                                borderRadius: AppRadius.pillRadius,
                              ),
                              child: Text(
                                'STEP ${step.$1}',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Icon(step.$4, color: AppColors.secondary, size: 24),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(step.$2, style: AppTextStyles.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(step.$3, style: AppTextStyles.bodyMedium),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits();

  static const List<_Benefit> _items = [
    _Benefit(Icons.local_fire_department_rounded, 'Calorie-Based Choices',
        'Filter meals by calorie range and find food that fits your goal.'),
    _Benefit(Icons.fitness_center_rounded, 'Protein & Carbs Info',
        'See protein and carbohydrates for every meal before you order.'),
    _Benefit(Icons.delivery_dining_rounded, 'Easy Ordering',
        'Add to cart, check out and track your order in a few taps.'),
    _Benefit(Icons.monitor_heart_rounded, 'Nutrition Dashboard',
        'Follow your daily calories and nutrients in one clean place.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _sectionPadding(context),
      child: ContentContainer(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Why NutriFit?',
                subtitle: 'Healthy eating made simple, from menu to doorstep.',
              ),
              const SizedBox(height: AppSpacing.xxl),
              ResponsiveGrid(
                minItemWidth: 240,
                children: [
                  for (final item in _items)
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen,
                              borderRadius: AppRadius.fieldRadius,
                            ),
                            child: Icon(item.icon, color: AppColors.primary),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(item.title, style: AppTextStyles.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Text(item.text, style: AppTextStyles.bodyMedium),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------- Popular foods
class _PopularFoods extends StatelessWidget {
  const _PopularFoods();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final popular =
            AppState.instance.foods.where((f) => f.isPopular).take(4).toList();

        return Container(
          width: double.infinity,
          color: AppColors.white,
          padding: _sectionPadding(context),
          child: ContentContainer(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Popular Healthy Meals',
                    subtitle: 'Favourites with great taste and great nutrition.',
                    trailing: TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.menu),
                      child: Text('View menu',
                          style: AppTextStyles.labelMedium
                              .copyWith(color: AppColors.primary)),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ResponsiveGrid(
                    children: [
                      for (final food in popular)
                        FoodCard(
                          food: food,
                          onAddToCart: () {
                            // Not logged in yet on the public landing page.
                            Navigator.of(context).pushNamed(AppRoutes.login);
                          },
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.foodDetails, arguments: food),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------ Call to action
class _CallToAction extends StatelessWidget {
  const _CallToAction();

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Padding(
      padding: _sectionPadding(context),
      child: ContentContainer(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? AppSpacing.xxl : AppSpacing.x5l),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: AppRadius.largeRadius,
          ),
          child: Column(
            children: [
              Text('Ready to eat smarter?',
                  textAlign: TextAlign.center,
                  style: (isMobile
                          ? AppTextStyles.titleLarge
                          : AppTextStyles.headlineMedium)
                      .copyWith(color: AppColors.white)),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Create your free account and start your healthy journey today.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge
                    .copyWith(color: AppColors.lightGreen),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: 'Create Free Account',
                type: AppButtonType.accent,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.signup),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
