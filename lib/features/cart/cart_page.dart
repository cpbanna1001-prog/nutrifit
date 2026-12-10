import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/app_state.dart';
import '../../models/cart_item.dart';
import '../../shared/widgets/app_actions.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/food_image.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/quantity_selector.dart';
import '../../shared/widgets/summary_row.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final items = state.cart;

        if (items.isEmpty) {
          return PageShell(
            route: AppRoutes.cart,
            title: 'Your Cart',
            child: EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Add some healthy meals from the menu to get started.',
              actionLabel: 'Explore Menu',
              onAction: () =>
                  Navigator.of(context).pushReplacementNamed(AppRoutes.menu),
            ),
          );
        }

        final list = AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                _CartTile(item: items[i]),
                if (i < items.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(),
                  ),
              ],
            ],
          ),
        );

        final summary = AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order Summary', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.lg),
              SummaryRow(
                  label: 'Subtotal',
                  value: Formatters.currency(state.cartSubtotal)),
              SummaryRow(
                  label: 'Delivery',
                  value: Formatters.currency(state.cartDelivery)),
              const Divider(height: AppSpacing.xxl),
              SummaryRow(
                  label: 'Total',
                  value: Formatters.currency(state.cartTotal),
                  bold: true),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.paleSage,
                  borderRadius: AppRadius.fieldRadius,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.eco_rounded, size: 16, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Total Nutrition: ${state.cartCalories} kcal · ${state.cartProtein}g protein',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'CHECKOUT',
                icon: Icons.lock_outline_rounded,
                fullWidth: true,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.checkout),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed(AppRoutes.menu),
                  child: const Text('Continue shopping'),
                ),
              ),
            ],
          ),
        );

        return PageShell(
          route: AppRoutes.cart,
          title: 'Your Cart',
          subtitle: '${state.cartCount} item${state.cartCount == 1 ? '' : 's'} in your cart',
          trailing: TextButton.icon(
            onPressed: () async {
              final ok = await confirmDialog(context,
                  title: 'Clear cart?',
                  message: 'All items will be removed from your cart.',
                  confirmLabel: 'Clear');
              if (ok) state.clearCart();
            },
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text('Clear'),
          ),
          child: Responsive.isDesktop(context)
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: list),
                    const SizedBox(width: AppSpacing.xxl),
                    Expanded(flex: 2, child: summary),
                  ],
                )
              : Column(
                  children: [
                    list,
                    const SizedBox(height: AppSpacing.xl),
                    summary,
                  ],
                ),
        );
      },
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 84,
          child: FoodImage(
            food: item.food,
            aspectRatio: 1,
            borderRadius: AppRadius.fieldRadius,
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                  '${item.food.priceLabel} each · ${item.food.calories} kcal',
                  style: AppTextStyles.bodySmall),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  QuantitySelector(
                    quantity: item.quantity,
                    onChanged: (q) => state.setCartQuantity(item.food.id, q),
                    onRemove: () => state.removeFromCart(item.food.id),
                  ),
                  IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.delete_outline_rounded),
                    color: AppColors.error,
                    onPressed: () => state.removeFromCart(item.food.id),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(Formatters.currency(item.lineTotal),
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary)),
      ],
    );
  }
}
