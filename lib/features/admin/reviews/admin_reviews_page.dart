import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/app_state.dart';
import '../../../shared/widgets/app_actions.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/responsive_grid.dart';
import '../../../shared/widgets/review_card.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/stat_card.dart';

class AdminReviewsPage extends StatelessWidget {
  const AdminReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final reviews = state.reviews;
        String fmt(double v) => reviews.isEmpty ? '–' : v.toStringAsFixed(1);

        return AdminScaffold(
          currentRoute: AppRoutes.adminReviews,
          title: 'Reviews',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ResponsiveGrid(
                minItemWidth: 220,
                maxColumns: 4,
                children: [
                  StatCard(
                      icon: Icons.rate_review_rounded,
                      label: 'Total Reviews',
                      value: '${reviews.length}'),
                  StatCard(
                      icon: Icons.star_rounded,
                      label: 'Overall Rating',
                      value: fmt(state.averageOverall)),
                  StatCard(
                      icon: Icons.restaurant_rounded,
                      label: 'Food Quality',
                      value: fmt(state.averageFoodQuality)),
                  StatCard(
                      icon: Icons.support_agent_rounded,
                      label: 'Service',
                      value: fmt(state.averageService)),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              if (reviews.isEmpty)
                const EmptyState(
                  icon: Icons.rate_review_outlined,
                  title: 'No reviews yet',
                  message: 'Customer reviews will appear here after orders are completed.',
                )
              else
                for (final r in reviews) ...[
                  ReviewCard(
                    review: r,
                    onDelete: () async {
                      final ok = await confirmDialog(context,
                          title: 'Delete review?',
                          message: 'This review will be removed permanently.',
                          confirmLabel: 'Delete');
                      if (ok) state.deleteReview(r.id);
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
            ],
          ),
        );
      },
    );
  }
}
