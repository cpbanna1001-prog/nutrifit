import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../data/app_state.dart';
import '../../../shared/widgets/app_actions.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/section_card.dart';
import '../widgets/admin_scaffold.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _delivery;

  @override
  void initState() {
    super.initState();
    _delivery = TextEditingController(
        text: AppState.instance.deliveryCharge.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _delivery.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await AppState.instance.setDeliveryCharge(double.parse(_delivery.text.trim()));
    if (!mounted) return;
    showAppSnackBar(context, 'Settings saved');
  }

  Future<void> _reset() async {
    final ok = await confirmDialog(context,
        title: 'Reset demo data?',
        message:
            'Menu, orders, reviews and users go back to the original sample data. New sign-ups are removed.',
        confirmLabel: 'Reset');
    if (!mounted || !ok) return;
    await AppState.instance.resetDemoData();
    if (!mounted) return;
    _delivery.text = AppState.instance.deliveryCharge.toStringAsFixed(0);
    showAppSnackBar(context, 'Demo data restored');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return AdminScaffold(
          currentRoute: AppRoutes.adminSettings,
          title: 'Settings',
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionCard(
                    title: 'Store Settings',
                    icon: Icons.storefront_outlined,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTextField(
                            label: 'Delivery charge (₹)',
                            controller: _delivery,
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.delivery_dining_outlined,
                            validator: (v) => Validators.number(v,
                                field: 'Delivery charge', allowZero: true),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Accepting orders',
                                style: AppTextStyles.labelLarge),
                            subtitle: Text(
                                'Turn off to pause checkout for customers',
                                style: AppTextStyles.bodySmall),
                            value: state.acceptingOrders,
                            onChanged: state.setAcceptingOrders,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppButton(
                              label: 'SAVE SETTINGS',
                              icon: Icons.save_outlined,
                              onPressed: _save),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SectionCard(
                    title: 'Admin Account',
                    icon: Icons.admin_panel_settings_outlined,
                    child: Text(
                        'Signed in as ${state.currentUser?.email ?? ''}',
                        style: AppTextStyles.bodyLarge),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SectionCard(
                    title: 'Demo Data',
                    icon: Icons.restore_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'Data lives in memory only and resets when the page is reloaded. Use this to restore the sample data without reloading.',
                            style: AppTextStyles.bodyMedium),
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          label: 'RESET DEMO DATA',
                          icon: Icons.restart_alt_rounded,
                          type: AppButtonType.outlined,
                          onPressed: _reset,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
