import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/app_state.dart';
import '../../../shared/widgets/app_actions.dart';
import '../../../shared/widgets/app_logo.dart';

class _AdminNavItem {
  const _AdminNavItem(this.label, this.route, this.icon);
  final String label;
  final String route;
  final IconData icon;
}

const List<_AdminNavItem> _adminNav = [
  _AdminNavItem('Dashboard', AppRoutes.admin, Icons.dashboard_outlined),
  _AdminNavItem('Menu Management', AppRoutes.adminMenu, Icons.restaurant_menu_outlined),
  _AdminNavItem('Orders', AppRoutes.adminOrders, Icons.receipt_long_outlined),
  _AdminNavItem('Users', AppRoutes.adminUsers, Icons.people_outline_rounded),
  _AdminNavItem('Reviews', AppRoutes.adminReviews, Icons.star_outline_rounded),
  _AdminNavItem('Settings', AppRoutes.adminSettings, Icons.settings_outlined),
];

/// Layout for every admin page: sidebar on desktop, drawer on mobile/tablet.
class AdminScaffold extends StatelessWidget {
  const AdminScaffold({
    super.key,
    required this.currentRoute,
    required this.title,
    required this.child,
    this.actions = const [],
  });

  final String currentRoute;
  final String title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final content = SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? AppSpacing.x3l : AppSpacing.lg),
      child: SizedBox(width: double.infinity, child: child),
    );

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(width: 260, child: _Sidebar(currentRoute: currentRoute)),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 72,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.x3l),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border:
                          Border(bottom: BorderSide(color: AppColors.border)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                            child: Text(title,
                                style: AppTextStyles.headlineMedium)),
                        ...actions,
                      ],
                    ),
                  ),
                  Expanded(child: content),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [...actions, const SizedBox(width: AppSpacing.sm)],
      ),
      drawer: Drawer(
        backgroundColor: AppColors.white,
        child: _Sidebar(currentRoute: currentRoute),
      ),
      body: content,
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.currentRoute});

  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppLogo(),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Admin Panel', style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                children: [
                  for (final item in _adminNav)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.fieldRadius),
                        selected: item.route == currentRoute,
                        selectedTileColor: AppColors.lightGreen,
                        leading: Icon(item.icon,
                            color: item.route == currentRoute
                                ? AppColors.primary
                                : AppColors.textSecondary),
                        title: Text(item.label,
                            style: AppTextStyles.labelMedium.copyWith(
                                color: item.route == currentRoute
                                    ? AppColors.primary
                                    : AppColors.textPrimary)),
                        onTap: () {
                          if (Scaffold.of(context).isDrawerOpen) {
                            Navigator.of(context).pop();
                          }
                          if (item.route != currentRoute) {
                            Navigator.of(context)
                                .pushReplacementNamed(item.route);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: AppRadius.fieldRadius),
                leading: const Icon(Icons.storefront_outlined, color: AppColors.primary),
                title: Text('Customer View', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                subtitle: const Text('Visit live website', style: TextStyle(fontSize: 11)),
                onTap: () => Navigator.of(context).pushReplacementNamed(AppRoutes.home),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ListTile(
                shape:
                    RoundedRectangleBorder(borderRadius: AppRadius.fieldRadius),
                leading: const Icon(Icons.logout_rounded,
                    color: AppColors.error),
                title: Text('Logout',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.error)),
                subtitle: Text(AppState.instance.currentUser?.email ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall),
                onTap: () async {
                  final ok = await confirmDialog(context,
                      title: 'Logout?',
                      message: 'You will be signed out of the admin panel.',
                      confirmLabel: 'Logout');
                  if (!context.mounted || !ok) return;
                  performLogout(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
