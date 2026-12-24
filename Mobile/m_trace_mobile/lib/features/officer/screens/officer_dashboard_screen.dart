import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/constants/app_strings.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/officer/providers/officer_provider.dart';
import 'package:m_trace_mobile/features/officer/screens/officer_mfa_screen.dart';
import 'package:m_trace_mobile/features/officer/widgets/alert_severity_badge.dart';
import 'package:m_trace_mobile/features/officer/widgets/alert_status_badge.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class OfficerDashboardScreen extends ConsumerWidget {
  const OfficerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final officerState = ref.watch(officerProvider);
    if (!officerState.isMfaVerified) {
      return const OfficerMfaScreen();
    }

    final user = ref.watch(sessionProvider).activeUser;
    final textTheme = Theme.of(context).textTheme;

    final metrics = [
      MetricSummaryCard(
        label: 'Active Parcels',
        value: '${officerState.activeParcelsCount}',
        icon: Icons.inventory_2_outlined,
        onTap: () => context.push(AppRoutes.officerAlerts),
      ),
      MetricSummaryCard(
        label: 'Delayed Parcels',
        value: '${officerState.delayedParcelsCount}',
        icon: Icons.schedule_outlined,
        accentColor: AppColors.accentYellowDark,
        highlightSoft: AppColors.accentYellowSoft,
        onTap: () => context.push(AppRoutes.officerAlerts),
      ),
      MetricSummaryCard(
        label: 'Open Complaints',
        value: '${officerState.openComplaintsCount}',
        icon: Icons.report_problem_outlined,
        onTap: () => context.push(AppRoutes.officerAlerts),
      ),
      MetricSummaryCard(
        label: 'Compliance Alerts',
        value: '${officerState.openAlertsCount}',
        icon: Icons.shield_outlined,
        onTap: () => context.push(AppRoutes.officerAlerts),
      ),
    ];

    final recentAlerts = officerState.alerts.take(3).toList();

    return AppScaffold(
      appBar: AppBar(
        title: const BrandMark(size: 32),
        actions: [
          IconButton(
            tooltip: 'Activity History',
            onPressed: () => context.push(AppRoutes.officerActivity),
            icon: const Icon(Icons.history),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: TextButton.icon(
              onPressed: () async {
                ref.read(officerProvider.notifier).resetMfaVerification();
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
            title: 'Regulatory Oversight Dashboard',
            subtitle:
                '${user?.fullName ?? 'Kondwani Chirwa'} | ${user?.location ?? 'Blantyre Head Office'}',
            badgeLabel: 'MFA Verified (Simulated)',
          ),
          const SizedBox(height: AppSpacing.md),
          const PrototypeBanner(
            title: 'Compliance Notice',
            message:
                'Alerts represent possible compliance issues, not confirmed regulatory violations. All figures and officer actions are simulated locally.',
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
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                label: 'Review Compliance Alerts',
                icon: Icons.gavel_outlined,
                fullWidth: false,
                onPressed: () => context.push(AppRoutes.officerAlerts),
              ),
              AppButton(
                label: 'View Activity History',
                icon: Icons.history_outlined,
                variant: AppButtonVariant.secondary,
                fullWidth: false,
                onPressed: () => context.push(AppRoutes.officerActivity),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(
            title: 'Operator Performance Summaries',
            subtitle: 'Simulated SLA metrics for licensed and monitored Malawi couriers.',
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < officerState.operators.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                officerState.operators[i].name,
                                style: textTheme.titleSmall,
                              ),
                            ),
                            StatusBadge(
                              label: officerState.operators[i].licenceStatus,
                              tone: officerState.operators[i].openAlerts == 0
                                  ? StatusBadgeTone.success
                                  : StatusBadgeTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        LinearProgressIndicator(
                          value: officerState.operators[i].onTimeRatePercent / 100,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(999),
                          color: officerState.operators[i].onTimeRatePercent >= 85
                              ? AppColors.success
                              : officerState.operators[i].onTimeRatePercent >= 75
                                  ? AppColors.accentYellowDark
                                  : AppColors.primaryRed,
                          backgroundColor: AppColors.surfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'On-time: ${officerState.operators[i].onTimeRatePercent}% | Active: ${officerState.operators[i].activeParcels} | Delayed: ${officerState.operators[i].delayedParcels} | Alerts: ${officerState.operators[i].openAlerts}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (i < officerState.operators.length - 1) const Divider(),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(
            title: 'Recent Compliance Alerts',
            subtitle: 'Select an alert to inspect evidence and take triage actions.',
            trailing: TextButton(
              onPressed: () => context.push(AppRoutes.officerAlerts),
              child: const Text('All Alerts'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Column(
            children: [
              for (var i = 0; i < recentAlerts.length; i++) ...[
                AppCard(
                  onTap: () => context.push(
                    AppRoutes.officerAlertDetail(recentAlerts[i].id),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Text(
                            recentAlerts[i].referenceCode,
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.primaryRed,
                            ),
                          ),
                          AlertSeverityBadge(severity: recentAlerts[i].severity),
                          AlertStatusBadge(status: recentAlerts[i].status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(recentAlerts[i].title, style: textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        '${recentAlerts[i].operatorName} | ${recentAlerts[i].region}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (i < recentAlerts.length - 1)
                  const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
