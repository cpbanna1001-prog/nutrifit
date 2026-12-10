import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../theme/app_spacing.dart';

enum ScreenType { mobile, tablet, desktop }

class Responsive {
  Responsive._();

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;

  static ScreenType of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < mobileBreakpoint) return ScreenType.mobile;
    if (width < tabletBreakpoint) return ScreenType.tablet;
    return ScreenType.desktop;
  }

  static bool isMobile(BuildContext c) => of(c) == ScreenType.mobile;
  static bool isTablet(BuildContext c) => of(c) == ScreenType.tablet;
  static bool isDesktop(BuildContext c) => of(c) == ScreenType.desktop;

  /// Pick a value based on screen size.
  static T value<T>(BuildContext context,
      {required T mobile, T? tablet, required T desktop}) {
    switch (of(context)) {
      case ScreenType.mobile:
        return mobile;
      case ScreenType.tablet:
        return tablet ?? desktop;
      case ScreenType.desktop:
        return desktop;
    }
  }

  /// Horizontal page padding.
  static double pagePadding(BuildContext context) => value(context,
      mobile: AppSpacing.lg, tablet: AppSpacing.x3l, desktop: AppSpacing.x4l);

  /// Grid columns for food cards: 1 / 2-3 / 3-4.
  static int foodGridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < mobileBreakpoint) return 1;
    if (width < 800) return 2;
    if (width < tabletBreakpoint) return 3;
    return 4;
  }
}

/// Centers content and limits its width on large screens.
class ContentContainer extends StatelessWidget {
  const ContentContainer({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
        child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(horizontal: Responsive.pagePadding(context)),
          child: child,
        ),
      ),
    );
  }
}
