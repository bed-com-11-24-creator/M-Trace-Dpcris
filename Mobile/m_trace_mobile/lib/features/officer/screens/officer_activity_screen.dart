import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';
import 'package:m_trace_mobile/core/utils/formatters.dart';
import 'package:m_trace_mobile/features/officer/providers/officer_provider.dart';
import 'package:m_trace_mobile/shared/widgets/widgets.dart';

class OfficerActivityScreen extends ConsumerWidget {
  const OfficerActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auditLog = ref.watch(officerProvider).auditLog;

    return AppScaffold(
      appBar: AppBar(title: const Text('Officer Activity History')),
      maxWidth: 760,
      body: auditLog.isEmpty
          ? const EmptyStateView(
              title: 'No audit entries yet',
              message: 'Actions taken on compliance alerts will appear here.',
              icon: Icons.history,
            )
          : AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < auditLog.length; i++) ...[
                    ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primaryRedSoft,
                        child: Icon(
                          Icons.history,
                          color: AppColors.primaryRed,
                          size: 18,
                        ),
                      ),
                      title: Text(
                        '${auditLog[i].action} (${auditLog[i].alertReference})',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${auditLog[i].details}\n${auditLog[i].officerName} | ${Formatters.formatDateTime(auditLog[i].timestamp)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      isThreeLine: true,
                    ),
                    if (i < auditLog.length - 1) const Divider(),
                  ],
                ],
              ),
            ),
    );
  }
}
