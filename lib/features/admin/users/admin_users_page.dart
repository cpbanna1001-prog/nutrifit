import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/app_state.dart';
import '../../../shared/widgets/empty_state.dart';
import '../widgets/admin_data_table.dart';
import '../widgets/admin_scaffold.dart';

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final users = state.customers;

        return AdminScaffold(
          currentRoute: AppRoutes.adminUsers,
          title: 'Users',
          child: users.isEmpty
              ? const EmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No users yet',
                  message: 'Customers who sign up will appear here.',
                )
              : AdminDataTable(
                  columns: const [
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Email')),
                    DataColumn(label: Text('Joined')),
                    DataColumn(label: Text('Orders'), numeric: true),
                    DataColumn(label: Text('Total Spent'), numeric: true),
                    DataColumn(label: Text('Goal')),
                  ],
                  rows: [
                    for (final u in users)
                      DataRow(cells: [
                        DataCell(Text(u.name, style: AppTextStyles.labelMedium)),
                        DataCell(Text(u.email)),
                        DataCell(Text(Formatters.date(u.joinedAt))),
                        DataCell(Text('${state.ordersOfUser(u.id)}')),
                        DataCell(
                            Text(Formatters.currency(state.spentByUser(u.id)))),
                        DataCell(Text(u.goal.label)),
                      ]),
                  ],
                ),
        );
      },
    );
  }
}
