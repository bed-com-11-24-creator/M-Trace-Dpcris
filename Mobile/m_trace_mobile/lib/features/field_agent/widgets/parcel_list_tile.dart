import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/app_card.dart';
import 'package:m_trace_mobile/shared/widgets/parcel_status_badge.dart';
import 'package:m_trace_mobile/shared/widgets/status_badge.dart';

class ParcelListTile extends StatelessWidget {
  const ParcelListTile({
    required this.parcel,
    required this.onTap,
    super.key,
  });

  final Parcel parcel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  parcel.trackingCode,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.primaryRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ParcelStatusBadge(status: parcel.status),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(
                Icons.route_outlined,
                size: 16,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Text(
                  '${parcel.origin} to ${parcel.destination}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Recipient: ${parcel.recipientName} | ${parcel.serviceType.label} | ${Formatters.formatWeightKg(parcel.weightKg)}',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text(
                'Registered ${Formatters.formatDate(parcel.registeredAt)}',
                style: textTheme.labelSmall,
              ),
              const Spacer(),
              if (parcel.isPendingSync)
                const StatusBadge(
                  label: 'Pending Sync',
                  tone: StatusBadgeTone.warning,
                  icon: Icons.cloud_upload_outlined,
                )
              else
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                  size: 20,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
