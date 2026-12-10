import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/app_state.dart';
import '../../models/food_item.dart';
import 'app_actions.dart';
import 'app_button.dart';

/// Zomato-style Add to Cart button:
/// - Initially shows "ADD TO CART".
/// - When quantity == 1: Shows [Remove from cart (trash icon)] [ 1 ] [ + ].
/// - When quantity >= 2: Shows [ - ] [ quantity ] [ + ].
/// - Tapping remove at quantity 1 clears the item and reverts to "ADD TO CART".
/// - Tapping - at quantity 2 decrements to 1 and switches - back to the trash icon.
class AddToCartButton extends StatelessWidget {
  const AddToCartButton({
    super.key,
    required this.food,
    this.onAddToCart,
    this.fullWidth = true,
    this.height = 44,
  });

  final FoodItem food;
  final VoidCallback? onAddToCart;
  final bool fullWidth;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final quantity = state.cartQuantityFor(food.id);

        if (quantity <= 0) {
          return AppButton(
            label: 'ADD TO CART',
            icon: Icons.add_shopping_cart_rounded,
            fullWidth: fullWidth,
            onPressed: () {
              if (onAddToCart != null) {
                onAddToCart!();
              } else {
                addFoodToCart(context, food);
              }
            },
          );
        }

        final Widget stepper = Container(
          height: height,
          width: fullWidth ? double.infinity : 140,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadius.buttonRadius,
            border: Border.all(color: AppColors.primary, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left action: Remove (trash icon) when quantity == 1, or '-' when >= 2.
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.horizontal(
                      left: AppRadius.buttonRadius.topLeft,
                    ),
                    onTap: () async {
                      if (quantity == 1) {
                        await state.removeFromCart(food.id);
                        if (context.mounted) {
                          showAppSnackBar(
                            context,
                            '${food.name} removed from cart',
                          );
                        }
                      } else {
                        await state.setCartQuantity(food.id, quantity - 1);
                      }
                    },
                    child: Tooltip(
                      message: quantity == 1
                          ? 'Remove from cart'
                          : 'Decrease quantity',
                      child: Center(
                        child: Icon(
                          quantity == 1
                              ? Icons.delete_outline_rounded
                              : Icons.remove_rounded,
                          color: quantity == 1
                              ? AppColors.error
                              : AppColors.primary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Center: current quantity count.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Text(
                  '$quantity',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Right action: '+' to increase quantity.
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.horizontal(
                      right: AppRadius.buttonRadius.topRight,
                    ),
                    onTap: quantity < AppConstants.maxQuantity
                        ? () => state.addToCart(food, quantity: 1)
                        : null,
                    child: Tooltip(
                      message: 'Increase quantity',
                      child: Center(
                        child: Icon(
                          Icons.add_rounded,
                          color: quantity < AppConstants.maxQuantity
                              ? AppColors.primary
                              : AppColors.textSecondary
                                  .withValues(alpha: 0.35),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        return fullWidth
            ? SizedBox(width: double.infinity, child: stepper)
            : stepper;
      },
    );
  }
}
