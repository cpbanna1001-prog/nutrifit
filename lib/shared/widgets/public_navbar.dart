import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import 'app_logo.dart';

/// Navbar for logged-out pages (Landing). Login / Get Started actions.
class PublicNavbar extends StatelessWidget {
  const PublicNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);

    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ContentContainer(
        child: Row(
          children: [
            const AppLogo(),
            const Spacer(),
            if (isDesktop) ...[
              TextButton(
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.menu),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
                child: Text(
                  'Explore Menu',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.login),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
              ),
              child: Text(
                'Log In',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.signup),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                ),
                child: const Text('Get Started'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
