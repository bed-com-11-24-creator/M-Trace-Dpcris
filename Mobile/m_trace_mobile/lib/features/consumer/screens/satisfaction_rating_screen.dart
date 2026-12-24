import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/features/consumer/widgets/star_rating_bar.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class SatisfactionRatingScreen extends ConsumerStatefulWidget {
  const SatisfactionRatingScreen({super.key});

  @override
  ConsumerState<SatisfactionRatingScreen> createState() =>
      _SatisfactionRatingScreenState();
}

class _SatisfactionRatingScreenState
    extends ConsumerState<SatisfactionRatingScreen> {
  final _commentController = TextEditingController();
  int _selectedStars = 5;
  String? _selectedCode;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _saveRating() {
    if (_selectedCode == null) {
      return;
    }
    ref.read(consumerProvider.notifier).submitRating(
          trackingCode: _selectedCode!,
          stars: _selectedStars,
          comment: _commentController.text,
        );
    _commentController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Rating saved for $_selectedCode ($_selectedStars stars, simulated).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(consumerProvider);
    final delivered = state.parcels
        .where((parcel) => parcel.status == ParcelStatus.delivered)
        .toList();

    _selectedCode ??= delivered.isNotEmpty ? delivered.first.trackingCode : null;

    return AppScaffold(
      appBar: AppBar(title: const Text('Satisfaction Ratings')),
      maxWidth: 720,
      body: delivered.isEmpty
          ? const EmptyStateView(
              title: 'No delivered parcels yet',
              message: 'Once a parcel is delivered, you can rate the service here.',
              icon: Icons.star_outline,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Rate a Delivered Parcel',
                        subtitle:
                            'Share delivery feedback to improve courier service standards.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCode,
                        isExpanded: true,
                        items: delivered
                            .map(
                              (parcel) => DropdownMenuItem<String>(
                                value: parcel.trackingCode,
                                child: Text(
                                  '${parcel.trackingCode} - ${parcel.courierName}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _selectedCode = value),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: StarRatingBar(
                          rating: _selectedStars,
                          onChanged: (stars) =>
                              setState(() => _selectedStars = stars),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Feedback Comment (Optional)',
                        hintText: 'Share comments on timeliness and parcel care',
                        controller: _commentController,
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: 'Submit Rating',
                        icon: Icons.check_circle_outline,
                        onPressed: _saveRating,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Submitted Ratings',
                  subtitle: 'Ratings recorded during this simulated session.',
                ),
                const SizedBox(height: AppSpacing.sm),
                if (state.ratings.isEmpty)
                  const AppCard(
                    child: EmptyStateView(
                      title: 'No ratings submitted yet',
                      message: 'Your feedback history will appear here.',
                    ),
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < state.ratings.length; i++) ...[
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      state.ratings[i].trackingCode,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: AppColors.primaryRed,
                                          ),
                                    ),
                                  ),
                                  StatusBadge(
                                    label: '${state.ratings[i].stars} / 5',
                                    tone: StatusBadgeTone.warning,
                                    icon: Icons.star,
                                  ),
                                ],
                              ),
                              if (state.ratings[i].comment.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  state.ratings[i].comment,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                Formatters.formatDateTime(
                                  state.ratings[i].submittedAt,
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (i < state.ratings.length - 1)
                          const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
              ],
            ),
    );
  }
}
