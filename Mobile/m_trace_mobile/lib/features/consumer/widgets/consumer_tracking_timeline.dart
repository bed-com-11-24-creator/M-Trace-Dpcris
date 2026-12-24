import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/consumer/models/consumer_models.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';

class ConsumerTrackingTimeline extends StatelessWidget {
  const ConsumerTrackingTimeline({
    required this.parcel,
    super.key,
  });

  final Parcel parcel;

  List<TrackingStageItem> _buildStages() {
    final activeIndex = switch (parcel.status) {
      ParcelStatus.registered => 0,
      ParcelStatus.inTransit => 2,
      ParcelStatus.atHub => 3,
      ParcelStatus.outForDelivery => 3,
      ParcelStatus.delivered => 4,
      ParcelStatus.delayed => 2,
      ParcelStatus.flagged => 2,
    };

    final event0 = parcel.events.isNotEmpty ? parcel.events.first : null;
    final eventLast = parcel.events.length > 1 ? parcel.events.last : null;

    return [
      TrackingStageItem(
        title: 'Parcel Registration',
        subtitle: 'Parcel logged at origin courier counter with tracking label.',
        isCompleted: activeIndex >= 0,
        isCurrent: activeIndex == 0,
        timestamp: event0?.timestamp ?? parcel.registeredAt,
        location: event0?.location ?? parcel.origin,
      ),
      TrackingStageItem(
        title: 'Collection',
        subtitle: 'Seal checked and parcel collected into dispatch manifest.',
        isCompleted: activeIndex >= 1,
        isCurrent: activeIndex == 1,
        timestamp: activeIndex >= 1
            ? parcel.registeredAt.add(const Duration(hours: 3))
            : null,
        location: parcel.origin,
      ),
      TrackingStageItem(
        title: 'In Transit',
        subtitle: parcel.status == ParcelStatus.flagged
            ? 'Hold flagged during transit compliance check.'
            : parcel.status == ParcelStatus.delayed
                ? 'Shipment delayed en route to sorting hub.'
                : 'Transporting along regional corridor to destination.',
        isCompleted: activeIndex >= 2,
        isCurrent: activeIndex == 2,
        timestamp: activeIndex >= 2 ? eventLast?.timestamp : null,
        location: activeIndex >= 2 ? (eventLast?.location ?? 'Transit Corridor') : null,
      ),
      TrackingStageItem(
        title: 'Arrival at Destination Hub',
        subtitle: 'Sorted and prepared for final recipient handover.',
        isCompleted: activeIndex >= 3,
        isCurrent: activeIndex == 3,
        timestamp: activeIndex >= 3 ? eventLast?.timestamp : null,
        location: activeIndex >= 3 ? parcel.destination : null,
      ),
      TrackingStageItem(
        title: 'Delivery',
        subtitle: 'Confirmed handover to recipient.',
        isCompleted: activeIndex >= 4,
        isCurrent: activeIndex == 4,
        timestamp: activeIndex >= 4 ? eventLast?.timestamp : null,
        location: activeIndex >= 4 ? parcel.destination : null,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final stages = _buildStages();
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        for (var i = 0; i < stages.length; i++) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: stages[i].isCurrent
                            ? AppColors.primaryRed
                            : stages[i].isCompleted
                                ? AppColors.success
                                : AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: stages[i].isCurrent
                              ? AppColors.accentYellow
                              : stages[i].isCompleted
                                  ? AppColors.success
                                  : AppColors.borderStrong,
                          width: stages[i].isCurrent ? 2.5 : 1.5,
                        ),
                      ),
                      child: Icon(
                        stages[i].isCompleted
                            ? Icons.check
                            : Icons.circle_outlined,
                        size: 16,
                        color: stages[i].isCompleted
                            ? AppColors.white
                            : AppColors.textMuted,
                      ),
                    ),
                    if (i < stages.length - 1)
                      Expanded(
                        child: Container(
                          width: 2.5,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: stages[i].isCompleted
                              ? AppColors.success
                              : AppColors.border,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < stages.length - 1 ? AppSpacing.lg : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                stages[i].title,
                                style: textTheme.titleSmall?.copyWith(
                                  color: stages[i].isCurrent
                                      ? AppColors.primaryRed
                                      : stages[i].isCompleted
                                          ? AppColors.textPrimary
                                          : AppColors.textMuted,
                                ),
                              ),
                            ),
                            if (stages[i].isCurrent)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accentYellowSoft,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.accentYellowBorder,
                                  ),
                                ),
                                child: Text(
                                  'Current',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.accentYellowDark,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stages[i].subtitle,
                          style: textTheme.bodySmall,
                        ),
                        if (stages[i].location != null ||
                            stages[i].timestamp != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (stages[i].location != null)
                                stages[i].location!,
                              if (stages[i].timestamp != null)
                                Formatters.formatDateTime(stages[i].timestamp!),
                            ].join(' | '),
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
