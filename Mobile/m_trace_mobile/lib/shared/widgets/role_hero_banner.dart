import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/shared/widgets/app_card.dart';
import 'package:m_trace_mobile/shared/widgets/status_badge.dart';

class RoleHeroBanner extends StatelessWidget {
  const RoleHeroBanner({
    required this.title,
    required this.subtitle,
    super.key,
    this.badgeLabel,
    this.badgeTone = StatusBadgeTone.warning,
    this.footer,
  });

  final String title;
  final String subtitle;
  final String? badgeLabel;
  final StatusBadgeTone badgeTone;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      backgroundColor: AppColors.primaryRed,
      borderColor: AppColors.primaryRedDark,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.accentYellow,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Spacer(),
              if (badgeLabel != null)
                StatusBadge(
                  label: badgeLabel!,
                  tone: badgeTone,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.white.withValues(alpha: 0.92),
            ),
          ),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}
