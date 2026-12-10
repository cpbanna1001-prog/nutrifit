import 'package:flutter/material.dart';
import '../../data/app_state.dart';
import '../../features/admin/dashboard/admin_dashboard_page.dart';
import '../../features/admin/menu_management/admin_menu_page.dart';
import '../../features/admin/order_management/admin_orders_page.dart';
import '../../features/admin/reviews/admin_reviews_page.dart';
import '../../features/admin/settings/admin_settings_page.dart';
import '../../features/admin/users/admin_users_page.dart';
import '../../features/authentication/forgot_password_page.dart';
import '../../features/authentication/login_page.dart';
import '../../features/authentication/signup_page.dart';
import '../../features/cart/cart_page.dart';
import '../../features/checkout/checkout_page.dart';
import '../../features/checkout/order_success_page.dart';
import '../../features/food_details/food_details_page.dart';
import '../../features/home/home_page.dart';
import '../../features/landing/landing_page.dart';
import '../../features/menu/menu_page.dart';
import '../../features/nutrition/nutrition_page.dart';
import '../../features/orders/orders_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/reviews/reviews_page.dart';
import '../../features/tracking/tracking_page.dart';

class AppRoutes {
  AppRoutes._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static const String landing = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String menu = '/menu';
  static const String foodDetails = '/food-details';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderSuccess = '/order-success';
  static const String orders = '/orders';
  static const String tracking = '/tracking';
  static const String nutrition = '/nutrition';
  static const String reviews = '/reviews';
  static const String profile = '/profile';

  static const String admin = '/admin';
  static const String adminMenu = '/admin/menu';
  static const String adminOrders = '/admin/orders';
  static const String adminUsers = '/admin/users';
  static const String adminReviews = '/admin/reviews';
  static const String adminSettings = '/admin/settings';

  /// Routes that require a logged-in customer.
  static const Set<String> _userProtected = {
    home,
    menu,
    foodDetails,
    cart,
    checkout,
    orderSuccess,
    orders,
    tracking,
    nutrition,
    reviews,
    profile,
  };

  /// Routes that require a logged-in admin.
  static const Set<String> _adminProtected = {
    admin,
    adminMenu,
    adminOrders,
    adminUsers,
    adminReviews,
    adminSettings,
  };

  static final Map<String, WidgetBuilder> _routes = {
    landing: (_) => const LandingPage(),
    login: (_) => const LoginPage(),
    signup: (_) => const SignUpPage(),
    forgotPassword: (_) => const ForgotPasswordPage(),

    home: (_) => const HomePage(),
    menu: (_) => const MenuPage(),
    foodDetails: (_) => const FoodDetailsPage(),
    cart: (_) => const CartPage(),
    checkout: (_) => const CheckoutPage(),
    orderSuccess: (_) => const OrderSuccessPage(),
    orders: (_) => const OrdersPage(),
    tracking: (_) => const TrackingPage(),
    nutrition: (_) => const NutritionPage(),
    reviews: (_) => const ReviewsPage(),
    profile: (_) => const ProfilePage(),

    admin: (_) => const AdminDashboardPage(),
    adminMenu: (_) => const AdminMenuPage(),
    adminOrders: (_) => const AdminOrdersPage(),
    adminUsers: (_) => const AdminUsersPage(),
    adminReviews: (_) => const AdminReviewsPage(),
    adminSettings: (_) => const AdminSettingsPage(),
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? landing;
    final state = AppState.instance;

    String resolvedName = name;

    if (_adminProtected.contains(name)) {
      if (!state.isLoggedIn) {
        resolvedName = login;
      } else if (!state.isAdmin) {
        resolvedName = home;
      }
    } else if (_userProtected.contains(name)) {
      if (!state.isLoggedIn) {
        resolvedName = login;
      }
    } else if ((name == login || name == signup || name == forgotPassword) &&
        state.isLoggedIn) {
      resolvedName = state.isAdmin ? admin : home;
    }

    final builder = _routes[resolvedName] ?? _routes[landing]!;

    return PageRouteBuilder(
      settings: RouteSettings(name: resolvedName, arguments: settings.arguments),
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }
}
