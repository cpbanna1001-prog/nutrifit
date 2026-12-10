import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/order.dart';

enum _StepState { done, current, upcoming }

/// Order timeline. Horizontal on wide screens, vertical on narrow screens.
class OrderStatusStepper extends StatelessWidget {
  const OrderStatusStepper({super.key, required this.status});

  final OrderStatus status;

  static IconData _icon(OrderStatus s) => switch (s) {
        OrderStatus.placed => Icons.receipt_long_rounded,
        OrderStatus.packed => Icons.inventory_2_rounded,
        OrderStatus.outForDelivery => Icons.delivery_dining_rounded,
        OrderStatus.completed => Icons.check_circle_rounded,
      };

  _StepState _stateOf(int index) {
    if (status.isFinished || index < status.index) return _StepState.done;
    if (index == status.index) return _StepState.current;
    return _StepState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= 600 ? _horizontal() : _vertical(),
    );
  }

  Widget _horizontal() {
    const steps = OrderStatus.values;
    final cur = status.index;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: _Line(
                            visible: i > 0,
                            active: status.isFinished || i <= cur)),
                    _Dot(icon: _icon(steps[i]), state: _stateOf(i)),
                    Expanded(
                        child: _Line(
                            visible: i < steps.length - 1,
                            active: status.isFinished || i < cur)),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  steps[i].label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelMedium.copyWith(
                      color: _stateOf(i) == _StepState.upcoming
                          ? AppColors.textSecondary
                          : AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Text(steps[i].description,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _vertical() {
    const steps = OrderStatus.values;
    final cur = status.index;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    _Dot(icon: _icon(steps[i]), state: _stateOf(i)),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 3,
                          color: (status.isFinished || i < cur)
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        bottom: i < steps.length - 1 ? AppSpacing.xl : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].label,
                          style: AppTextStyles.labelLarge.copyWith(
                              color: _stateOf(i) == _StepState.upcoming
                                  ? AppColors.textSecondary
                                  : AppColors.primary),
                        ),
                        Text(steps[i].description,
                            style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.visible, required this.active});

  final bool visible;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      color: !visible
          ? Colors.transparent
          : (active ? AppColors.primary : AppColors.border),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.icon, required this.state});

  final IconData icon;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final filled = state != _StepState.upcoming;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.primary : AppColors.white,
        border: Border.all(
            color: filled ? AppColors.primary : AppColors.border, width: 2),
        boxShadow: state == _StepState.current
            ? [
                BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 0,
                    spreadRadius: 5),
              ]
            : null,
      ),
      child: Icon(
        state == _StepState.done ? Icons.check_rounded : icon,
        size: 20,
        color: filled ? AppColors.white : AppColors.textSecondary,
      ),
    );
  }
}
