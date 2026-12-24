import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/constants/app_strings.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class ConsumerProfileScreen extends ConsumerWidget {
  const ConsumerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).activeUser;
    final state = ref.watch(consumerProvider);

    return AppScaffold(
      appBar: AppBar(title: const Text('Profile and Preferences')),
      maxWidth: 680,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primaryRed,
                  child: Text(
                    (user?.fullName ?? 'TP').substring(0, 1),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                        ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'Thandiwe Phiri',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        user?.email ?? 'thandiwe.phiri@example.mw',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      StatusBadge(
                        label: state.isIdentityVerified
                            ? 'Identity Verified'
                            : 'Unverified Session',
                        tone: state.isIdentityVerified
                            ? StatusBadgeTone.success
                            : StatusBadgeTone.warning,
                      ),
                    ],
                  ),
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
                const SectionHeader(title: 'Account Details (Simulated)'),
                const SizedBox(height: AppSpacing.sm),
                Text('Phone: ${user?.phoneNumber ?? '+265 882 000 204'}'),
                const SizedBox(height: AppSpacing.xs),
                Text('Location: ${user?.location ?? 'Blantyre, Namiwawa'}'),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: state.isIdentityVerified
                      ? 'Manage Verification Status'
                      : 'Complete Identity Verification',
                  variant: AppButtonVariant.secondary,
                  icon: Icons.verified_user_outlined,
                  onPressed: () => context.push(AppRoutes.consumerVerify),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('SMS Parcel Alerts'),
                  subtitle: const Text('Simulated transit milestone notifications'),
                  value: state.smsAlertsEnabled,
                  activeThumbColor: AppColors.primaryRed,
                  onChanged: (value) => ref
                      .read(consumerProvider.notifier)
                      .updatePreferences(smsAlertsEnabled: value),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Email Receipts and Updates'),
                  subtitle: const Text('Simulated complaint status updates'),
                  value: state.emailAlertsEnabled,
                  activeThumbColor: AppColors.primaryRed,
                  onChanged: (value) => ref
                      .read(consumerProvider.notifier)
                      .updatePreferences(emailAlertsEnabled: value),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Service Announcements'),
                  subtitle: const Text('Tips on verifying licensed Malawi couriers'),
                  value: state.promotionalUpdatesEnabled,
                  activeThumbColor: AppColors.primaryRed,
                  onChanged: (value) => ref
                      .read(consumerProvider.notifier)
                      .updatePreferences(promotionalUpdatesEnabled: value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: AppStrings.switchRole,
            icon: Icons.swap_horiz,
            onPressed: () async {
              await ref.read(sessionProvider.notifier).clearSession();
              if (context.mounted) {
                context.go(AppRoutes.roleSelection);
              }
            },
          ),
        ],
      ),
    );
  }
}
