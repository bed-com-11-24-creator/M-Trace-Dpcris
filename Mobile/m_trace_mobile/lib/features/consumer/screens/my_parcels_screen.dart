import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class MyParcelsScreen extends ConsumerStatefulWidget {
  const MyParcelsScreen({super.key});

  @override
  ConsumerState<MyParcelsScreen> createState() => _MyParcelsScreenState();
}

class _MyParcelsScreenState extends ConsumerState<MyParcelsScreen> {
  String _filter = 'All';

  static const List<String> _filters = ['All', 'Active', 'Delivered', 'Flagged'];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(consumerProvider);
    final filtered = state.parcels.where((parcel) {
      return switch (_filter) {
        'Active' => parcel.status != ParcelStatus.delivered,
        'Delivered' => parcel.status == ParcelStatus.delivered,
        'Flagged' => parcel.status == ParcelStatus.flagged,
        _ => true,
      };
    }).toList();

    return AppScaffold(
      appBar: AppBar(title: const Text('My Parcels')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!state.isIdentityVerified) ...[
            AppCard(
              backgroundColor: AppColors.accentYellowSoft,
              borderColor: AppColors.accentYellowBorder,
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_outline,
                    color: AppColors.accentYellowDark,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Verify your identity to view private phone numbers and declared values.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.accentYellowDark,
                          ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.consumerVerify),
                    child: const Text('Verify'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: _filters
                .map(
                  (label) => FilterChip(
                    label: Text(label),
                    selected: _filter == label,
                    checkmarkColor: AppColors.primaryRed,
                    onSelected: (_) => setState(() => _filter = label),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            const AppCard(
              child: EmptyStateView(
                title: 'No parcels in this filter',
                message: 'Select another filter to view your simulated shipments.',
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < filtered.length; i++) ...[
                  _ConsumerParcelCard(
                    parcel: filtered[i],
                    isVerified: state.isIdentityVerified,
                    onTrack: () => context.push(
                      '${AppRoutes.consumerTrack}?code=${filtered[i].trackingCode}',
                    ),
                    onViewDetails: () {
                      final code = filtered[i].trackingCode;
                      if (state.isIdentityVerified) {
                        context.push(AppRoutes.consumerParcelDetail(code));
                      } else {
                        context.push('${AppRoutes.consumerVerify}?next=$code');
                      }
                    },
                  ),
                  if (i < filtered.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _ConsumerParcelCard extends StatelessWidget {
  const _ConsumerParcelCard({
    required this.parcel,
    required this.isVerified,
    required this.onTrack,
    required this.onViewDetails,
  });

  final Parcel parcel;
  final bool isVerified;
  final VoidCallback onTrack;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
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
          Text(
            '${parcel.origin} to ${parcel.destination}',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${parcel.courierName} | ETA ${Formatters.formatDate(parcel.estimatedDelivery)}',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                label: 'Track Timeline',
                icon: Icons.timeline,
                fullWidth: false,
                onPressed: onTrack,
              ),
              AppButton(
                label: isVerified ? 'Private Details' : 'Verify to View',
                icon: isVerified ? Icons.visibility_outlined : Icons.lock_outline,
                variant: AppButtonVariant.secondary,
                fullWidth: false,
                onPressed: onViewDetails,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
