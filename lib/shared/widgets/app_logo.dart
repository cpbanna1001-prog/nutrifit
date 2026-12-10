import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 36,
    this.showText = true,
    this.onDark = false,
  });

  final double size;
  final bool showText;

  /// Use true when the logo sits on a green/dark background.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final iconBg = onDark ? AppColors.white : AppColors.primary;
    final iconFg = onDark ? AppColors.primary : AppColors.white;
    final textColor = onDark ? AppColors.white : AppColors.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(size * 0.32),
            boxShadow: onDark
                ? null
                : [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.16),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Icon(Icons.eco_rounded, color: iconFg, size: size * 0.58),
        ),
        if (showText) ...[
          const SizedBox(width: AppSpacing.sm),
          RichText(
            text: TextSpan(
              style: AppTextStyles.titleLarge.copyWith(
                fontSize: size * 0.62,
                fontWeight: FontWeight.w700,
                color: textColor,
                letterSpacing: -0.4,
              ),
              children: [
                const TextSpan(text: 'Nutri'),
                TextSpan(
                  text: 'Fit',
                  style: TextStyle(
                    color: onDark ? AppColors.accent : AppColors.secondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
