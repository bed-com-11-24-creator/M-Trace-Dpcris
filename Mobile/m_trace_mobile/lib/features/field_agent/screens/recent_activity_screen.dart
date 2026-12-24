import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/field_agent/models/agent_activity.dart';
import 'package:m_trace_mobile/features/field_agent/providers/field_agent_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class RecentActivityScreen extends ConsumerStatefulWidget {
  const RecentActivityScreen({super.key});

  @override
  ConsumerState<RecentActivityScreen> createState() =>
      _RecentActivityScreenState();
}

class _RecentActivityScreenState extends ConsumerState<RecentActivityScreen> {
  AgentActivityType? _typeFilter;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(fieldAgentProvider).activities;
    final filtered = _typeFilter == null
        ? all
        : all.where((item) => item.type == _typeFilter).toList();

    return AppScaffold(
      appBar: AppBar(title: const Text('Recent Activities')),
      maxWidth: 760,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _typeFilter == null,
                    checkmarkColor: AppColors.primaryRed,
                    onSelected: (_) => setState(() => _typeFilter = null),
                  ),
                ),
                for (final type in AgentActivityType.values)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: FilterChip(
                      label: Text(type.label),
                      selected: _typeFilter == type,
                      checkmarkColor: AppColors.primaryRed,
                      onSelected: (_) => setState(() => _typeFilter = type),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            const AppCard(
              child: EmptyStateView(
                title: 'No activities match filter',
                message: 'Perform a parcel action or choose another filter.',
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < filtered.length; i++) ...[
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: filtered[i].isPendingSync
                            ? AppColors.accentYellowSoft
                            : AppColors.primaryRedSoft,
                        child: Icon(
                          filtered[i].isPendingSync
                              ? Icons.cloud_upload_outlined
                              : Icons.history,
                          size: 18,
                          color: filtered[i].isPendingSync
                              ? AppColors.accentYellowDark
                              : AppColors.primaryRed,
                        ),
                      ),
                      title: Text(
                        filtered[i].title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${filtered[i].description}\n${Formatters.formatDateTime(filtered[i].timestamp)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      isThreeLine: true,
                      onTap: filtered[i].trackingCode == null
                          ? null
                          : () => context.push(
                                AppRoutes.fieldAgentParcelDetail(
                                  filtered[i].trackingCode!,
                                ),
                              ),
                    ),
                    if (i < filtered.length - 1) const Divider(),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
