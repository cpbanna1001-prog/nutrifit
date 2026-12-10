import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_state.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/summary_row.dart';

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final state = AppState.instance;
    final orders = state.currentUserOrders;
    final order = args is String
        ? state.orderById(args)
        : (orders.isEmpty ? null : orders.first);

    return PageShell(
      route: AppRoutes.orderSuccess,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.x3l),
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.success.withValues(alpha: 0.28),
                        blurRadius: 28,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.check_rounded,
                      size: 52, color: AppColors.white),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Order Placed Successfully!',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineMedium),
                const SizedBox(height: AppSpacing.md),
                if (order != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl, vertical: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: AppRadius.fieldRadius,
                    ),
                    child: Text('Order ID: ${order.orderId}',
                        style: AppTextStyles.titleMedium
                            .copyWith(color: AppColors.primary)),
                  ),
                const SizedBox(height: AppSpacing.lg),
                Text('Your healthy meal is being prepared.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyLarge),
                if (order != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),
                  SummaryRow(
                      label: 'Items', value: '${order.itemCount}'),
                  SummaryRow(
                      label: 'Payment', value: order.paymentMethod),
                  SummaryRow(
                      label: 'Total',
                      value: Formatters.currency(order.total),
                      bold: true),
                  const SummaryRow(
                      label: 'Estimated delivery', value: '30–40 min'),
                ],
                const SizedBox(height: AppSpacing.x3l),
                Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.md,
                  alignment: WrapAlignment.center,
                  children: [
                    AppButton(
                      label: 'TRACK ORDER',
                      icon: Icons.local_shipping_outlined,
                      onPressed: () => Navigator.of(context).pushReplacementNamed(
                          AppRoutes.tracking,
                          arguments: order?.orderId),
                    ),
                    AppButton(
                      label: 'CONTINUE SHOPPING',
                      type: AppButtonType.outlined,
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.menu),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
