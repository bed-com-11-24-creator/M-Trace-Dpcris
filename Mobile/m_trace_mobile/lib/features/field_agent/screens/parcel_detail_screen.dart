import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/core/utils/responsive.dart';
import 'package:m_trace_mobile/features/field_agent/providers/field_agent_provider.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/parcel_timeline_view.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/simulated_qr_code.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class ParcelDetailScreen extends ConsumerWidget {
  const ParcelDetailScreen({
    required this.trackingCode,
    super.key,
  });

  final String trackingCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parcel = ref.watch(fieldAgentProvider).findByTrackingCode(trackingCode);
    final isWide = !Responsive.isMobile(context);
    final textTheme = Theme.of(context).textTheme;

    if (parcel == null) {
      return AppScaffold(
        appBar: AppBar(title: const Text('Parcel Details')),
        body: ErrorStateView(
          title: 'Parcel not found',
          message: 'No parcel matched tracking code $trackingCode.',
          retryLabel: 'View My Parcels',
          onRetry: () => context.go(AppRoutes.fieldAgentParcels),
        ),
      );
    }

    final detailsCard = AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ParcelStatusBadge(status: parcel.status),
              if (parcel.isPendingSync)
                const StatusBadge(
                  label: 'Pending Sync',
                  tone: StatusBadgeTone.warning,
                  icon: Icons.cloud_upload_outlined,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            parcel.trackingCode,
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.primaryRed,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          _DetailRow(label: 'Sender', value: parcel.senderName),
          _DetailRow(label: 'Sender Phone', value: parcel.senderPhone),
          _DetailRow(label: 'Recipient', value: parcel.recipientName),
          _DetailRow(label: 'Recipient Phone', value: parcel.recipientPhone),
          _DetailRow(label: 'Origin', value: parcel.origin),
          _DetailRow(label: 'Destination', value: parcel.destination),
          _DetailRow(label: 'Courier', value: parcel.courierName),
          _DetailRow(label: 'Service Type', value: parcel.serviceType.label),
          _DetailRow(
            label: 'Weight',
            value: Formatters.formatWeightKg(parcel.weightKg),
          ),
          _DetailRow(
            label: 'Declared Value',
            value: Formatters.formatMwk(parcel.declaredValueMwk),
          ),
          _DetailRow(
            label: 'Registered',
            value: Formatters.formatDateTime(parcel.registeredAt),
          ),
          _DetailRow(
            label: 'Est. Delivery',
            value: Formatters.formatDate(parcel.estimatedDelivery),
          ),
          _DetailRow(label: 'Description', value: parcel.description),
        ],
      ),
    );

    final qrCard = AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Text('Parcel QR Label', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          SimulatedQrCode(data: parcel.trackingCode, size: 170),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Update Status',
            icon: Icons.update_outlined,
            onPressed: () => context.push(
              '${AppRoutes.fieldAgentUpdateStatus}?code=${parcel.trackingCode}',
            ),
          ),
        ],
      ),
    );

    return AppScaffold(
      appBar: AppBar(title: const Text('Parcel Details')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: detailsCard),
                const SizedBox(width: AppSpacing.md),
                Expanded(flex: 2, child: qrCard),
              ],
            )
          else ...[
            detailsCard,
            const SizedBox(height: AppSpacing.md),
            Center(child: qrCard),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Tracking Timeline',
                  subtitle: 'Most recent custody and checkpoint events first.',
                ),
                const SizedBox(height: AppSpacing.md),
                ParcelTimelineView(events: parcel.events),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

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
