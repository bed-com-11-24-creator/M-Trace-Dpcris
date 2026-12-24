import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/features/consumer/screens/identity_verification_screen.dart';
import 'package:m_trace_mobile/features/consumer/widgets/consumer_tracking_timeline.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class ConsumerParcelDetailScreen extends ConsumerWidget {
  const ConsumerParcelDetailScreen({
    required this.trackingCode,
    super.key,
  });

  final String trackingCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(consumerProvider);
    if (!state.isIdentityVerified) {
      return IdentityVerificationScreen(nextTrackingCode: trackingCode);
    }

    final parcel = state.findParcel(trackingCode);
    if (parcel == null) {
      return AppScaffold(
        appBar: AppBar(title: const Text('Parcel Details')),
        body: ErrorStateView(
          title: 'Parcel not found',
          message: 'No simulated parcel matched $trackingCode.',
          retryLabel: 'My Parcels',
          onRetry: () => context.go(AppRoutes.consumerParcels),
        ),
      );
    }

    return AppScaffold(
      appBar: AppBar(title: const Text('Private Parcel Details')),
      maxWidth: 780,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    ParcelStatusBadge(status: parcel.status),
                    const StatusBadge(
                      label: 'Identity Verified',
                      tone: StatusBadgeTone.success,
                      icon: Icons.verified_user_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  parcel.trackingCode,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.primaryRed,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                _RowItem(label: 'Sender', value: parcel.senderName),
                _RowItem(label: 'Sender Phone', value: parcel.senderPhone),
                _RowItem(label: 'Recipient', value: parcel.recipientName),
                _RowItem(label: 'Recipient Phone', value: parcel.recipientPhone),
                _RowItem(label: 'Origin', value: parcel.origin),
                _RowItem(label: 'Destination', value: parcel.destination),
                _RowItem(label: 'Courier', value: parcel.courierName),
                _RowItem(label: 'Service Type', value: parcel.serviceType.label),
                _RowItem(
                  label: 'Weight',
                  value: Formatters.formatWeightKg(parcel.weightKg),
                ),
                _RowItem(
                  label: 'Declared Value',
                  value: Formatters.formatMwk(parcel.declaredValueMwk),
                ),
                _RowItem(label: 'Description', value: parcel.description),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Tracking Timeline',
                  subtitle: 'Full shipment journey from origin to handover.',
                ),
                const SizedBox(height: AppSpacing.md),
                ConsumerTrackingTimeline(parcel: parcel),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                label: 'Report an Issue',
                icon: Icons.report_problem_outlined,
                fullWidth: false,
                onPressed: () => context.push(
                  '${AppRoutes.consumerComplaints}?code=${parcel.trackingCode}',
                ),
              ),
              if (parcel.status == ParcelStatus.delivered)
                AppButton(
                  label: 'Rate Delivery',
                  icon: Icons.star_outline,
                  variant: AppButtonVariant.secondary,
                  fullWidth: false,
                  onPressed: () => context.push(AppRoutes.consumerRatings),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 126,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
