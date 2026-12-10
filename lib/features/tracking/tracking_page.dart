import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_state.dart';
import '../../models/order.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_dropdown.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/order_status_stepper.dart';
import '../../shared/widgets/order_status_popup.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/summary_row.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  String? _selectedId;
  bool _initialised = false;

  String _eta(OrderStatus s) => switch (s) {
        OrderStatus.placed => 'Estimated delivery: 35–45 min',
        OrderStatus.packed => 'Estimated delivery: 20–30 min',
        OrderStatus.outForDelivery => 'Arriving in about 10 min',
        OrderStatus.completed => 'Delivered',
      };

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    if (!_initialised) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) _selectedId = args;
      _initialised = true;
    }

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final orders = state.currentUserOrders;

        if (orders.isEmpty) {
          return PageShell(
            route: AppRoutes.tracking,
            title: 'Track Order',
            child: EmptyState(
              icon: Icons.local_shipping_outlined,
              title: 'No orders to track',
              message: 'Place an order and you can follow it here.',
              actionLabel: 'Explore Menu',
              onAction: () =>
                  Navigator.of(context).pushReplacementNamed(AppRoutes.menu),
            ),
          );
        }

        final selected = orders.firstWhere(
          (o) => o.orderId == _selectedId,
          orElse: () => orders.firstWhere((o) => !o.status.isFinished,
              orElse: () => orders.first),
        );
        final review = state.reviewForOrder(selected.orderId);

        return PageShell(
          route: AppRoutes.tracking,
          title: 'Track Order',
          subtitle: 'Follow your meal from kitchen to doorstep.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (orders.length > 1) ...[
                SizedBox(
                  width: 320,
                  child: AppDropdown<String>(
                    label: 'Select order',
                    value: selected.orderId,
                    items: [
                      for (final o in orders)
                        DropdownMenuItem(
                          value: o.orderId,
                          child: Text(
                              '${o.orderId} · ${o.status.label}',
                              overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _selectedId = v),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(selected.orderId,
                            style: AppTextStyles.headlineMedium),
                        StatusChip(status: selected.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(Formatters.dateTime(selected.createdAt),
                        style: AppTextStyles.bodySmall),
                    const SizedBox(height: AppSpacing.x3l),
                    OrderStatusStepper(status: selected.status),
                    const SizedBox(height: AppSpacing.x3l),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        borderRadius: AppRadius.fieldRadius,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded,
                              color: AppColors.primary),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(_eta(selected.status),
                                style: AppTextStyles.labelLarge
                                    .copyWith(color: AppColors.primary)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.softSage.withValues(alpha: 0.5),
                        borderRadius: AppRadius.fieldRadius,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.notifications_active_outlined,
                                  size: 18, color: AppColors.primary),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'Order Status Pop-up Notifications',
                                style: AppTextStyles.labelMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Tap below to preview the pop-up notification for this order:',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              FilledButton.tonalIcon(
                                onPressed: () {
                                  OrderNotificationService.instance.showStatusPopup(
                                    context: context,
                                    order: selected,
                                    status: OrderStatus.outForDelivery,
                                  );
                                },
                                icon: const Icon(Icons.delivery_dining_rounded, size: 16),
                                label: const Text('Out for Delivery Pop-up'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.paleSage,
                                  foregroundColor: AppColors.primary,
                                  textStyle: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () {
                                  OrderNotificationService.instance.showStatusPopup(
                                    context: context,
                                    order: selected,
                                    status: OrderStatus.completed,
                                  );
                                },
                                icon: const Icon(Icons.check_circle_rounded, size: 16),
                                label: const Text('Delivered Pop-up'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.lightGreen,
                                  foregroundColor: AppColors.success,
                                  textStyle: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Details', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.lg),
                    for (final item in selected.items)
                      SummaryRow(
                          label: '${item.food.name} × ${item.quantity}',
                          value: Formatters.currency(item.lineTotal)),
                    const Divider(height: AppSpacing.xxl),
                    SummaryRow(
                        label: 'Delivery',
                        value: Formatters.currency(selected.deliveryCharge)),
                    SummaryRow(
                        label: 'Total',
                        value: Formatters.currency(selected.total),
                        bold: true),
                    const Divider(height: AppSpacing.xxl),
                    Text('Delivering to', style: AppTextStyles.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                        '${selected.customerName} · ${selected.phone}\n${selected.address}',
                        style: AppTextStyles.bodyMedium),
                    const SizedBox(height: AppSpacing.md),
                    Text('Payment: ${selected.paymentMethod}',
                        style: AppTextStyles.bodyMedium),
                    if (selected.instructions.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: AppRadius.fieldRadius,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.restaurant_menu_rounded,
                                size: 18, color: AppColors.primary),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Cooking Instructions',
                                      style: AppTextStyles.labelMedium),
                                  const SizedBox(height: 2),
                                  Text(selected.instructions,
                                      style: AppTextStyles.bodyMedium),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected.status.isFinished && review == null) ...[
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Rate This Order',
                  icon: Icons.star_outline_rounded,
                  type: AppButtonType.accent,
                  onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.reviews,
                      arguments: selected.orderId),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
