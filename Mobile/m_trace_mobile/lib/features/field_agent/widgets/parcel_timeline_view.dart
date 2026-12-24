import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/shared/models/parcel_event.dart';

class ParcelTimelineView extends StatelessWidget {
  const ParcelTimelineView({
    required this.events,
    super.key,
  });

  final List<ParcelEvent> events;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reversed = events.reversed.toList();

    return Column(
      children: [
        for (var i = 0; i < reversed.length; i++) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        color: i == 0
                            ? AppColors.primaryRed
                            : AppColors.accentYellow,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (i == 0
                                    ? AppColors.primaryRed
                                    : AppColors.accentYellowDark)
                                .withValues(alpha: 0.25),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    if (i < reversed.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: AppColors.border,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < reversed.length - 1 ? AppSpacing.md : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reversed[i].title,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${reversed[i].location} | ${Formatters.formatDateTime(reversed[i].timestamp)}',
                          style: textTheme.bodySmall,
                        ),
                        Text(
                          'Recorded by: ${reversed[i].recordedBy}',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        if (reversed[i].notes != null &&
                            reversed[i].notes!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            reversed[i].notes!,
                            style: textTheme.bodyMedium,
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
