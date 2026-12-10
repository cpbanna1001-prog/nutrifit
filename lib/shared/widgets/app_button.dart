import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

enum AppButtonType { filled, outlined, accent }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.filled,
    this.icon,
    this.fullWidth = false,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final IconData? icon;
  final bool fullWidth;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isOutlined = type == AppButtonType.outlined;
    final bg = type == AppButtonType.accent ? AppColors.accent : AppColors.primary;
    final fg = type == AppButtonType.accent
        ? AppColors.textPrimary
        : AppColors.white;

    final content = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
                strokeWidth: 2.4, color: isOutlined ? AppColors.primary : fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLarge.copyWith(
                        color: isOutlined ? AppColors.primary : fg)),
              ),
            ],
          );

    final shape = RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius);
    const padding =
        EdgeInsets.symmetric(horizontal: AppSpacing.x3l, vertical: AppSpacing.lg);
    final effectiveOnPressed = isLoading ? null : onPressed;

    final Widget button = isOutlined
        ? OutlinedButton(
            onPressed: effectiveOnPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              padding: padding,
              shape: shape,
            ),
            child: content,
          )
        : FilledButton(
            onPressed: effectiveOnPressed,
            style: FilledButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              elevation: 0,
              padding: padding,
              shape: shape,
            ),
            child: content,
          );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
