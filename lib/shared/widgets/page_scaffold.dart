import 'package:flutter/material.dart';
import '../../core/utils/responsive.dart';
import 'app_navbar.dart';
import 'footer.dart';

/// Standard layout for every logged-in/public page:
/// navbar + scrollable content + footer (+ drawer on small screens).
/// Auth gating happens at the route level (see AppRoutes.onGenerateRoute),
/// so pages built on this shell can assume the visitor is already allowed.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.currentRoute,
    required this.child,
    this.showFooter = true,
  });

  final String currentRoute;
  final Widget child;
  final bool showFooter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: Responsive.isDesktop(context)
          ? null
          : AppDrawer(currentRoute: currentRoute),
      body: SafeArea(
        child: Column(
          children: [
            Builder(
              builder: (ctx) => AppNavbar(currentRoute: currentRoute),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          minHeight: MediaQuery.sizeOf(context).height * 0.6),
                      child: child,
                    ),
                    if (showFooter) const Footer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
