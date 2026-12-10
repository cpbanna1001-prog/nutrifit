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
import '../../shared/widgets/app_choice_chip.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/order_status_popup.dart';
import '../../shared/widgets/app_actions.dart';

enum _OrderFilter { all, active, completed }

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  _OrderFilter _filter = _OrderFilter.all;

  String _label(_OrderFilter f) => switch (f) {
        _OrderFilter.all => 'All',
        _OrderFilter.active => 'Active',
        _OrderFilter.completed => 'Completed',
      };

  void _reorder(Order order) {
    final state = AppState.instance;
    var added = 0;
    for (final item in order.items) {
      final food = state.foodById(item.food.id);
      if (food != null) {
        state.addToCart(food, quantity: item.quantity);
        added++;
      }
    }
    if (added == 0) {
      showAppSnackBar(context, 'These meals are no longer available.',
          isError: true);
      return;
    }
    final navigator = Navigator.of(context);
    showAppSnackBar(context, 'Items added to your cart',
        actionLabel: 'View Cart',
        onAction: () => navigator.pushNamed(AppRoutes.cart));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final all = state.currentUserOrders;
        final orders = all.where((o) {
          switch (_filter) {
            case _OrderFilter.all:
              return true;
            case _OrderFilter.active:
              return !o.status.isFinished;
            case _OrderFilter.completed:
              return o.status.isFinished;
          }
        }).toList();

        return PageShell(
          route: AppRoutes.orders,
          title: 'My Orders',
          subtitle: 'Track, review and reorder your meals.',
          child: all.isEmpty
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders yet',
                  message: 'Your orders will appear here once you place one.',
                  actionLabel: 'Explore Menu',
                  onAction: () => Navigator.of(context)
                      .pushReplacementNamed(AppRoutes.menu),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final f in _OrderFilter.values)
                          AppChoiceChip(
                            label: _label(f),
                            selected: _filter == f,
                            onTap: () => setState(() => _filter = f),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (orders.isEmpty)
                      Text('No orders in this category.',
                          style: AppTextStyles.bodyMedium)
                    else
                      for (final order in orders) ...[
                        _OrderCard(order: order, onReorder: () => _reorder(order)),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                  ],
                ),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onReorder});

  final Order order;
  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final review = state.reviewForOrder(order.orderId);
    final canReview = order.status.isFinished && review == null;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(order.orderId, style: AppTextStyles.titleMedium),
              StatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(Formatters.dateTime(order.createdAt),
              style: AppTextStyles.bodySmall),
          const Divider(height: AppSpacing.xxl),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      child: Text('${item.food.name} × ${item.quantity}',
                          style: AppTextStyles.bodyLarge)),
                  Text(Formatters.currency(item.lineTotal),
                      style: AppTextStyles.labelMedium),
                ],
              ),
            ),
          if (order.instructions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: AppRadius.fieldRadius,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.restaurant_menu_rounded,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Instructions: ${order.instructions}',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total (incl. delivery)', style: AppTextStyles.bodyMedium),
              Text(Formatters.currency(order.total),
                  style: AppTextStyles.titleMedium
                      .copyWith(color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppButton(
                label: 'Track Order',
                icon: Icons.local_shipping_outlined,
                onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.tracking,
                    arguments: order.orderId),
              ),
              OutlinedButton.icon(
                onPressed: () => OrderNotificationService.instance
                    .showStatusPopup(
                  context: context,
                  order: order,
                  status: order.status,
                ),
                icon: const Icon(Icons.notifications_active_outlined, size: 16),
                label: const Text('Status Pop-up'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
              ),
              if (canReview)
                AppButton(
                  label: 'Rate Order',
                  icon: Icons.star_outline_rounded,
                  type: AppButtonType.accent,
                  onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.reviews,
                      arguments: order.orderId),
                ),
              if (review != null)
                Text('Reviewed · ${review.overall}★',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.primary)),
              AppButton(
                label: 'Reorder',
                icon: Icons.replay_rounded,
                type: AppButtonType.outlined,
                onPressed: onReorder,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
