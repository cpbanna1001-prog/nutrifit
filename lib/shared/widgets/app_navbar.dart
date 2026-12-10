import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../data/app_state.dart';
import 'app_logo.dart';

class NavItem {
  const NavItem(this.label, this.route, this.icon);
  final String label;
  final String route;
  final IconData icon;
}

const List<NavItem> mainNavItems = [
  NavItem('Home', AppRoutes.home, Icons.home_outlined),
  NavItem('Menu', AppRoutes.menu, Icons.restaurant_menu_outlined),
  NavItem('Nutrition', AppRoutes.nutrition, Icons.monitor_heart_outlined),
  NavItem('Orders', AppRoutes.orders, Icons.receipt_long_outlined),
  NavItem('Profile', AppRoutes.profile, Icons.person_outline),
  NavItem('Cart', AppRoutes.cart, Icons.shopping_cart_outlined),
];

void _go(BuildContext context, String route, String current) {
  if (route == current) return;
  Navigator.of(context).pushReplacementNamed(route);
}

/// Top bar. Desktop: horizontal links. Mobile/tablet: cart + menu buttons.
class AppNavbar extends StatelessWidget implements PreferredSizeWidget {
  const AppNavbar({super.key, required this.currentRoute});

  final String currentRoute;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final cartCount = state.cartCount;

        return Material(
          color: AppColors.white,
          elevation: 0,
          child: Container(
            height: preferredSize.height,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: ContentContainer(
              child: Row(
                children: [
                  InkWell(
                    onTap: () => _go(context, AppRoutes.home, currentRoute),
                    child: const AppLogo(),
                  ),
                  const Spacer(),
                  if (isDesktop) ...[
                    ...mainNavItems.map((item) => _NavLink(
                          item: item,
                          selected: item.route == currentRoute,
                          badgeCount:
                              item.route == AppRoutes.cart ? cartCount : 0,
                          onTap: () => _go(context, item.route, currentRoute),
                        )),
                    if (state.isAdmin) ...[
                      const SizedBox(width: AppSpacing.md),
                      FilledButton.tonalIcon(
                        onPressed: () => _go(context, AppRoutes.admin, currentRoute),
                        icon: const Icon(Icons.admin_panel_settings_rounded, size: 18),
                        label: const Text('Admin Panel'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.paleSage,
                          foregroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                        ),
                      ),
                    ],
                  ] else ...[
                    IconButton(
                      tooltip: 'Cart',
                      icon: Badge(
                        isLabelVisible: cartCount > 0,
                        backgroundColor: AppColors.accent,
                        label: Text('$cartCount', style: const TextStyle(fontWeight: FontWeight.bold)),
                        child: const Icon(Icons.shopping_cart_outlined),
                      ),
                      onPressed: () =>
                          _go(context, AppRoutes.cart, currentRoute),
                    ),
                    IconButton(
                      icon: const Icon(Icons.menu_rounded),
                      onPressed: () => Scaffold.of(context).openEndDrawer(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.item,
    required this.selected,
    required this.badgeCount,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Material(
        color: selected ? AppColors.softSage : Colors.transparent,
        borderRadius: AppRadius.pillRadius,
        child: InkWell(
          borderRadius: AppRadius.pillRadius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Badge(
              isLabelVisible: badgeCount > 0,
              backgroundColor: AppColors.accent,
              label: Text('$badgeCount', style: const TextStyle(fontWeight: FontWeight.bold)),
              offset: const Offset(10, -6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    size: 18,
                    color: selected ? AppColors.primary : AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    item.label,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: selected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Drawer used on mobile/tablet.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.currentRoute});

  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.white,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: AppLogo(),
            ),
            const Divider(),
            ...mainNavItems.map((item) {
              final selected = item.route == currentRoute;
              final count = item.route == AppRoutes.cart
                  ? AppState.instance.cartCount
                  : 0;
              return ListTile(
                leading: Icon(item.icon,
                    color: selected ? AppColors.primary : AppColors.textSecondary),
                title: Text(item.label,
                    style: AppTextStyles.labelMedium.copyWith(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary)),
                trailing: count > 0
                    ? Badge(label: Text('$count'))
                    : null,
                selected: selected,
                selectedTileColor: AppColors.lightGreen,
                onTap: () {
                  Navigator.of(context).pop();
                  _go(context, item.route, currentRoute);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
