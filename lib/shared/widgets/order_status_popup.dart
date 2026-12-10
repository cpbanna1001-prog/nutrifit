import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_state.dart';
import '../../models/order.dart';
import 'app_button.dart';

/// Service managing real-time and simulated order status pop-up notifications.
class OrderNotificationService {
  OrderNotificationService._();
  static final OrderNotificationService instance = OrderNotificationService._();

  final Set<String> _notifiedTransitions = <String>{};
  bool _isDialogVisible = false;

  /// Trigger a pop-up notification when an order's status changes.
  void notifyStatusChange({
    required Order order,
    required OrderStatus newStatus,
    OrderStatus? previousStatus,
  }) {
    // Pop-up notifications are exclusively for customers on customer pages
    if (AppState.instance.isAdmin) {
      return;
    }

    final transitionKey = '${order.orderId}_${newStatus.name}';
    if (_notifiedTransitions.contains(transitionKey)) {
      return;
    }
    _notifiedTransitions.add(transitionKey);

    // Show floating snackbar banner as well
    _showFloatingBanner(order, newStatus);

    // Show in-app modal popup
    final context = AppRoutes.navigatorKey.currentContext;
    if (context != null && context.mounted) {
      showStatusPopup(
        context: context,
        order: order,
        status: newStatus,
        previousStatus: previousStatus,
      );
    }
  }

  /// Show floating banner notification via ScaffoldMessenger
  void _showFloatingBanner(Order order, OrderStatus status) {
    final messenger = AppRoutes.scaffoldMessengerKey.currentState;
    if (messenger == null) return;

    final isOutForDelivery = status == OrderStatus.outForDelivery;
    final isDelivered = status == OrderStatus.completed;

    final title = isOutForDelivery
        ? '🚚 Order ${order.orderId} is Out for Delivery!'
        : isDelivered
            ? '🎉 Order ${order.orderId} Delivered!'
            : '📦 Order ${order.orderId}: ${status.label}';

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        backgroundColor: AppColors.deepForest,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppSpacing.lg),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.fieldRadius,
          side: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        content: Row(
          children: [
            Icon(
              isOutForDelivery
                  ? Icons.delivery_dining_rounded
                  : isDelivered
                      ? Icons.check_circle_rounded
                      : Icons.info_outline_rounded,
              color: isDelivered ? AppColors.success : AppColors.accent,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    isOutForDelivery
                        ? 'Arriving in about 10 minutes.'
                        : isDelivered
                            ? 'Delivered to your address. Enjoy your meal!'
                            : status.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.white.withValues(alpha: 0.85),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: isDelivered ? 'Review' : 'Track',
          textColor: AppColors.accent,
          onPressed: () {
            final nav = AppRoutes.navigatorKey.currentState;
            if (nav != null) {
              nav.pushNamed(AppRoutes.tracking, arguments: order.orderId);
            }
          },
        ),
      ),
    );
  }

  /// Show the modal pop-up dialog
  Future<void> showStatusPopup({
    required BuildContext context,
    required Order order,
    required OrderStatus status,
    OrderStatus? previousStatus,
  }) async {
    // Never show pop-up when viewing admin panel routes
    final currentRoute = ModalRoute.of(context)?.settings.name;
    if (currentRoute != null && currentRoute.startsWith('/admin')) {
      return;
    }

    if (_isDialogVisible) return;
    _isDialogVisible = true;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => OrderStatusPopupDialog(
          order: order,
          status: status,
          previousStatus: previousStatus,
        ),
      );
    } finally {
      _isDialogVisible = false;
    }
  }

  /// Preview / Demo the pop-up notification with either a provided order or mock order
  void previewNotification({
    required BuildContext context,
    required OrderStatus status,
    Order? order,
  }) {
    final effectiveOrder = order ??
        AppState.instance.currentUserOrders.firstOrNull ??
        _createMockOrder(status);

    showStatusPopup(
      context: context,
      order: effectiveOrder,
      status: status,
    );
  }

  Order _createMockOrder(OrderStatus status) {
    return Order(
      docId: 'demo-doc',
      orderId: 'NF1024',
      userId: AppState.instance.currentUser?.id ?? 'demo-user',
      customerName: AppState.instance.currentUser?.name ?? 'Alex Morgan',
      phone: '9876543210',
      address: '221B Baker Street, Green Park, New Delhi',
      instructions: 'Please ring the bell and leave at door',
      paymentMethod: 'UPI',
      items: const [],
      subtotal: 420.0,
      deliveryCharge: 40.0,
      total: 460.0,
      status: status,
      createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
    );
  }
}

/// Rich interactive pop-up modal dialog for order status updates.
class OrderStatusPopupDialog extends StatefulWidget {
  const OrderStatusPopupDialog({
    super.key,
    required this.order,
    required this.status,
    this.previousStatus,
  });

