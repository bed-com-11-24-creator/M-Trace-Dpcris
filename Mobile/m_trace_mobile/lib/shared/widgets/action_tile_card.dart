import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/shared/widgets/app_card.dart';
import 'package:m_trace_mobile/shared/widgets/status_badge.dart';

class ActionTileCard extends StatelessWidget {
  const ActionTileCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    super.key,
    this.badgeText,
    this.isPrimary = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final String? badgeText;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: onTap,
      backgroundColor: isPrimary ? AppColors.primaryRed : AppColors.white,
      borderColor: isPrimary ? AppColors.primaryRedDark : AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isPrimary
                      ? AppColors.white.withValues(alpha: 0.16)
                      : AppColors.primaryRedSoft,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: isPrimary
                        ? AppColors.accentYellow
                        : AppColors.primaryRedBorder,
                  ),
                ),
                child: Icon(
                  icon,
                  color: isPrimary ? AppColors.white : AppColors.primaryRed,
                  size: 22,
                ),
              ),
              const Spacer(),
              if (badgeText != null)
                StatusBadge(
                  label: badgeText!,
                  tone: StatusBadgeTone.warning,
                )
              else
                Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: isPrimary
                      ? AppColors.white.withValues(alpha: 0.85)
                      : AppColors.textMuted,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: isPrimary ? AppColors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: isPrimary
                  ? AppColors.white.withValues(alpha: 0.88)
                  : AppColors.textSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
