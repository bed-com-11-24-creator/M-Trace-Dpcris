import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/officer/models/officer_models.dart';
import 'package:m_trace_mobile/features/officer/providers/officer_provider.dart';
import 'package:m_trace_mobile/features/officer/widgets/alert_severity_badge.dart';
import 'package:m_trace_mobile/features/officer/widgets/alert_status_badge.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class AlertDetailScreen extends ConsumerStatefulWidget {
  const AlertDetailScreen({
    required this.alertId,
    super.key,
  });

  final String alertId;

  @override
  ConsumerState<AlertDetailScreen> createState() => _AlertDetailScreenState();
}

class _AlertDetailScreenState extends ConsumerState<AlertDetailScreen> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String get _officerName =>
      ref.read(sessionProvider).activeUser?.fullName ?? 'Kondwani Chirwa';

  Future<void> _showAssignDialog(OfficerAlert alert) async {
    var selected = alert.assignedOfficer ?? OfficerState.availableOfficers.first;
    final confirmed = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Assign Alert'),
              content: DropdownButtonFormField<String>(
                initialValue: selected,
                isExpanded: true,
                items: OfficerState.availableOfficers
                    .map(
                      (name) => DropdownMenuItem<String>(
                        value: name,
                        child: Text(name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => selected = value);
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(selected),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(110, 44),
                  ),
                  child: const Text('Assign'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != null && mounted) {
      ref.read(officerProvider.notifier).assignAlert(
            alertId: alert.id,
            assignee: confirmed,
            actorName: _officerName,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${alert.referenceCode} assigned to $confirmed.')),
      );
    }
  }

  Future<void> _showTextActionDialog({
    required String title,
    required String hint,
    required String confirmLabel,
    required ValueChanged<String> onConfirm,
  }) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(hintText: hint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().length < 5) {
                  return;
                }
                Navigator.of(dialogContext).pop(controller.text.trim());
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(120, 44),
              ),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (result != null && mounted) {
      onConfirm(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alert = ref.watch(officerProvider).findAlertById(widget.alertId);
    final textTheme = Theme.of(context).textTheme;

    if (alert == null) {
      return AppScaffold(
        appBar: AppBar(title: const Text('Alert Details')),
        body: ErrorStateView(
          title: 'Alert not found',
          message: 'The requested alert does not exist in simulated state.',
          retryLabel: 'Back to Alerts',
          onRetry: () => context.go(AppRoutes.officerAlerts),
        ),
      );
    }

    final isClosed = alert.status == OfficerAlertStatus.closed;

    return AppScaffold(
      appBar: AppBar(title: Text(alert.referenceCode)),
      maxWidth: 820,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PrototypeBanner(
            title: 'Possible Compliance Issue',
            message:
                'This alert is flagged for review only and does not represent a confirmed regulatory violation.',
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AlertSeverityBadge(severity: alert.severity),
                    AlertStatusBadge(status: alert.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(alert.title, style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(alert.summary, style: textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                Text('Operator: ${alert.operatorName}', style: textTheme.bodyMedium),
                Text('Region: ${alert.region}', style: textTheme.bodyMedium),
                Text(
                  'Created: ${Formatters.formatDateTime(alert.createdAt)}',
                  style: textTheme.bodyMedium,
                ),
                Text(
                  'Assigned Officer: ${alert.assignedOfficer ?? 'Unassigned'}',
                  style: textTheme.bodyMedium,
                ),
                if (alert.relatedTrackingCode != null)
                  Text(
                    'Related Parcel: ${alert.relatedTrackingCode}',
                    style: textTheme.bodyMedium,
                  ),
                if (alert.escalationReason != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  StatusBadge(
                    label: 'Escalation: ${alert.escalationReason}',
                    tone: StatusBadgeTone.error,
                  ),
                ],
                if (alert.closureSummary != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  StatusBadge(
                    label: 'Closure: ${alert.closureSummary}',
                    tone: StatusBadgeTone.success,
                  ),
                ],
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
                  title: 'Officer Actions (Simulated)',
                  subtitle: 'Every action is recorded in the officer activity history.',
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AppButton(
                      label: 'View Evidence (${alert.evidence.length})',
                      icon: Icons.folder_open_outlined,
                      fullWidth: false,
                      onPressed: () => context.push(
                        AppRoutes.officerAlertEvidence(alert.id),
                      ),
                    ),
                    if (!isClosed) ...[
                      AppButton(
                        label: 'Acknowledge',
                        icon: Icons.check_outlined,
                        variant: AppButtonVariant.accent,
                        fullWidth: false,
                        onPressed: () {
                          ref.read(officerProvider.notifier).acknowledgeAlert(
                                alert.id,
                                officerName: _officerName,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Alert acknowledged (simulated).'),
                            ),
                          );
                        },
                      ),
                      AppButton(
                        label: 'Assign',
                        icon: Icons.person_add_outlined,
                        variant: AppButtonVariant.secondary,
                        fullWidth: false,
                        onPressed: () => _showAssignDialog(alert),
                      ),
                      AppButton(
                        label: 'Escalate',
                        icon: Icons.priority_high_outlined,
                        variant: AppButtonVariant.secondary,
                        fullWidth: false,
                        onPressed: () => _showTextActionDialog(
                          title: 'Escalate Alert',
                          hint: 'Provide reason for supervisory escalation (min 5 chars)',
                          confirmLabel: 'Escalate',
                          onConfirm: (reason) {
                            ref.read(officerProvider.notifier).escalateAlert(
                                  alertId: alert.id,
                                  reason: reason,
                                  officerName: _officerName,
                                );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Alert escalated (simulated).'),
                              ),
                            );
                          },
                        ),
                      ),
                      AppButton(
                        label: 'Close Alert',
                        icon: Icons.task_alt_outlined,
                        variant: AppButtonVariant.secondary,
                        fullWidth: false,
                        onPressed: () => _showTextActionDialog(
                          title: 'Close Alert',
                          hint: 'Enter resolution summary (min 5 chars)',
                          confirmLabel: 'Close',
                          onConfirm: (summary) {
                            ref.read(officerProvider.notifier).closeAlert(
                                  alertId: alert.id,
                                  summary: summary,
                                  officerName: _officerName,
                                );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Alert closed (simulated).'),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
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
                  title: 'Review Notes',
                  subtitle: 'Document findings and follow-up requests.',
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Add Review Note',
                  hintText: 'Record inspection notes or operator response',
                  controller: _noteController,
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Save Note',
                  icon: Icons.note_add_outlined,
                  fullWidth: false,
                  onPressed: () {
                    final text = _noteController.text.trim();
                    if (text.isEmpty) {
                      return;
                    }
                    ref.read(officerProvider.notifier).addReviewNote(
                          alertId: alert.id,
                          content: text,
                          officerName: _officerName,
                        );
                    _noteController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Review note added.')),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                if (alert.notes.isEmpty)
                  Text(
                    'No review notes recorded yet.',
                    style: textTheme.bodySmall,
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < alert.notes.length; i++) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${alert.notes[i].author} | ${Formatters.formatDateTime(alert.notes[i].createdAt)}',
                                style: textTheme.labelSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                alert.notes[i].content,
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        if (i < alert.notes.length - 1)
                          const SizedBox(height: AppSpacing.xs),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
