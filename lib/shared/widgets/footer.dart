import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import 'app_logo.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.deepForest,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x4l),
      child: ContentContainer(
        child: Column(
          children: [
            const AppLogo(onDark: true),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppConstants.tagline,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.softSage),
            ),
            const SizedBox(height: AppSpacing.xl),
            const Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                _FooterLink(label: 'Explore Menu', route: AppRoutes.menu),
                _FooterLink(label: 'Nutrition Tracker', route: AppRoutes.nutrition),
                _FooterLink(label: 'My Orders', route: AppRoutes.orders),
                _FooterLink(label: 'Profile', route: AppRoutes.profile),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Divider(color: AppColors.white.withValues(alpha: 0.1)),
            const SizedBox(height: AppSpacing.md),
            Text(
              '© ${DateTime.now().year} NutriFit. Eat Smart. Live Healthy.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.softSage.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.route});

  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.of(context).pushNamed(route),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.white.withValues(alpha: 0.85),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
      child: Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.white.withValues(alpha: 0.85))),
    );
  }
}
