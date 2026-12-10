import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_state.dart';
import '../../shared/widgets/app_actions.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_dropdown.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/page_shell.dart';
import '../../shared/widgets/rating_widget.dart';
import '../../shared/widgets/review_card.dart';
import '../../shared/widgets/section_header.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key});

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  final _commentController = TextEditingController();
  String? _orderId;
  bool _initialised = false;
  int _overall = 0;
  int _foodQuality = 0;
  int _service = 0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit(String orderId) async {
    if (_overall == 0 || _foodQuality == 0 || _service == 0) {
      showAppSnackBar(
          context, 'Please give a star rating for all three categories.',
          isError: true);
      return;
    }
    await AppState.instance.addReview(
      orderId: orderId,
      overall: _overall,
      foodQuality: _foodQuality,
      service: _service,
      comment: _commentController.text,
    );
    if (!mounted) return;
    _commentController.clear();
    setState(() {
      _overall = 0;
      _foodQuality = 0;
      _service = 0;
      _orderId = null;
    });
    showAppSnackBar(context, 'Thank you for your review!');
  }

  Widget _ratingRow(String label, int value, ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
              width: 120,
              child: Text(label, style: AppTextStyles.labelLarge)),
          RatingWidget(rating: value, onChanged: onChanged),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    if (!_initialised) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) _orderId = args;
      _initialised = true;
    }

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final reviewable = state.reviewableOrders;
        final selectedId = reviewable.any((o) => o.orderId == _orderId)
            ? _orderId
            : (reviewable.isEmpty ? null : reviewable.first.orderId);
        final mine = state.currentUserReviews;
        final myIds = mine.map((r) => r.id).toSet();
        final others =
            state.reviews.where((r) => !myIds.contains(r.id)).take(6).toList();

        return PageShell(
          route: AppRoutes.reviews,
          title: 'Reviews & Ratings',
          subtitle: 'Tell us how your order was.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selectedId == null)
                EmptyState(
                  icon: Icons.rate_review_outlined,
                  title: 'No orders to review yet',
                  message:
                      'You can review an order once it has been marked as completed.',
                  actionLabel: 'View My Orders',
                  onAction: () => Navigator.of(context)
                      .pushReplacementNamed(AppRoutes.orders),
                )
              else
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('How was your order?',
                          style: AppTextStyles.titleLarge),
                      const SizedBox(height: AppSpacing.xl),
                      SizedBox(
                        width: 360,
                        child: AppDropdown<String>(
                          label: 'Order',
                          value: selectedId,
                          items: [
                            for (final o in reviewable)
                              DropdownMenuItem(
                                value: o.orderId,
                                child: Text(
                                    '${o.orderId} · ${Formatters.date(o.createdAt)} · ${Formatters.currency(o.total)}',
                                    overflow: TextOverflow.ellipsis),
                              ),
                          ],
                          onChanged: (v) => setState(() => _orderId = v),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _ratingRow('Overall', _overall,
                          (v) => setState(() => _overall = v)),
                      _ratingRow('Food Quality', _foodQuality,
                          (v) => setState(() => _foodQuality = v)),
                      _ratingRow('Service', _service,
                          (v) => setState(() => _service = v)),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: 'Your Feedback',
                        hint: 'Write your feedback...',
                        controller: _commentController,
                        maxLines: 4,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppButton(
                        label: 'SUBMIT REVIEW',
                        icon: Icons.send_rounded,
                        onPressed: () => _submit(selectedId),
                      ),
                    ],
                  ),
                ),
              if (mine.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.x4l),
                const SectionHeader(title: 'Your Reviews'),
                const SizedBox(height: AppSpacing.lg),
                for (final r in mine) ...[
                  ReviewCard(review: r),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ],
              if (others.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.x3l),
                const SectionHeader(
                    title: 'What Others Say',
                    subtitle: 'Recent reviews from NutriFit customers.'),
                const SizedBox(height: AppSpacing.lg),
                for (final r in others) ...[
                  ReviewCard(review: r),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
