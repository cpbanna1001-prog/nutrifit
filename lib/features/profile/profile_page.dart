import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../data/app_state.dart';
import '../../models/user.dart';
import '../../shared/widgets/app_actions.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_choice_chip.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/responsive_grid.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/status_chip.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const List<String> _preferenceOptions = [
    'Vegetarian',
    'Vegan',
    'High Protein',
    'Low Carb',
    'Gluten-Free',
    'Dairy-Free',
    'Nut-Free',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  bool _initialised = false;
  bool _isSaving = false;
  FitnessGoal _goal = FitnessGoal.maintain;
  double _calorieGoal = 2000;
  Set<String> _preferences = {};
  bool _orderUpdates = true;
  bool _newsletter = false;

  void _loadFrom(AppUser user) {
    _nameController.text = user.name;
    _phoneController.text = user.phone;
    _addressController.text = user.address;
    _goal = user.goal;
    _calorieGoal = user.dailyCalorieGoal.toDouble();
    _preferences = Set<String>.of(user.preferences);
    _orderUpdates = user.orderUpdates;
    _newsletter = user.newsletter;
    _initialised = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final phone = _phoneController.text.trim();
    if (phone.isNotEmpty && Validators.phone(phone) != null) {
      showAppSnackBar(context, 'Please enter a valid phone number.',
          isError: true);
      return;
    }

    setState(() => _isSaving = true);
    await AppState.instance.updateProfile(
      name: _nameController.text,
      phone: phone,
      address: _addressController.text,
      goal: _goal,
      dailyCalorieGoal: _calorieGoal.round(),
      preferences: _preferences,
      orderUpdates: _orderUpdates,
      newsletter: _newsletter,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    showAppSnackBar(context, 'Profile saved successfully');
  }

  Future<void> _logout() async {
    final ok = await confirmDialog(context,
        title: 'Logout?',
        message: 'You will need to login again to order.',
        confirmLabel: 'Logout');
    if (!mounted || !ok) return;
    await performLogout(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final user = AppState.instance.currentUser;

        // Route guards should already keep a logged-out visitor off this
        // page, but Firebase's own auth state can take a moment to settle
        // right after a hot reload - show a spinner instead of a crash.
        if (user == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (!_initialised) _loadFrom(user);

        final orders = AppState.instance.currentUserOrders;
        final recent = orders.take(3).toList();
        final calories = _calorieGoal.round();

        return PageShell(
          route: AppRoutes.profile,
          title: 'My Profile',
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.primary,
                        child: Text(user.initials,
                            style: AppTextStyles.titleLarge
                                .copyWith(color: AppColors.white)),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleLarge),
                            Text(user.email,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMedium),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                                'Member since ${Formatters.date(user.joinedAt)} · ${orders.length} order${orders.length == 1 ? '' : 's'}',
                                style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                ResponsiveGrid(
                  minItemWidth: 440,
                  maxColumns: 2,
                  children: [
                    SectionCard(
                      title: 'Personal Information',
                      icon: Icons.person_outline_rounded,
                      child: Column(
                        children: [
                          AppTextField(
                            label: 'Full Name',
                            controller: _nameController,
                            prefixIcon: Icons.badge_outlined,
                            validator: (v) =>
                                Validators.requiredField(v, field: 'Name'),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppTextField(
                            label: 'Email',
                            controller:
                                TextEditingController(text: user.email),
                            prefixIcon: Icons.mail_outline_rounded,
                            enabled: false,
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
                            label: 'Delivery Address',
                            hint: 'House no, street, area, city',
                            controller: _addressController,
                            maxLines: 3,
                            prefixIcon: Icons.location_on_outlined,
                          ),
                        ],
                      ),
                    ),
                    SectionCard(
                      title: 'Nutrition Goal',
                      icon: Icons.monitor_heart_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final g in FitnessGoal.values)
                                AppChoiceChip(
                                  label: g.label,
                                  selected: _goal == g,
                                  onTap: () => setState(() {
                                    _goal = g;
                                    _calorieGoal =
                                        g.suggestedCalories.toDouble();
                                  }),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text('Daily calorie target: $calories kcal',
                              style: AppTextStyles.labelLarge),
                          Slider(
                            min: 1200,
                            max: 3500,
                            divisions: 46,
                            value: _calorieGoal.clamp(1200, 3500).toDouble(),
                            label: '$calories kcal',
                            onChanged: (v) => setState(() => _calorieGoal = v),
                          ),
                          Text(
                              'Suggested protein: ${(calories * 0.25 / 4).round()}g · carbs: ${(calories * 0.5 / 4).round()}g',
                              style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    SectionCard(
                      title: 'Food Preferences',
                      icon: Icons.restaurant_outlined,
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final p in _preferenceOptions)
                            AppChoiceChip(
                              label: p,
                              selected: _preferences.contains(p),
                              onTap: () => setState(() {
                                if (!_preferences.remove(p)) {
                                  _preferences.add(p);
                                }
                              }),
                            ),
                        ],
                      ),
                    ),
                    SectionCard(
                      title: 'Settings',
                      icon: Icons.settings_outlined,
                      child: Column(
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Order updates',
                                style: AppTextStyles.labelLarge),
                            subtitle: Text(
                                'Get notified when your order status changes',
                                style: AppTextStyles.bodySmall),
                            value: _orderUpdates,
                            onChanged: (v) =>
                                setState(() => _orderUpdates = v),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Healthy tips newsletter',
                                style: AppTextStyles.labelLarge),
                            subtitle: Text('Weekly nutrition tips and offers',
                                style: AppTextStyles.bodySmall),
                            value: _newsletter,
                            onChanged: (v) => setState(() => _newsletter = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                SectionCard(
                  title: 'Order History',
                  icon: Icons.receipt_long_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (recent.isEmpty)
                        Text('You have not placed any orders yet.',
                            style: AppTextStyles.bodyMedium)
                      else
                        for (final o in recent)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(o.orderId,
                                style: AppTextStyles.labelLarge),
                            subtitle: Text(
                                '${Formatters.date(o.createdAt)} · ${Formatters.currency(o.total)}',
                                style: AppTextStyles.bodySmall),
                            trailing: StatusChip(status: o.status),
                            onTap: () => Navigator.of(context).pushNamed(
                                AppRoutes.tracking,
                                arguments: o.orderId),
                          ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.orders),
                        child: const Text('View all orders'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.md,
                  children: [
                    AppButton(
                      label: _isSaving ? 'SAVING...' : 'SAVE CHANGES',
                      icon: Icons.save_outlined,
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _save,
                    ),
                    AppButton(
                      label: 'LOGOUT',
                      icon: Icons.logout_rounded,
                      type: AppButtonType.outlined,
                      onPressed: _logout,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