  final Order order;
  final OrderStatus status;
  final OrderStatus? previousStatus;

  @override
  State<OrderStatusPopupDialog> createState() => _OrderStatusPopupDialogState();
}

class _OrderStatusPopupDialogState extends State<OrderStatusPopupDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.status;
    final order = widget.order;

    final isOutForDelivery = status == OrderStatus.outForDelivery;
    final isDelivered = status == OrderStatus.completed;
    final isPacked = status == OrderStatus.packed;

    final Color themeColor = isOutForDelivery
        ? AppColors.primary
        : isDelivered
            ? AppColors.success
            : isPacked
                ? AppColors.secondary
                : AppColors.accent;

    final IconData statusIcon = isOutForDelivery
        ? Icons.delivery_dining_rounded
        : isDelivered
            ? Icons.check_circle_rounded
            : isPacked
                ? Icons.inventory_2_rounded
                : Icons.receipt_long_rounded;

    final String badgeLabel = isOutForDelivery
        ? 'OUT FOR DELIVERY'
        : isDelivered
            ? 'ORDER DELIVERED'
            : isPacked
                ? 'PACKED & READY'
                : 'ORDER PLACED';

    final String title = isOutForDelivery
        ? 'Your Order is on the Way! 🚚'
        : isDelivered
            ? 'Order Delivered! 🎉'
            : isPacked
                ? 'Meal Packed Fresh! 📦'
                : 'Order Confirmed! 📋';

    final String message = isOutForDelivery
        ? 'Great news! Our delivery partner has picked up your healthy meal for order #${order.orderId} and is heading towards your location.'
        : isDelivered
            ? 'Your NutriFit order #${order.orderId} has been successfully delivered. We hope you enjoy every healthy, nutritious bite!'
            : isPacked
                ? 'Your order #${order.orderId} has been carefully prepared and packaged with fresh ingredients.'
                : 'We have received your order #${order.orderId} and our kitchen has begun preparation.';

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: AppRadius.largeRadius,
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepForest.withValues(alpha: 0.18),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
              border: Border.all(
                color: themeColor.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: AppRadius.largeRadius,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  // Header Banner
                  Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xxl,
                      AppSpacing.xl,
                      AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          themeColor.withValues(alpha: 0.15),
                          themeColor.withValues(alpha: 0.04),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Column(
                      children: [
                        // Icon with halo rings
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 86,
                              height: 86,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: themeColor.withValues(alpha: 0.12),
                              ),
                            ),
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: themeColor,
                                boxShadow: [
                                  BoxShadow(
                                    color: themeColor.withValues(alpha: 0.4),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                statusIcon,
                                color: AppColors.white,
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Pill Tag
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: themeColor.withValues(alpha: 0.14),
                            borderRadius: AppRadius.pillRadius,
                            border: Border.all(
                              color: themeColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            badgeLabel,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: themeColor,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.titleLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Content Body
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.md,
                    ),
                    child: Column(
                      children: [
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Info highlight card (ETA or Address)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: isOutForDelivery
                                ? AppColors.paleSage
                                : isDelivered
                                    ? AppColors.lightGreen
                                    : AppColors.background,
                            borderRadius: AppRadius.fieldRadius,
                            border: Border.all(
                              color: themeColor.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isOutForDelivery
                                    ? Icons.timer_outlined
                                    : isDelivered
                                        ? Icons.home_outlined
                                        : Icons.info_outline_rounded,
                                color: themeColor,
                                size: 24,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isOutForDelivery
                                          ? 'Estimated Arrival'
                                          : isDelivered
                                              ? 'Delivered To'
                                              : 'Order Total',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      isOutForDelivery
                                          ? 'Arriving in ~10 minutes'
                                          : isDelivered
                                              ? (order.address.isNotEmpty
                                                  ? order.address
                                                  : 'Your saved address')
                                              : Formatters.currency(order.total),
                                      style: AppTextStyles.labelLarge.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Order Summary Box
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: AppRadius.fieldRadius,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Order #${order.orderId}',
                                style: AppTextStyles.labelMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                Formatters.currency(order.total),
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Actions
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xl,
                      AppSpacing.xl,
                    ),
                    child: Column(
                      children: [
                        AppButton(
                          label: isOutForDelivery
                              ? 'TRACK LIVE ORDER'
                              : isDelivered
                                  ? 'RATE & REVIEW MEAL'
                                  : 'VIEW ORDER DETAILS',
                          fullWidth: true,
                          onPressed: () {
                            Navigator.of(context).pop();
                            if (isDelivered) {
                              Navigator.of(context).pushNamed(
                                AppRoutes.tracking,
                                arguments: order.orderId,
                              );
                            } else {
                              Navigator.of(context).pushNamed(
                                AppRoutes.tracking,
                                arguments: order.orderId,
                              );
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            isDelivered ? 'Close' : 'Dismiss',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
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
