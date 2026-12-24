import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/consumer/providers/consumer_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(consumerProvider);
    final notifications = state.notifications;

    return AppScaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (state.unreadNotificationCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: TextButton(
                onPressed: () =>
                    ref.read(consumerProvider.notifier).markAllNotificationsRead(),
                child: const Text('Mark All Read'),
              ),
            ),
        ],
      ),
      maxWidth: 740,
      body: notifications.isEmpty
          ? const EmptyStateView(
              title: 'No notifications',
              message: 'Delivery and complaint updates will appear here.',
              icon: Icons.notifications_none,
            )
          : Column(
              children: [
                for (var i = 0; i < notifications.length; i++) ...[
                  AppCard(
                    backgroundColor: notifications[i].isRead
                        ? AppColors.white
                        : AppColors.primaryRedSoft,
                    borderColor: notifications[i].isRead
                        ? AppColors.border
                        : AppColors.primaryRedBorder,
                    onTap: () {
                      final item = notifications[i];
                      ref
                          .read(consumerProvider.notifier)
                          .markNotificationRead(item.id);
                      if (item.trackingCode != null) {
                        context.push(
                          '${AppRoutes.consumerTrack}?code=${item.trackingCode}',
                        );
                      }
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          notifications[i].isRead
                              ? Icons.notifications_none
                              : Icons.notifications_active_outlined,
                          color: notifications[i].isRead
                              ? AppColors.textMuted
                              : AppColors.primaryRed,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      notifications[i].title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  if (!notifications[i].isRead)
                                    const StatusBadge(
                                      label: 'New',
                                      tone: StatusBadgeTone.warning,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notifications[i].message,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                Formatters.formatDateTime(
                                  notifications[i].timestamp,
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < notifications.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
    );
  }
}
