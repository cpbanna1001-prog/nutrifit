enum MealTime {
  breakfast('Breakfast', '🍳', 'Start your day'),
  lunch('Lunch', '🍛', 'Midday fuel'),
  snacks('Snacks', '🥪', 'Light bites'),
  dinner('Dinner', '🍽️', 'Evening meals');

  const MealTime(this.label, this.emoji, this.subtitle);

  final String label;
  final String emoji;
  final String subtitle;

  static MealTime fromString(String value) {
    return MealTime.values.firstWhere(
          (meal) => meal.name == value,
      orElse: () => MealTime.lunch,
    );
  }
}

enum NutritionGoal {
  lowCalorie('Low Calorie', '🔥', 'Under 350 kcal'),
  highProtein('High Protein', '💪', 'Over 25g protein'),
  healthyChoice('Healthy Choices', '🥗', 'Wholesome picks');

  const NutritionGoal(this.label, this.emoji, this.subtitle);

  final String label;
  final String emoji;
  final String subtitle;
}

enum CalorieRange {
  under300('Under 300 kcal', 0, 300),
  from300to500('300–500 kcal', 300, 500),
  from500to700('500–700 kcal', 500, 700),
  above700('700+ kcal', 700, null);

  const CalorieRange(this.label, this.min, this.maxExclusive);

  final String label;
  final int min;
  final int? maxExclusive;

  bool contains(int calories) {
    final max = maxExclusive;
    return calories >= min && (max == null || calories < max);
  }
}

class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.mealTime,
    required this.price,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.description,
    required this.image,
    this.isHealthyChoice = false,
    this.isPopular = false,
  });

  static const int lowCalorieMax = 350;
  static const int highProteinMin = 25;

  final String id;
  final String name;
  final MealTime mealTime;
  final double price;
  final int calories;
  final int protein;
  final int carbohydrates;
  final String description;
  final String image;
  final bool isHealthyChoice;
  final bool isPopular;

  String get categoryLabel => mealTime.label;

  String get priceLabel => '₹${price.toStringAsFixed(0)}';

  bool get isLowCalorie => calories < lowCalorieMax;

  bool get isHighProtein => protein >= highProteinMin;

  /// Convert a Firestore document into a FoodItem.
  factory FoodItem.fromFirestore(
      String id,
      Map<String, dynamic> data,
      ) {
    return FoodItem(
      id: id,
      name: data['name'] as String? ?? '',
      mealTime: MealTime.fromString(
        data['mealTime'] as String? ?? 'lunch',
      ),
      price: (data['price'] as num?)?.toDouble() ?? 0,
      calories: (data['calories'] as num?)?.toInt() ?? 0,
      protein: (data['protein'] as num?)?.toInt() ?? 0,
      carbohydrates: (data['carbohydrates'] as num?)?.toInt() ?? 0,
      description: data['description'] as String? ?? '',
      image: data['image'] as String? ?? '',
      isHealthyChoice:
      data['isHealthyChoice'] as bool? ?? false,
      isPopular: data['isPopular'] as bool? ?? false,
    );
  }

  /// Convert a FoodItem into Firestore data.
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'mealTime': mealTime.name,
      'price': price,
      'calories': calories,
      'protein': protein,
      'carbohydrates': carbohydrates,
      'description': description,
      'image': image,
      'isHealthyChoice': isHealthyChoice,
      'isPopular': isPopular,
    };
  }

  FoodItem copyWith({
    String? name,
    MealTime? mealTime,
    double? price,
    int? calories,
    int? protein,
    int? carbohydrates,
    String? description,
    String? image,
    bool? isHealthyChoice,
    bool? isPopular,
  }) {
    return FoodItem(
      id: id,
      name: name ?? this.name,
      mealTime: mealTime ?? this.mealTime,
      price: price ?? this.price,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbohydrates: carbohydrates ?? this.carbohydrates,
      description: description ?? this.description,
      image: image ?? this.image,
      isHealthyChoice:
      isHealthyChoice ?? this.isHealthyChoice,
      isPopular: isPopular ?? this.isPopular,
    );
  }
}