import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/app_state.dart';
import '../../../models/food_item.dart';
import '../../../shared/widgets/app_actions.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_choice_chip.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/food_image.dart';
import '../widgets/admin_data_table.dart';
import '../widgets/admin_scaffold.dart';
import 'food_form_dialog.dart';

class AdminMenuPage extends StatefulWidget {
  const AdminMenuPage({super.key});

  @override
  State<AdminMenuPage> createState() => _AdminMenuPageState();
}

class _AdminMenuPageState extends State<AdminMenuPage> {
  final _searchController = TextEditingController();
  String _query = '';
  MealTime? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({FoodItem? existing}) async {
    final result = await showDialog<FoodItem>(
      context: context,
      builder: (_) => FoodFormDialog(existing: existing),
    );
    if (result == null || !mounted) return;
    if (existing == null) {
      await AppState.instance.addFood(result);
      if (!mounted) return;
      showAppSnackBar(context, '${result.name} added to the menu');
    } else {
      await AppState.instance.updateFood(result);
      if (!mounted) return;
      showAppSnackBar(context, '${result.name} updated');
    }
  }

  Future<void> _delete(FoodItem food) async {
    final ok = await confirmDialog(context,
        title: 'Delete ${food.name}?',
        message:
            'This removes the meal from the menu and from any customer carts.',
        confirmLabel: 'Delete');
    if (!mounted || !ok) return;
    await AppState.instance.deleteFood(food.id);
    if (!mounted) return;
    showAppSnackBar(context, '${food.name} deleted');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final q = _query.trim().toLowerCase();
        final foods = state.foods.where((f) {
          if (_category != null && f.mealTime != _category) return false;
          return q.isEmpty || f.name.toLowerCase().contains(q);
        }).toList();

        return AdminScaffold(
          currentRoute: AppRoutes.adminMenu,
          title: 'Menu Management',
          actions: [
            AppButton(
              label: 'Add Food',
              icon: Icons.add_rounded,
              onPressed: () => _openForm(),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSearchBar(
                controller: _searchController,
                hint: 'Search menu items...',
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  AppChoiceChip(
                      label: 'All (${state.foods.length})',
                      selected: _category == null,
                      onTap: () => setState(() => _category = null)),
                  for (final t in MealTime.values)
                    AppChoiceChip(
                        label: t.label,
                        selected: _category == t,
                        onTap: () => setState(() => _category = t)),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              if (foods.isEmpty)
                EmptyState(
                  icon: Icons.restaurant_menu_outlined,
                  title: 'No menu items found',
                  message: 'Try another search or add a new food item.',
                  actionLabel: 'Add Food',
                  onAction: () => _openForm(),
                )
              else
                AdminDataTable(
                  columns: const [
                    DataColumn(label: Text('Image')),
                    DataColumn(label: Text('Food Name')),
                    DataColumn(label: Text('Category')),
                    DataColumn(label: Text('Price'), numeric: true),
                    DataColumn(label: Text('Calories'), numeric: true),
                    DataColumn(label: Text('Protein'), numeric: true),
                    DataColumn(label: Text('Carbs'), numeric: true),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: [
                    for (final f in foods)
                      DataRow(cells: [
                        DataCell(SizedBox(
                          width: 48,
                          child: FoodImage(
                            food: f,
                            aspectRatio: 1,
                            borderRadius: AppRadius.badgeRadius,
                          ),
                        )),
                        DataCell(ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 200),
                          child: Text(f.name,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMedium),
                        )),
                        DataCell(Text(f.categoryLabel)),
                        DataCell(Text(Formatters.currency(f.price))),
                        DataCell(Text('${f.calories} kcal')),
                        DataCell(Text('${f.protein} g')),
                        DataCell(Text('${f.carbohydrates} g')),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit',
                              icon: const Icon(Icons.edit_outlined),
                              color: AppColors.primary,
                              onPressed: () => _openForm(existing: f),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete_outline_rounded),
                              color: AppColors.error,
                              onPressed: () => _delete(f),
                            ),
                          ],
                        )),
                      ]),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
