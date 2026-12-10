import '../models/food_item.dart';

/// Local mock data. Replace with API/Firebase data later.
/// Put images in assets/images/ using the file names below.
class MockData {
  MockData._();

  static const List<FoodItem> foods = [
    // ---- Breakfast ----
    FoodItem(
      id: 'b1', name: 'Oats Bowl', mealTime: MealTime.breakfast,
      price: 180, calories: 290, protein: 10, carbohydrates: 48,
      description: 'Warm rolled oats with banana, chia seeds and a drizzle of honey.',
      image: 'assets/images/oats_bowl.png',
      isHealthyChoice: true, isPopular: true,
    ),
    FoodItem(
      id: 'b2', name: 'Protein Pancakes', mealTime: MealTime.breakfast,
      price: 220, calories: 380, protein: 28, carbohydrates: 36,
      description: 'Fluffy whey-oat pancakes topped with berries and Greek yogurt.',
      image: 'assets/images/protein_pancakes.png',
      isHealthyChoice: true,
    ),
    FoodItem(
      id: 'b3', name: 'Egg & Avocado Toast', mealTime: MealTime.breakfast,
      price: 200, calories: 340, protein: 16, carbohydrates: 30,
      description: 'Multigrain toast with smashed avocado and a poached egg.',
      image: 'assets/images/egg_avocado_toast.png',
      isHealthyChoice: true, isPopular: true,
    ),
    FoodItem(
      id: 'b4', name: 'Fruit Yogurt', mealTime: MealTime.breakfast,
      price: 150, calories: 220, protein: 9, carbohydrates: 34,
      description: 'Creamy low-fat yogurt layered with seasonal fresh fruit.',
      image: 'assets/images/fruit_yogurt.png',
      isHealthyChoice: true,
    ),
    FoodItem(
      id: 'b5', name: 'Poha', mealTime: MealTime.breakfast,
      price: 120, calories: 310, protein: 7, carbohydrates: 52,
      description: 'Light flattened-rice breakfast with peanuts, onion and lemon.',
      image: 'assets/images/poha.png',
    ),

    // ---- Lunch ----
    FoodItem(
      id: 'l1', name: 'Grilled Chicken Bowl', mealTime: MealTime.lunch,
      price: 280, calories: 450, protein: 38, carbohydrates: 40,
      description: 'Grilled chicken breast with brown rice, greens and herb dressing.',
      image: 'assets/images/grilled_chicken_bowl.png',
      isHealthyChoice: true, isPopular: true,
    ),
    FoodItem(
      id: 'l2', name: 'Paneer Rice Bowl', mealTime: MealTime.lunch,
      price: 260, calories: 560, protein: 24, carbohydrates: 68,
      description: 'Spiced paneer cubes over steamed rice with sautéed vegetables.',
      image: 'assets/images/paneer_rice_bowl.png',
    ),
    FoodItem(
      id: 'l3', name: 'Quinoa Salad', mealTime: MealTime.lunch,
      price: 240, calories: 320, protein: 12, carbohydrates: 42,
      description: 'Protein-rich quinoa with cucumber, tomato, chickpeas and lemon.',
      image: 'assets/images/quinoa_salad.png',
      isHealthyChoice: true, isPopular: true,
    ),
    FoodItem(
      id: 'l4', name: 'Healthy Thali', mealTime: MealTime.lunch,
      price: 300, calories: 650, protein: 22, carbohydrates: 90,
      description: 'Balanced thali with dal, seasonal sabzi, roti, rice and salad.',
      image: 'assets/images/healthy_thali.png',
      isHealthyChoice: true,
    ),
    FoodItem(
      id: 'l5', name: 'Chicken Burrito Bowl', mealTime: MealTime.lunch,
      price: 320, calories: 720, protein: 34, carbohydrates: 82,
      description: 'Loaded bowl with chicken, beans, corn, rice and salsa.',
      image: 'assets/images/chicken_burrito_bowl.png',
    ),

    // ---- Snacks ----
    FoodItem(
      id: 's1', name: 'Fruit Bowl', mealTime: MealTime.snacks,
      price: 130, calories: 180, protein: 2, carbohydrates: 44,
      description: 'A colourful mix of fresh seasonal fruits.',
      image: 'assets/images/fruit_bowl.png',
      isHealthyChoice: true, isPopular: true,
    ),
    FoodItem(
      id: 's2', name: 'Greek Yogurt', mealTime: MealTime.snacks,
      price: 140, calories: 150, protein: 15, carbohydrates: 8,
      description: 'Thick, high-protein Greek yogurt with a touch of honey.',
      image: 'assets/images/greek_yogurt.png',
      isHealthyChoice: true,
    ),
    FoodItem(
      id: 's3', name: 'Protein Smoothie', mealTime: MealTime.snacks,
      price: 190, calories: 260, protein: 25, carbohydrates: 28,
      description: 'Banana, peanut butter and whey blended into a creamy smoothie.',
      image: 'assets/images/protein_smoothie.png',
      isHealthyChoice: true, isPopular: true,
    ),
    FoodItem(
      id: 's4', name: 'Mixed Nuts', mealTime: MealTime.snacks,
      price: 160, calories: 290, protein: 9, carbohydrates: 12,
      description: 'Roasted almonds, walnuts and cashews with no added oil.',
      image: 'assets/images/mixed_nuts.png',
      isHealthyChoice: true,
    ),

    // ---- Dinner ----
    FoodItem(
      id: 'd1', name: 'Grilled Chicken', mealTime: MealTime.dinner,
      price: 300, calories: 420, protein: 42, carbohydrates: 6,
      description: 'Juicy herb-marinated chicken with grilled vegetables.',
      image: 'assets/images/grilled_chicken.png',
      isHealthyChoice: true, isPopular: true,
    ),
    FoodItem(
      id: 'd2', name: 'Vegetable Soup', mealTime: MealTime.dinner,
      price: 130, calories: 120, protein: 4, carbohydrates: 20,
      description: 'Light and warming soup with fresh seasonal vegetables.',
      image: 'assets/images/vegetable_soup.png',
      isHealthyChoice: true,
    ),
    FoodItem(
      id: 'd3', name: 'Protein Bowl', mealTime: MealTime.dinner,
      price: 290, calories: 480, protein: 36, carbohydrates: 44,
      description: 'Egg, chicken, sweet potato and greens with a light dressing.',
      image: 'assets/images/protein_bowl.png',
      isHealthyChoice: true,
    ),
    FoodItem(
      id: 'd4', name: 'Healthy Pasta', mealTime: MealTime.dinner,
      price: 250, calories: 520, protein: 20, carbohydrates: 66,
      description: 'Whole-wheat pasta with roasted vegetables and tomato basil sauce.',
      image: 'assets/images/healthy_pasta.png',
    ),
    FoodItem(
      id: 'd5', name: 'Butter Chicken Combo', mealTime: MealTime.dinner,
      price: 340, calories: 780, protein: 40, carbohydrates: 70,
      description: 'Creamy butter chicken with jeera rice and one roti.',
      image: 'assets/images/butter_chicken_combo.png',
    ),
  ];
}
