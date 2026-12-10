import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/app_state.dart';
import '../../../models/order.dart';
import '../../../shared/widgets/app_actions.dart';
import '../../../shared/widgets/app_choice_chip.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/summary_row.dart';
import '../widgets/admin_data_table.dart';
import '../widgets/admin_scaffold.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  final _searchController = TextEditingController();
  String _query = '';
  OrderStatus? _status;

  static const List<OrderStatus> _actions = [
    OrderStatus.packed,
    OrderStatus.outForDelivery,
    OrderStatus.completed,
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDetails(Order o) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        title: Row(
          children: [
            Expanded(child: Text(o.orderId, style: AppTextStyles.titleLarge)),
            StatusChip(status: o.status),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Formatters.dateTime(o.createdAt),
                    style: AppTextStyles.bodySmall),
                const SizedBox(height: AppSpacing.md),
                Text('${o.customerName} · ${o.phone}',
                    style: AppTextStyles.labelLarge),
                Text(o.address, style: AppTextStyles.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                Text('Payment: ${o.paymentMethod}',
                    style: AppTextStyles.bodyMedium),
                if (o.instructions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: AppRadius.fieldRadius,
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.restaurant_menu_rounded,
                            size: 18, color: Colors.amber.shade900),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kitchen / Cooking Instructions',
                                  style: AppTextStyles.labelMedium
                                      .copyWith(color: Colors.amber.shade900)),
                              const SizedBox(height: 2),
                              Text(o.instructions,
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(color: Colors.brown.shade900)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Divider(height: AppSpacing.xxl),
                for (final i in o.items)
                  SummaryRow(
                      label: '${i.food.name} × ${i.quantity}',
                      value: Formatters.currency(i.lineTotal)),
                const Divider(height: AppSpacing.xxl),
                SummaryRow(
                    label: 'Delivery',
                    value: Formatters.currency(o.deliveryCharge)),
                SummaryRow(
                    label: 'Total',
                    value: Formatters.currency(o.total),
                    bold: true),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final q = _query.trim().toLowerCase();
        final orders = state.orders.where((o) {
          if (_status != null && o.status != _status) return false;
          return q.isEmpty ||
              o.orderId.toLowerCase().contains(q) ||
              o.customerName.toLowerCase().contains(q);
        }).toList();

        return AdminScaffold(
          currentRoute: AppRoutes.adminOrders,
          title: 'Order Management',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSearchBar(
                controller: _searchController,
                hint: 'Search by order ID or customer...',
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  AppChoiceChip(
                      label: 'All (${state.orders.length})',
                      selected: _status == null,
                      onTap: () => setState(() => _status = null)),
                  for (final s in OrderStatus.values)
                    AppChoiceChip(
                        label: '${s.label} (${state.orderCountFor(s)})',
                        selected: _status == s,
                        onTap: () => setState(() => _status = s)),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              if (orders.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders found',
                  message: 'Orders placed by customers will appear here.',
                )
              else
                AdminDataTable(
                  columns: const [
                    DataColumn(label: Text('Order ID')),
                    DataColumn(label: Text('Customer')),
                    DataColumn(label: Text('Items')),
                    DataColumn(label: Text('Amount'), numeric: true),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Action')),
                  ],
                  rows: [
                    for (final o in orders)
                      DataRow(
                        onSelectChanged: (_) => _showDetails(o),
                        cells: [
                          DataCell(Text(o.orderId,
                              style: AppTextStyles.labelMedium)),
                          DataCell(Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(o.customerName),
                              if (o.instructions.isNotEmpty)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.restaurant_menu_rounded,
                                        size: 13, color: AppColors.primary),
                                    const SizedBox(width: 2),
                                    Text('Note',
                                        style: AppTextStyles.bodySmall.copyWith(
                                            color: AppColors.primary,
                                            fontSize: 11)),
                                  ],
                                ),
                            ],
                          )),
                          DataCell(ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 240),
                            child: Text(o.itemsSummary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                          )),
                          DataCell(Text(Formatters.currency(o.total))),
                          DataCell(StatusChip(status: o.status)),
                          DataCell(
                            PopupMenuButton<OrderStatus>(
                              tooltip: 'Update status',
                              onSelected: (s) {
                                state.setOrderStatus(o.orderId, s);
                                showAppSnackBar(
                                    context, '${o.orderId} marked as ${s.label}');
                              },
                              itemBuilder: (_) => [
                                for (final s in _actions)
                                  PopupMenuItem(
                                    value: s,
                                    enabled: o.status != s,
                                    child: Text(s.label),
                                  ),
                              ],
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: AppSpacing.sm),
                                decoration: BoxDecoration(
                                  borderRadius: AppRadius.fieldRadius,
                                  border: Border.all(color: AppColors.primary),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Update',
                                        style: AppTextStyles.labelMedium
                                            .copyWith(color: AppColors.primary)),
                                    const Icon(Icons.arrow_drop_down_rounded,
                                        color: AppColors.primary),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.md),
              Text('Tap a row to see order details. Changes show instantly in the customer\'s Order Tracking.',
                  style: AppTextStyles.bodySmall),
            ],
          ),
        );
      },
    );
  }
}
