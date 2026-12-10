import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../data/app_state.dart';
import '../../shared/widgets/app_actions.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/summary_row.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const String _cod = 'Cash on Delivery';
  static const String _online = 'Online Payment';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _instructionsController;
  String _payment = _cod;
  bool _isPlacing = false;

  static const List<String> _quickInstructions = [
    '🌶️ Extra Spicy',
    '🌿 Jain Preparation',
    '🫒 Less Oil',
    '🚫 No Onion & Garlic',
    '🧂 Low Salt',
    '🌱 Mild Spicy',
  ];

  @override
  void initState() {
    super.initState();
    final user = AppState.instance.currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
    _instructionsController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _toggleInstruction(String tag) {
    final current = _instructionsController.text;
    final isSelected = current.contains(tag);
    setState(() {
      if (isSelected) {
        var updated = current.replaceAll(tag, '').trim();
        updated = updated
            .replaceAll(RegExp(r',\s*,'), ',')
            .replaceAll(RegExp(r'^,\s*|,\s*$'), '');
        _instructionsController.text = updated;
      } else {
        if (current.trim().isEmpty) {
          _instructionsController.text = tag;
        } else {
          _instructionsController.text = '${current.trim()}, $tag';
        }
      }
    });
  }

  Future<void> _placeOrder() async {
    final state = AppState.instance;
    if (!state.acceptingOrders) {
      showAppSnackBar(context,
          'We are not accepting orders right now. Please try again later.',
          isError: true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final navigator = Navigator.of(context);
    setState(() => _isPlacing = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));

    try {
      final order = await state.placeOrder(
        customerName: _nameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        paymentMethod: _payment,
        instructions: _instructionsController.text.trim(),
      );
      if (!mounted) return;
      navigator.pushReplacementNamed(AppRoutes.orderSuccess,
          arguments: order.orderId);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPlacing = false);
      showAppSnackBar(
        context,
        'Could not place your order. Please try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final user = state.currentUser;
        if (user != null) {
          if (_nameController.text.isEmpty && user.name.isNotEmpty) {
            _nameController.text = user.name;
          }
          if (_phoneController.text.isEmpty && user.phone.isNotEmpty) {
            _phoneController.text = user.phone;
          }
          if (_addressController.text.isEmpty && user.address.isNotEmpty) {
            _addressController.text = user.address;
          }
        }

        if (state.cart.isEmpty && !_isPlacing) {
          return PageShell(
            route: AppRoutes.checkout,
            title: 'Checkout',
            child: EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Nothing to check out',
              message: 'Your cart is empty. Add meals before checking out.',
              actionLabel: 'Explore Menu',
              onAction: () =>
                  Navigator.of(context).pushReplacementNamed(AppRoutes.menu),
            ),
          );
        }

        final form = Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delivery Information',
                        style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      label: 'Name',
                      hint: 'Your full name',
                      controller: _nameController,
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (v) =>
                          Validators.requiredField(v, field: 'Name'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: 'Mobile Number',
                      hint: '10-digit mobile number',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      maxLength: 10,
                      validator: Validators.mobileNumber,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: 'Address',
                      hint: 'House no, street, area, city',
                      controller: _addressController,
                      maxLines: 3,
                      prefixIcon: Icons.location_on_outlined,
                      validator: Validators.address,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: AppRadius.fieldRadius,
                          ),
                          child: const Icon(
                            Icons.restaurant_menu_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cooking & Food Instructions',
                                style: AppTextStyles.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Add preferences like spicy, Jain preparation, less oil, etc.',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final tag in _quickInstructions)
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _toggleInstruction(tag),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _instructionsController.text.contains(tag)
                                    ? AppColors.primary.withValues(alpha: 0.12)
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _instructionsController.text.contains(tag)
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: _instructionsController.text.contains(tag)
                                      ? 1.5
                                      : 1,
                                ),
                              ),
                              child: Text(
                                tag,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: _instructionsController.text.contains(tag)
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                  fontWeight:
                                      _instructionsController.text.contains(tag)
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Special Description / Notes',
                      hint: 'e.g. Please make it Jain food, make it medium spicy, no onions...',
                      controller: _instructionsController,
                      maxLines: 3,
                      prefixIcon: Icons.edit_note_rounded,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payment Method', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.lg),
                    _PaymentOption(
                      icon: Icons.payments_outlined,
                      title: _cod,
                      subtitle: 'Pay in cash when your meal arrives',
                      selected: _payment == _cod,
                      onTap: () => setState(() => _payment = _cod),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PaymentOption(
                      icon: Icons.credit_card_rounded,
                      title: _online,
                      subtitle: 'Demo only - no real payment is processed',
                      selected: _payment == _online,
                      onTap: () => setState(() => _payment = _online),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        final summary = AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order Summary', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.lg),
              for (final item in state.cart)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('${item.food.name} × ${item.quantity}',
                            style: AppTextStyles.bodyMedium),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(Formatters.currency(item.lineTotal),
                          style: AppTextStyles.labelMedium),
                    ],
                  ),
                ),
              const Divider(height: AppSpacing.xxl),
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
              if (!state.acceptingOrders) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: AppRadius.fieldRadius,
                  ),
                  child: Text('Orders are currently paused.',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.error)),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'PLACE ORDER',
                fullWidth: true,
                isLoading: _isPlacing,
                onPressed: _placeOrder,
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: _isPlacing
                      ? null
                      : () => Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.cart),
                  child: const Text('Back to cart'),
                ),
              ),
            ],
          ),
        );

        return PageShell(
          route: AppRoutes.checkout,
          title: 'Checkout',
          subtitle: 'Just a few details and your healthy meal is on its way.',
          child: Responsive.isDesktop(context)
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: form),
                    const SizedBox(width: AppSpacing.xxl),
                    Expanded(flex: 2, child: summary),
                  ],
                )
              : Column(
                  children: [
                    form,
                    const SizedBox(height: AppSpacing.xl),
                    summary,
                  ],
                ),
        );
      },
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.fieldRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? AppColors.lightGreen : AppColors.white,
          borderRadius: AppRadius.fieldRadius,
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.labelLarge),
                  Text(subtitle, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
