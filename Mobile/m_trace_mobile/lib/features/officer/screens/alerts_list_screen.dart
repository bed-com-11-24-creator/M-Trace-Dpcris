import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/officer/models/officer_models.dart';
import 'package:m_trace_mobile/features/officer/providers/officer_provider.dart';
import 'package:m_trace_mobile/features/officer/widgets/alert_severity_badge.dart';
import 'package:m_trace_mobile/features/officer/widgets/alert_status_badge.dart';
import 'package:m_trace_mobile/shared/models/compliance_alert.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class AlertsListScreen extends ConsumerStatefulWidget {
  const AlertsListScreen({super.key});

  @override
  ConsumerState<AlertsListScreen> createState() => _AlertsListScreenState();
}

class _AlertsListScreenState extends ConsumerState<AlertsListScreen> {
  final _searchController = TextEditingController();
  OfficerAlertStatus? _statusFilter;
  AlertSeverity? _severityFilter;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(officerProvider).alerts;
    final normalized = _query.trim().toLowerCase();

    final filtered = alerts.where((alert) {
      if (_statusFilter != null && alert.status != _statusFilter) {
        return false;
      }
      if (_severityFilter != null && alert.severity != _severityFilter) {
        return false;
      }
      if (normalized.isEmpty) {
        return true;
      }
      return alert.referenceCode.toLowerCase().contains(normalized) ||
          alert.title.toLowerCase().contains(normalized) ||
          alert.operatorName.toLowerCase().contains(normalized) ||
          alert.region.toLowerCase().contains(normalized);
    }).toList();

    return AppScaffold(
      appBar: AppBar(title: const Text('Compliance Alerts')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PrototypeBanner(
            title: 'Possible Issues Only',
            message:
                'Each alert indicates a potential anomaly for officer review, not a confirmed regulatory violation.',
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Search Alerts',
            hintText: 'Reference code, operator, or region',
            controller: _searchController,
            prefixIcon: Icons.search,
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Status', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _statusFilter == null,
                    checkmarkColor: AppColors.primaryRed,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                ),
                for (final status in OfficerAlertStatus.values)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      checkmarkColor: AppColors.primaryRed,
                      onSelected: (_) => setState(() => _statusFilter = status),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Severity', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _severityFilter == null,
                    checkmarkColor: AppColors.primaryRed,
                    onSelected: (_) => setState(() => _severityFilter = null),
                  ),
                ),
                for (final severity in AlertSeverity.values)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: FilterChip(
                      label: Text(severity.label),
                      selected: _severityFilter == severity,
                      checkmarkColor: AppColors.primaryRed,
                      onSelected: (_) =>
                          setState(() => _severityFilter = severity),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            AppCard(
              child: EmptyStateView(
                title: 'No alerts match filters',
                message: 'Adjust the search or clear active filters.',
                actionLabel: 'Reset Filters',
                onAction: () {
                  _searchController.clear();
                  setState(() {
                    _query = '';
                    _statusFilter = null;
                    _severityFilter = null;
                  });
                },
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < filtered.length; i++) ...[
                  AppCard(
                    onTap: () => context.push(
                      AppRoutes.officerAlertDetail(filtered[i].id),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Text(
                              filtered[i].referenceCode,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(color: AppColors.primaryRed),
                            ),
                            AlertSeverityBadge(severity: filtered[i].severity),
                            AlertStatusBadge(status: filtered[i].status),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          filtered[i].title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          filtered[i].summary,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${filtered[i].operatorName} | ${filtered[i].region} | ${Formatters.formatDateTime(filtered[i].createdAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (filtered[i].assignedOfficer != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Assigned to: ${filtered[i].assignedOfficer}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ],
                    ),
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
