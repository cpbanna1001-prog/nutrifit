import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SeedFoodPage extends StatefulWidget {
  const SeedFoodPage({super.key});

  @override
  State<SeedFoodPage> createState() => _SeedFoodPageState();
}

class _SeedFoodPageState extends State<SeedFoodPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isSeeding = false;
  bool _isDeleting = false;
  String _status = 'Ready to seed 17 NutriFit food items.';

  final List<Map<String, dynamic>> _foodItems = [
    // ============================================================
    // BREAKFAST
    // ============================================================

    {
      'name': 'Oats Bowl',
      'mealTime': 'breakfast',
      'price': 180.0,
      'calories': 280,
      'protein': 12,
      'carbohydrates': 42,
      'description':
      'A nutritious bowl of oats topped with fresh fruits, nuts and seeds.',
      'image': 'oats_bowl.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Protein Pancakes',
      'mealTime': 'breakfast',
      'price': 220.0,
      'calories': 340,
      'protein': 28,
      'carbohydrates': 38,
      'description':
      'Fluffy protein-rich pancakes served with fresh fruit for a balanced breakfast.',
      'image': 'protein_pancakes.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Egg & Avocado Toast',
      'mealTime': 'breakfast',
      'price': 200.0,
      'calories': 320,
      'protein': 18,
      'carbohydrates': 30,
      'description':
      'Whole-grain toast topped with creamy avocado and nutritious eggs.',
      'image': 'egg_avocado_toast.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Fruit Yogurt',
      'mealTime': 'breakfast',
      'price': 150.0,
      'calories': 220,
      'protein': 10,
      'carbohydrates': 32,
      'description':
      'Creamy yogurt combined with fresh seasonal fruits for a refreshing breakfast.',
      'image': 'fruit_yogurt.jpg',
      'isHealthyChoice': true,
      'isPopular': false,
    },

    {
      'name': 'Poha',
      'mealTime': 'breakfast',
      'price': 120.0,
      'calories': 250,
      'protein': 7,
      'carbohydrates': 40,
      'description':
      'Light and wholesome poha prepared with vegetables, peanuts and mild spices.',
      'image': 'poha.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    // ============================================================
    // LUNCH
    // ============================================================

    {
      'name': 'Grilled Chicken Bowl',
      'mealTime': 'lunch',
      'price': 320.0,
      'calories': 480,
      'protein': 42,
      'carbohydrates': 45,
      'description':
      'Grilled chicken served with wholesome grains and fresh vegetables.',
      'image': 'grilled_chicken_bowl.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Paneer Rice Bowl',
      'mealTime': 'lunch',
      'price': 280.0,
      'calories': 520,
      'protein': 24,
      'carbohydrates': 58,
      'description':
      'A satisfying bowl of seasoned paneer, rice and fresh vegetables.',
      'image': 'paneer_rice_bowl.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Quinoa Salad',
      'mealTime': 'lunch',
      'price': 260.0,
      'calories': 390,
      'protein': 16,
      'carbohydrates': 48,
      'description':
      'Fresh quinoa salad packed with vegetables, herbs and a light dressing.',
      'image': 'quinoa_salad.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Healthy Thali',
      'mealTime': 'lunch',
      'price': 300.0,
      'calories': 580,
      'protein': 25,
      'carbohydrates': 72,
      'description':
      'A balanced Indian-style thali with wholesome vegetables, dal, roti and rice.',
      'image': 'healthy_thali.jpg',
      'isHealthyChoice': true,
      'isPopular': false,
    },

    // ============================================================
    // SNACKS
    // ============================================================

    {
      'name': 'Fruit Bowl',
      'mealTime': 'snacks',
      'price': 140.0,
      'calories': 180,
      'protein': 4,
      'carbohydrates': 36,
      'description':
      'A refreshing bowl of freshly cut seasonal fruits.',
      'image': 'fruit_bowl.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Greek Yogurt',
      'mealTime': 'snacks',
      'price': 160.0,
      'calories': 170,
      'protein': 17,
      'carbohydrates': 12,
      'description':
      'Creamy Greek yogurt providing a protein-rich and satisfying snack.',
      'image': 'greek_yogurt.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Protein Smoothie',
      'mealTime': 'snacks',
      'price': 220.0,
      'calories': 290,
      'protein': 30,
      'carbohydrates': 28,
      'description':
      'A delicious protein smoothie blended with fruits and nutritious ingredients.',
      'image': 'protein_smoothie.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Mixed Nuts',
      'mealTime': 'snacks',
      'price': 180.0,
      'calories': 310,
      'protein': 10,
      'carbohydrates': 14,
      'description':
      'A wholesome mix of nuts providing healthy fats and natural energy.',
      'image': 'mixed_nuts.jpg',
      'isHealthyChoice': true,
      'isPopular': false,
    },

    // ============================================================
    // DINNER
    // ============================================================

    {
      'name': 'Grilled Chicken',
      'mealTime': 'dinner',
      'price': 340.0,
      'calories': 420,
      'protein': 45,
      'carbohydrates': 18,
      'description':
      'Tender grilled chicken served with fresh vegetables for a protein-rich dinner.',
      'image': 'grilled_chicken.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Vegetable Soup',
      'mealTime': 'dinner',
      'price': 150.0,
      'calories': 180,
      'protein': 7,
      'carbohydrates': 24,
      'description':
      'A warm and comforting soup made with fresh seasonal vegetables.',
      'image': 'vegetable_soup.jpg',
      'isHealthyChoice': true,
      'isPopular': false,
    },

    {
      'name': 'Protein Bowl',
      'mealTime': 'dinner',
      'price': 330.0,
      'calories': 460,
      'protein': 38,
      'carbohydrates': 42,
      'description':
      'A balanced bowl combining quality protein, wholesome grains and vegetables.',
      'image': 'protein_bowl.jpg',
      'isHealthyChoice': true,
      'isPopular': true,
    },

    {
      'name': 'Healthy Pasta',
      'mealTime': 'dinner',
      'price': 280.0,
      'calories': 520,
      'protein': 20,
      'carbohydrates': 65,
      'description':
      'A wholesome pasta meal prepared with vegetables and a light healthy sauce.',
      'image': 'healthy_pasta.jpg',
      'isHealthyChoice': true,
      'isPopular': false,
    },
  ];

  Future<void> _seedFoodItems() async {
    if (_isSeeding) return;

    setState(() {
      _isSeeding = true;
      _status = 'Starting food item upload...';
    });

    try {
      final collection = _firestore.collection('food_items');

      final batch = _firestore.batch();

      for (final food in _foodItems) {
        final documentId = _createDocumentId(food['name'] as String);

        final docRef = collection.doc(documentId);

        batch.set(docRef, {
          ...food,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      if (!mounted) return;

      setState(() {
        _status =
        'Successfully created ${_foodItems.length} food items in Firestore.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_foodItems.length} food items added successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _status = 'Error while seeding food items:\n$e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to seed food items: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSeeding = false;
        });
      }
    }
  }

  Future<void> _deleteSeededFoodItems() async {
    if (_isDeleting) return;

    setState(() {
      _isDeleting = true;
      _status = 'Deleting seeded food items...';
    });

    try {
      final collection = _firestore.collection('food_items');

      final batch = _firestore.batch();

      for (final food in _foodItems) {
        final documentId = _createDocumentId(food['name'] as String);

        batch.delete(
          collection.doc(documentId),
        );
      }

      await batch.commit();

      if (!mounted) return;

      setState(() {
        _status =
        'Seeded food items have been deleted.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Seeded food items deleted successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _status = 'Error while deleting food items:\n$e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete food items: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  String _createDocumentId(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final busy = _isSeeding || _isDeleting;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NutriFit Food Seeder'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 700,
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.restaurant_menu_rounded,
                      size: 48,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'NutriFit Firestore Seeder',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'This tool will create ${_foodItems.length} '
                          'food items inside the Firestore '
                          '`food_items` collection.',
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Categories',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      '• 5 Breakfast items\n'
                          '• 4 Lunch items\n'
                          '• 4 Snacks items\n'
                          '• 4 Dinner items',
                    ),

                    const SizedBox(height: 24),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                      ),
                      child: Text(
                        _status,
                        style: const TextStyle(
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed:
                        busy ? null : _seedFoodItems,
                        icon: _isSeeding
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                          CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(
                          Icons.cloud_upload_rounded,
                        ),
                        label: Text(
                          _isSeeding
                              ? 'Seeding Food Items...'
                              : 'Seed 17 Food Items',
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed:
                        busy
                            ? null
                            : _deleteSeededFoodItems,
                        icon: _isDeleting
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                          CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(
                          Icons.delete_outline_rounded,
                        ),
                        label: Text(
                          _isDeleting
                              ? 'Deleting...'
                              : 'Delete Seeded Items',
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Use the seed button only when the '
                          'food_items collection needs to be created '
                          'or reset.',
                      style: TextStyle(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}