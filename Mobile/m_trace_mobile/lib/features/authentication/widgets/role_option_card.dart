import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/constants/app_strings.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/shared/models/user_role.dart';
import 'package:m_trace_mobile/shared/widgets/app_button.dart';
import 'package:m_trace_mobile/shared/widgets/app_card.dart';
import 'package:m_trace_mobile/shared/widgets/status_badge.dart';

class RoleOptionCard extends StatelessWidget {
  const RoleOptionCard({
    required this.role,
    required this.title,
    required this.description,
    required this.icon,
    required this.moduleCountLabel,
    required this.isSelected,
    required this.isLoading,
    required this.onTap,
    super.key,
  });

  final UserRole role;
  final String title;
  final String description;
  final IconData icon;
  final String moduleCountLabel;
  final bool isSelected;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: isLoading ? null : onTap,
      borderColor: isSelected ? AppColors.primaryRed : AppColors.border,
      borderWidth: isSelected ? 1.8 : 1,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryRed
                      : AppColors.primaryRedSoft,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.accentYellow
                        : AppColors.primaryRedBorder,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? AppColors.white : AppColors.primaryRed,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      role.shortLabel,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            description,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              StatusBadge(
                label: moduleCountLabel,
                tone: isSelected
                    ? StatusBadgeTone.warning
                    : StatusBadgeTone.neutral,
              ),
              const StatusBadge(
                label: AppStrings.simulatedLabel,
                tone: StatusBadgeTone.primary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: AppStrings.enterWorkspace,
            onPressed: onTap,
            isLoading: isLoading,
            icon: Icons.arrow_forward,
          ),
        ],
      ),
    );
  }
}
