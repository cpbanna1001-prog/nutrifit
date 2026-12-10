import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../models/food_item.dart';

/// Shows the food image (asset path or http URL), or a clean placeholder if it
/// is missing / cannot be loaded.
class FoodImage extends StatelessWidget {
  const FoodImage({
    super.key,
    required this.food,
    this.aspectRatio = 16 / 10,
    this.borderRadius,
  });

  final FoodItem food;
  final double aspectRatio;

  /// Defaults to rounded top corners (for use inside cards).
  final BorderRadius? borderRadius;

  Widget _placeholder() => Container(
        color: AppColors.lightGreen,
        alignment: Alignment.center,
        child: const Icon(Icons.restaurant_rounded,
            size: 48, color: AppColors.secondary),
      );

  @override
  Widget build(BuildContext context) {
    final path = food.image.trim();
    Widget image;
    if (path.isEmpty) {
      image = _placeholder();
    } else if (path.startsWith('http')) {
      image = Image.network(path,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder());
    } else {
      image = Image.asset(path,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder());
    }

    return ClipRRect(
      borderRadius: borderRadius ??
          const BorderRadius.vertical(
              top: Radius.circular(AppRadius.card - 1)),
      child: AspectRatio(aspectRatio: aspectRatio, child: image),
    );
  }
}
