import 'food_item.dart';

/// Reusable filter: meal time + nutrition goal + calorie range + max calories
/// + search text all work together (used by Home and Menu).
class FoodFilter {
  const FoodFilter({
    this.mealTime,
    this.goal,
    this.calorieRange,
    this.maxCalories,
    this.query = '',
  });

  static const FoodFilter none = FoodFilter();

  final MealTime? mealTime;
  final NutritionGoal? goal;
  final CalorieRange? calorieRange;
  final int? maxCalories;
  final String query;

  bool get isActive =>
      mealTime != null ||
      goal != null ||
      calorieRange != null ||
      maxCalories != null ||
      query.trim().isNotEmpty;

  FoodFilter withMealTime(MealTime? value) => FoodFilter(
      mealTime: value,
      goal: goal,
      calorieRange: calorieRange,
      maxCalories: maxCalories,
      query: query);

  FoodFilter withGoal(NutritionGoal? value) => FoodFilter(
      mealTime: mealTime,
      goal: value,
      calorieRange: calorieRange,
      maxCalories: maxCalories,
      query: query);

  FoodFilter withCalorieRange(CalorieRange? value) => FoodFilter(
      mealTime: mealTime,
      goal: goal,
      calorieRange: value,
      maxCalories: maxCalories,
      query: query);

  FoodFilter withMaxCalories(int? value) => FoodFilter(
      mealTime: mealTime,
      goal: goal,
      calorieRange: calorieRange,
      maxCalories: value,
      query: query);

  FoodFilter withQuery(String value) => FoodFilter(
      mealTime: mealTime,
      goal: goal,
      calorieRange: calorieRange,
      maxCalories: maxCalories,
      query: value);

  bool matches(FoodItem food) {
    if (mealTime != null && food.mealTime != mealTime) return false;
    if (calorieRange != null && !calorieRange!.contains(food.calories)) {
      return false;
    }
    if (maxCalories != null && food.calories > maxCalories!) return false;
    if (goal != null) {
      final ok = switch (goal!) {
        NutritionGoal.lowCalorie => food.isLowCalorie,
        NutritionGoal.highProtein => food.isHighProtein,
        NutritionGoal.healthyChoice => food.isHealthyChoice,
      };
      if (!ok) return false;
    }
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !food.name.toLowerCase().contains(q) &&
        !food.description.toLowerCase().contains(q)) {
      return false;
    }
    return true;
  }

  List<FoodItem> apply(List<FoodItem> foods) => foods.where(matches).toList();
}
