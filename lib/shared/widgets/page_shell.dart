import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/responsive.dart';
import 'page_scaffold.dart';
import 'section_header.dart';

/// Standard layout for logged-in user pages: navbar + centered content with
/// an optional title, then footer.
class PageShell extends StatelessWidget {
  const PageShell({
    super.key,
    required this.route,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
  });

  final String route;
  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      currentRoute: route,
      child: ContentContainer(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xxl),
              if (title != null) ...[
                SectionHeader(title: title!, subtitle: subtitle, trailing: trailing),
                const SizedBox(height: AppSpacing.xl),
              ],
              child,
              const SizedBox(height: AppSpacing.x5l),
            ],
          ),
        ),
      ),
    );
  }
}
