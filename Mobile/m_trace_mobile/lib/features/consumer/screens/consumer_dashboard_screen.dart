import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/constants/app_strings.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/responsive.dart';
import 'package:m_trace_mobile/features/authentication/providers/session_provider.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class ConsumerDashboardScreen extends ConsumerWidget {
  const ConsumerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).activeUser;
    final state = ref.watch(consumerProvider);
    final isWide = !Responsive.isMobile(context);

    final tiles = [
      ActionTileCard(
        title: 'Track Parcel',
        subtitle: 'Lookup any MW tracking code and inspect the 5-stage timeline.',
        icon: Icons.location_searching,
        isPrimary: true,
        onTap: () => context.push(AppRoutes.consumerTrack),
      ),
      ActionTileCard(
        title: 'My Parcels',
        subtitle: '${state.activeParcelCount} active, ${state.deliveredCount} delivered shipments.',
        icon: Icons.inventory_2_outlined,
        onTap: () => context.push(AppRoutes.consumerParcels),
      ),
      ActionTileCard(
        title: 'Identity Verification',
        subtitle: state.isIdentityVerified
            ? 'Verified for viewing private parcel details.'
            : 'Verify to unlock sender phone, recipient phone, and value.',
        icon: Icons.verified_user_outlined,
        badgeText: state.isIdentityVerified ? 'Verified' : 'Required',
        onTap: () => context.push(AppRoutes.consumerVerify),
      ),
      ActionTileCard(
        title: 'Complaints',
        subtitle: 'Report delays, damages, or unlicensed couriers with evidence.',
        icon: Icons.report_problem_outlined,
        badgeText: '${state.complaints.length} logged',
        onTap: () => context.push(AppRoutes.consumerComplaints),
      ),
      ActionTileCard(
        title: 'Notifications',
        subtitle: 'Parcel transit milestones and complaint updates.',
        icon: Icons.notifications_outlined,
        badgeText: state.unreadNotificationCount > 0
            ? '${state.unreadNotificationCount} unread'
            : null,
        onTap: () => context.push(AppRoutes.consumerNotifications),
      ),
      ActionTileCard(
        title: 'Satisfaction Ratings',
        subtitle: 'Rate delivered parcels and share courier feedback.',
        icon: Icons.star_outline,
        onTap: () => context.push(AppRoutes.consumerRatings),
      ),
      ActionTileCard(
        title: 'Profile & Preferences',
        subtitle: 'Manage simulated account details and alert channels.',
        icon: Icons.person_outline,
        onTap: () => context.push(AppRoutes.consumerProfile),
      ),
      ActionTileCard(
        title: 'Digital Help Assistant',
        subtitle: 'Get instant simulated guidance on tracking and complaints.',
        icon: Icons.support_agent_outlined,
        onTap: () => context.push(AppRoutes.consumerHelp),
      ),
    ];

    return AppScaffold(
      appBar: AppBar(
        title: const BrandMark(size: 32),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push(AppRoutes.consumerNotifications),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (state.unreadNotificationCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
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
            title: 'Hello, ${user?.fullName ?? 'Thandiwe Phiri'}',
            subtitle:
                '${user?.location ?? 'Blantyre, Namiwawa'} | Consumer Workspace',
            badgeLabel: state.isIdentityVerified
                ? 'Identity Verified'
                : 'Unverified Session',
            badgeTone: state.isIdentityVerified
                ? StatusBadgeTone.success
                : StatusBadgeTone.warning,
            footer: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                _HeaderChip(
                  label: '${state.activeParcelCount} Active Parcels',
                ),
                _HeaderChip(
                  label: '${state.deliveredCount} Delivered',
                ),
                _HeaderChip(
                  label: '${state.unreadNotificationCount} Unread Alerts',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const PrototypeBanner(
            title: 'Simulated Consumer Prototype',
            message:
                'Parcel records, identity verification, evidence uploads, and help replies are simulated locally without a backend API.',
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(
            title: 'Consumer Services',
            subtitle: 'Track parcels, protect your deliveries, and contact support.',
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 4
                  : (isWide ? 2 : 1);
              const spacing = AppSpacing.md;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: tiles
                    .map((tile) => SizedBox(width: itemWidth, child: tile))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.white,
            ),
      ),
    );
  }
}
