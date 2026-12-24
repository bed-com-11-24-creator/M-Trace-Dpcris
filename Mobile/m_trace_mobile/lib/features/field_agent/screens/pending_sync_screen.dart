import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/field_agent/providers/field_agent_provider.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/offline_status_banner.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/parcel_list_tile.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class PendingSyncScreen extends ConsumerWidget {
  const PendingSyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agentState = ref.watch(fieldAgentProvider);
    final pending = agentState.pendingSyncParcels;

    return AppScaffold(
      appBar: AppBar(title: const Text('Pending Synchronisation')),
      maxWidth: 760,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OfflineStatusBanner(
            isOffline: agentState.isOffline,
            pendingCount: pending.length,
            onToggle: (offline) =>
                ref.read(fieldAgentProvider.notifier).toggleOfflineMode(offline),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Simulate Sync Failure'),
              subtitle: const Text(
                'Enable to test error handling and retry feedback locally.',
              ),
              value: agentState.simulateSyncFailure,
              activeThumbColor: AppColors.primaryRed,
              onChanged: (value) => ref
                  .read(fieldAgentProvider.notifier)
                  .toggleSimulateSyncFailure(value),
            ),
          ),
          if (agentState.syncErrorMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              backgroundColor: AppColors.errorSoft,
              borderColor: AppColors.primaryRedBorder,
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.primaryRed),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      agentState.syncErrorMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.primaryRedDark,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  agentState.lastSyncedAt == null
                      ? 'Last sync: Never'
                      : 'Last sync: ${Formatters.formatDateTime(agentState.lastSyncedAt!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              AppButton(
                label: 'Sync All Now',
                icon: Icons.sync,
                fullWidth: false,
                isLoading: agentState.isSyncing,
                onPressed: pending.isEmpty
                    ? null
                    : () async {
                        final ok = await ref
                            .read(fieldAgentProvider.notifier)
                            .syncPendingItems();
                        if (context.mounted && ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Simulated synchronisation completed.',
                              ),
                            ),
                          );
                        }
                      },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (pending.isEmpty)
            const AppCard(
              child: SuccessStateView(
                title: 'All records synchronised',
                message:
                    'Toggle offline mode and register or update a parcel to test the sync queue.',
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < pending.length; i++) ...[
                  ParcelListTile(
                    parcel: pending[i],
                    onTap: () => context.push(
                      AppRoutes.fieldAgentParcelDetail(
                        pending[i].trackingCode,
                      ),
                    ),
                  ),
                  if (i < pending.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
