import 'package:cloud_firestore/cloud_firestore.dart';
import 'food_item.dart';

class NutritionRecord {
  const NutritionRecord({
    required this.id,
    required this.userId,
    required this.date,
    required this.foodName,
    required this.mealTime,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.source,
  });

  final String id;
  final String userId;
  final DateTime date;
  final String foodName;
  final MealTime mealTime;
  final int calories;
  final int protein;
  final int carbohydrates;

  /// e.g. "Order NF1024", "Logged"
  final String source;

  bool get isRemovable => source == 'Logged';

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'date': Timestamp.fromDate(date),
        'foodName': foodName,
        'mealTime': mealTime.name,
        'calories': calories,
        'protein': protein,
        'carbohydrates': carbohydrates,
        'source': source,
      };

  factory NutritionRecord.fromFirestore(String id, Map<String, dynamic> data) =>
      NutritionRecord(
        id: id,
        userId: data['userId'] as String? ?? '',
        date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
        foodName: data['foodName'] as String? ?? '',
        mealTime: MealTime.fromString(data['mealTime'] as String? ?? 'lunch'),
        calories: (data['calories'] as num?)?.toInt() ?? 0,
        protein: (data['protein'] as num?)?.toInt() ?? 0,
        carbohydrates: (data['carbohydrates'] as num?)?.toInt() ?? 0,
        source: data['source'] as String? ?? 'Logged',
      );
}

class NutritionTotals {
  const NutritionTotals({
    this.calories = 0,
    this.protein = 0,
    this.carbohydrates = 0,
  });

  final int calories;
  final int protein;
  final int carbohydrates;
}
