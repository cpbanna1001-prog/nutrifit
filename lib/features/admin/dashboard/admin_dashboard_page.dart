import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/app_state.dart';
import '../../../models/order.dart';
import '../../../shared/widgets/responsive_grid.dart';
import '../../../shared/widgets/section_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../widgets/admin_data_table.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/stat_card.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final recent = state.orders.take(6).toList();
        final top = state.topSellingFoods();
        final total = state.orders.length;

        final recentTable = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text('Recent Orders',
                        style: AppTextStyles.titleMedium)),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed(AppRoutes.adminOrders),
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AdminDataTable(
              columns: const [
                DataColumn(label: Text('Order ID')),
                DataColumn(label: Text('Customer')),
                DataColumn(label: Text('Amount')),
                DataColumn(label: Text('Status')),
              ],
              rows: [
                for (final o in recent)
                  DataRow(cells: [
                    DataCell(Text(o.orderId,
                        style: AppTextStyles.labelMedium)),
                    DataCell(Text(o.customerName)),
                    DataCell(Text(Formatters.currency(o.total))),
                    DataCell(StatusChip(status: o.status)),
                  ]),
              ],
            ),
          ],
        );

        final side = Column(
          children: [
            SectionCard(
              title: 'Orders by Status',
              icon: Icons.pie_chart_outline_rounded,
              child: Column(
                children: [
                  for (final s in OrderStatus.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(s.label, style: AppTextStyles.bodyMedium),
                              Text('${state.orderCountFor(s)}',
                                  style: AppTextStyles.labelMedium),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          LinearProgressIndicator(
                            value: total == 0
                                ? 0
                                : state.orderCountFor(s) / total,
                            minHeight: 8,
                            color: AppColors.primary,
                            backgroundColor: AppColors.lightGreen,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionCard(
              title: 'Top Selling Meals',
              icon: Icons.emoji_events_outlined,
              child: top.isEmpty
                  ? Text('No sales yet.', style: AppTextStyles.bodyMedium)
                  : Column(
                      children: [
                        for (var i = 0; i < top.length; i++)
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: AppColors.lightGreen,
                                  child: Text('${i + 1}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.primary)),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                    child: Text(top[i].key,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodyLarge)),
                                Text('${top[i].value} sold',
                                    style: AppTextStyles.labelMedium),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        );

        return AdminScaffold(
          currentRoute: AppRoutes.admin,
          title: 'Dashboard',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ResponsiveGrid(
                minItemWidth: 220,
                maxColumns: 4,
                children: [
                  StatCard(
                      icon: Icons.people_alt_rounded,
                      label: 'Total Users',
                      value: '${state.customers.length}'),
                  StatCard(
                      icon: Icons.receipt_long_rounded,
                      label: 'Total Orders',
                      value: '$total',
                      color: AppColors.secondary),
                  StatCard(
                      icon: Icons.today_rounded,
                      label: "Today's Orders",
                      value: '${state.todaysOrderCount}',
                      color: AppColors.accent),
                  StatCard(
                      icon: Icons.restaurant_menu_rounded,
                      label: 'Menu Items',
                      value: '${state.foods.length}'),
                  StatCard(
                      icon: Icons.pending_actions_rounded,
                      label: 'Active Orders',
                      value: '${state.activeOrderCount}',
                      color: AppColors.accent),
                  StatCard(
                      icon: Icons.payments_rounded,
                      label: 'Revenue (completed)',
                      value: Formatters.currency(state.revenue),
                      color: AppColors.success),
                  StatCard(
                      icon: Icons.star_rounded,
                      label: 'Average Rating',
                      value: state.reviews.isEmpty
                          ? '–'
                          : state.averageOverall.toStringAsFixed(1),
                      color: AppColors.accent),
                  StatCard(
                      icon: Icons.rate_review_rounded,
                      label: 'Reviews',
                      value: '${state.reviews.length}',
                      color: AppColors.secondary),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              if (Responsive.isDesktop(context))
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: recentTable),
                    const SizedBox(width: AppSpacing.xxl),
                    Expanded(flex: 2, child: side),
                  ],
                )
              else
                Column(
                  children: [
                    recentTable,
                    const SizedBox(height: AppSpacing.xxl),
                    side,
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
