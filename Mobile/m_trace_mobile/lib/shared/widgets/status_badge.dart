import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';

enum StatusBadgeTone {
  primary,
  warning,
  success,
  error,
  neutral,
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    super.key,
    this.tone = StatusBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final StatusBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, border) = switch (tone) {
      StatusBadgeTone.primary => (
          AppColors.primaryRedSoft,
          AppColors.primaryRedDark,
          AppColors.primaryRedBorder,
        ),
      StatusBadgeTone.warning => (
          AppColors.accentYellowSoft,
          AppColors.accentYellowDark,
          AppColors.accentYellowBorder,
        ),
      StatusBadgeTone.success => (
          AppColors.successSoft,
          AppColors.success,
          AppColors.success.withValues(alpha: 0.25),
        ),
      StatusBadgeTone.error => (
          AppColors.errorSoft,
          AppColors.error,
          AppColors.primaryRedBorder,
        ),
      StatusBadgeTone.neutral => (
          AppColors.neutralSoft,
          AppColors.neutral,
          AppColors.border,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: AppSpacing.xxs + 1,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: AppSpacing.xxs),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
