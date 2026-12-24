import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/constants/app_strings.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/core/utils/responsive.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/field_agent/providers/field_agent_provider.dart';
import 'package:m_trace_mobile/features/field_agent/widgets/offline_status_banner.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class FieldAgentDashboardScreen extends ConsumerWidget {
  const FieldAgentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).activeUser;
    final agentState = ref.watch(fieldAgentProvider);
    final pendingCount = agentState.pendingSyncParcels.length;
    final isWide = !Responsive.isMobile(context);
    final textTheme = Theme.of(context).textTheme;

    final metrics = [
      MetricSummaryCard(
        label: 'Total Parcels',
        value: '${agentState.parcels.length}',
        icon: Icons.inventory_2_outlined,
        onTap: () => context.push(AppRoutes.fieldAgentParcels),
      ),
      MetricSummaryCard(
        label: 'In Transit',
        value: '${agentState.inTransitCount}',
        icon: Icons.local_shipping_outlined,
        onTap: () => context.push(AppRoutes.fieldAgentParcels),
      ),
      MetricSummaryCard(
        label: 'Pending Sync',
        value: '$pendingCount',
        icon: Icons.cloud_upload_outlined,
        accentColor: AppColors.accentYellowDark,
        highlightSoft: AppColors.accentYellowSoft,
        onTap: () => context.push(AppRoutes.fieldAgentPendingSync),
      ),
      MetricSummaryCard(
        label: 'Delivered',
        value: '${agentState.deliveredCount}',
        icon: Icons.check_circle_outline,
        accentColor: AppColors.success,
        highlightSoft: AppColors.successSoft,
        onTap: () => context.push(AppRoutes.fieldAgentParcels),
      ),
    ];

    final actions = [
      ActionTileCard(
        title: 'Register Parcel',
        subtitle: 'Log sender, recipient, route, weight, and service type.',
        icon: Icons.add_box_outlined,
        isPrimary: true,
        onTap: () => context.push(AppRoutes.fieldAgentRegister),
      ),
      ActionTileCard(
        title: 'Scan QR Code',
        subtitle: 'Run simulated QR scan or lookup a tracking code.',
        icon: Icons.qr_code_scanner,
        onTap: () => context.push(AppRoutes.fieldAgentScan),
      ),
      ActionTileCard(
        title: 'My Parcels',
        subtitle: 'Search, filter, and inspect registered parcel details.',
        icon: Icons.list_alt_outlined,
        onTap: () => context.push(AppRoutes.fieldAgentParcels),
      ),
      ActionTileCard(
        title: 'Update Status',
        subtitle: 'Record checkpoint handovers and delivery confirmations.',
        icon: Icons.update_outlined,
        onTap: () => context.push(AppRoutes.fieldAgentUpdateStatus),
      ),
      ActionTileCard(
        title: 'Pending Sync',
        subtitle: 'Manage queued offline updates and run simulated sync.',
        icon: Icons.sync_outlined,
        badgeText: pendingCount > 0 ? '$pendingCount queued' : null,
        onTap: () => context.push(AppRoutes.fieldAgentPendingSync),
      ),
      ActionTileCard(
        title: 'Recent Activities',
        subtitle: 'Review registrations, scans, status updates, and sync logs.',
        icon: Icons.history_outlined,
        onTap: () => context.push(AppRoutes.fieldAgentActivities),
      ),
    ];

    final recentActivities = agentState.activities.take(3).toList();

    return AppScaffold(
      appBar: AppBar(
        title: const BrandMark(size: 32),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: TextButton.icon(
              onPressed: () async {
                await ref.read(sessionProvider.notifier).clearSession();
                if (context.mounted) {
                  context.go(AppRoutes.roleSelection);
                }
              },
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: const Text(AppStrings.switchRole),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoleHeroBanner(
            title: user?.fullName ?? 'Chisomo Banda',
            subtitle:
                '${user?.organization ?? 'Warm Heart Express Courier'} | ${user?.location ?? 'Lilongwe Area 3 Hub'}',
            badgeLabel: 'Field Agent',
          ),
          const SizedBox(height: AppSpacing.md),
          OfflineStatusBanner(
            isOffline: agentState.isOffline,
            pendingCount: pendingCount,
            onToggle: (offline) =>
                ref.read(fieldAgentProvider.notifier).toggleOfflineMode(offline),
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 880 ? 4 : 2;
              const spacing = AppSpacing.sm;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: metrics
                    .map((metric) => SizedBox(width: itemWidth, child: metric))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(
            title: 'Field Operations',
            subtitle: 'Select an action to manage parcels and simulated sync.',
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 880
                  ? 3
                  : (isWide ? 2 : 1);
              const spacing = AppSpacing.md;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: actions
                    .map((action) => SizedBox(width: itemWidth, child: action))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(
            title: 'Recent Activities',
            subtitle: 'Latest simulated actions recorded in this session.',
            trailing: TextButton(
              onPressed: () => context.push(AppRoutes.fieldAgentActivities),
              child: const Text('View All'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (recentActivities.isEmpty)
            const AppCard(
              child: EmptyStateView(
                title: 'No activities yet',
                message: 'Register or scan a parcel to see updates here.',
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < recentActivities.length; i++) ...[
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: recentActivities[i].isPendingSync
                            ? AppColors.accentYellowSoft
                            : AppColors.primaryRedSoft,
                        child: Icon(
                          recentActivities[i].isPendingSync
                              ? Icons.cloud_upload_outlined
                              : Icons.history,
                          size: 18,
                          color: recentActivities[i].isPendingSync
                              ? AppColors.accentYellowDark
                              : AppColors.primaryRed,
                        ),
                      ),
                      title: Text(
                        recentActivities[i].title,
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${recentActivities[i].description}\n${Formatters.formatDateTime(recentActivities[i].timestamp)}',
                        style: textTheme.bodySmall,
                      ),
                      isThreeLine: true,
                      onTap: recentActivities[i].trackingCode == null
                          ? null
                          : () => context.push(
                                AppRoutes.fieldAgentParcelDetail(
                                  recentActivities[i].trackingCode!,
                                ),
                              ),
                    ),
                    if (i < recentActivities.length - 1) const Divider(),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
