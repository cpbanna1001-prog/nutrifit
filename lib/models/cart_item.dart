import 'food_item.dart';

class CartItem {
  CartItem({required this.food, this.quantity = 1});

  final FoodItem food;
  int quantity;

  double get lineTotal => food.price * quantity;
  int get calories => food.calories * quantity;
  int get protein => food.protein * quantity;
  int get carbohydrates => food.carbohydrates * quantity;

  /// Cart storage: just id + quantity. Food details are looked up live from
  /// the foods cache, so a price/nutrition edit by the admin applies
  /// instantly to anyone's cart.
  Map<String, dynamic> toCartFirestore() => {
        'foodId': food.id,
        'quantity': quantity,
      };

  /// Order storage: a full snapshot, so a later edit to the food in the menu
  /// never changes what a past order shows.
  Map<String, dynamic> toOrderFirestore() => {
        'foodId': food.id,
        'name': food.name,
        'price': food.price,
        'calories': food.calories,
        'protein': food.protein,
        'carbohydrates': food.carbohydrates,
        'image': food.image,
        'mealTime': food.mealTime.name,
        'quantity': quantity,
      };

  factory CartItem.fromOrderFirestore(Map<String, dynamic> data) => CartItem(
        food: FoodItem(
          id: data['foodId'] as String? ?? '',
          name: data['name'] as String? ?? '',
          mealTime: MealTime.fromString(data['mealTime'] as String? ?? 'lunch'),
          price: (data['price'] as num?)?.toDouble() ?? 0,
          calories: (data['calories'] as num?)?.toInt() ?? 0,
          protein: (data['protein'] as num?)?.toInt() ?? 0,
          carbohydrates: (data['carbohydrates'] as num?)?.toInt() ?? 0,
          description: '',
          image: data['image'] as String? ?? '',
        ),
        quantity: (data['quantity'] as num?)?.toInt() ?? 1,
      );
}
