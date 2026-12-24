import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/officer/providers/officer_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class AlertEvidenceScreen extends ConsumerWidget {
  const AlertEvidenceScreen({
    required this.alertId,
    super.key,
  });

  final String alertId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alert = ref.watch(officerProvider).findAlertById(alertId);

    if (alert == null) {
      return AppScaffold(
        appBar: AppBar(title: const Text('Evidence Viewer')),
        body: ErrorStateView(
          title: 'Alert not found',
          message: 'No simulated evidence records were found for this alert.',
          retryLabel: 'Back to Alerts',
          onRetry: () => context.go(AppRoutes.officerAlerts),
        ),
      );
    }

    return AppScaffold(
      appBar: AppBar(title: Text('Evidence: ${alert.referenceCode}')),
      maxWidth: 780,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PrototypeBanner(
            title: 'Simulated Evidence Viewer',
            message:
                'Records below are fictional manifest, scan, and audit extracts for prototype demonstration.',
          ),
          const SizedBox(height: AppSpacing.md),
          if (alert.evidence.isEmpty)
            const AppCard(
              child: EmptyStateView(
                title: 'No evidence attached',
                message: 'No supporting logs are linked to this alert yet.',
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < alert.evidence.length; i++) ...[
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primaryRedSoft,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                              ),
                              child: const Icon(
                                Icons.description_outlined,
                                color: AppColors.primaryRed,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    alert.evidence[i].title,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${alert.evidence[i].type} | Ref: ${alert.evidence[i].reference}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          alert.evidence[i].summary,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Captured: ${Formatters.formatDateTime(alert.evidence[i].capturedAt)}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  if (i < alert.evidence.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
