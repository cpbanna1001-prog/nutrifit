import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../data/app_state.dart';
import '../../../models/food_item.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_dropdown.dart';
import '../../../shared/widgets/app_text_field.dart';

/// Add / edit dialog. Returns the new FoodItem, or null if cancelled.
class FoodFormDialog extends StatefulWidget {
  const FoodFormDialog({super.key, this.existing});

  final FoodItem? existing;

  @override
  State<FoodFormDialog> createState() => _FoodFormDialogState();
}

class _FoodFormDialogState extends State<FoodFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _calories;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _description;
  late final TextEditingController _image;
  late MealTime _mealTime;
  late bool _healthy;
  late bool _popular;

  @override
  void initState() {
    super.initState();
    final f = widget.existing;
    _name = TextEditingController(text: f?.name ?? '');
    _price = TextEditingController(text: f == null ? '' : f.price.toStringAsFixed(0));
    _calories = TextEditingController(text: f?.calories.toString() ?? '');
    _protein = TextEditingController(text: f?.protein.toString() ?? '');
    _carbs = TextEditingController(text: f?.carbohydrates.toString() ?? '');
    _description = TextEditingController(text: f?.description ?? '');
    _image = TextEditingController(text: f?.image ?? '');
    _mealTime = f?.mealTime ?? MealTime.lunch;
    _healthy = f?.isHealthyChoice ?? true;
    _popular = f?.isPopular ?? false;
  }

  @override
  void dispose() {
    for (final c in [_name, _price, _calories, _protein, _carbs, _description, _image]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.existing;
    final food = FoodItem(
      id: existing?.id ?? AppState.instance.nextFoodId(),
      name: _name.text.trim(),
      mealTime: _mealTime,
      price: double.parse(_price.text.trim()),
      calories: int.parse(_calories.text.trim()),
      protein: int.parse(_protein.text.trim()),
      carbohydrates: int.parse(_carbs.text.trim()),
      description: _description.text.trim(),
      image: _image.text.trim(),
      isHealthyChoice: _healthy,
      isPopular: _popular,
    );
    Navigator.of(context).pop(food);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      title: Text(isEdit ? 'Edit Food' : 'Add Food',
          style: AppTextStyles.titleLarge),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'Food Name',
                  controller: _name,
                  validator: (v) =>
                      Validators.requiredField(v, field: 'Food name'),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppDropdown<MealTime>(
                  label: 'Category',
                  value: _mealTime,
                  items: [
                    for (final t in MealTime.values)
                      DropdownMenuItem(value: t, child: Text(t.label)),
                  ],
                  onChanged: (v) => setState(() => _mealTime = v ?? _mealTime),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Price (₹)',
                  controller: _price,
                  keyboardType: TextInputType.number,
                  validator: (v) => Validators.number(v, field: 'Price'),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Calories (kcal)',
                  controller: _calories,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      Validators.number(v, field: 'Calories', integer: true),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Protein (g)',
                  controller: _protein,
                  keyboardType: TextInputType.number,
                  validator: (v) => Validators.number(v,
                      field: 'Protein', integer: true, allowZero: true),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Carbohydrates (g)',
                  controller: _carbs,
                  keyboardType: TextInputType.number,
                  validator: (v) => Validators.number(v,
                      field: 'Carbohydrates', integer: true, allowZero: true),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Description',
                  controller: _description,
                  maxLines: 3,
                  validator: (v) =>
                      Validators.requiredField(v, field: 'Description'),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Image (asset path or URL, optional)',
                  hint: 'assets/images/oats_bowl.png or https://...',
                  controller: _image,
                ),
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Healthy choice',
                      style: AppTextStyles.labelMedium),
                  value: _healthy,
                  onChanged: (v) => setState(() => _healthy = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Show as popular',
                      style: AppTextStyles.labelMedium),
                  value: _popular,
                  onChanged: (v) => setState(() => _popular = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel',
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.textSecondary)),
        ),
        AppButton(label: isEdit ? 'SAVE CHANGES' : 'ADD FOOD', onPressed: _save),
      ],
    );
  }
}
