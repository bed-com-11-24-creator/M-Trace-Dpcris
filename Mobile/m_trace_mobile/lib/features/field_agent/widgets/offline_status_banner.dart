import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';

class OfflineStatusBanner extends StatelessWidget {
  const OfflineStatusBanner({
    required this.isOffline,
    required this.pendingCount,
    required this.onToggle,
    super.key,
  });

  final bool isOffline;
  final int pendingCount;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final background =
        isOffline ? AppColors.accentYellowSoft : AppColors.successSoft;
    final border = isOffline
        ? AppColors.accentYellowBorder
        : AppColors.success.withValues(alpha: 0.3);
    final foreground =
        isOffline ? AppColors.accentYellowDark : AppColors.success;

    final subtitle = isOffline
        ? 'Changes are queued locally for simulated sync ($pendingCount pending).'
        : pendingCount > 0
            ? 'Connected (simulated). $pendingCount queued item${pendingCount == 1 ? '' : 's'} ready to sync.'
            : 'Connected (simulated). All local records are synchronised.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
            color: foreground,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOffline
                      ? 'Offline Mode Active (Simulated)'
                      : 'Online Mode (Simulated)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: foreground,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: foreground,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Semantics(
            label: 'Toggle simulated offline mode',
            child: Switch(
              value: isOffline,
              activeThumbColor: AppColors.accentYellowDark,
              activeTrackColor: AppColors.accentYellowBorder,
              onChanged: onToggle,
            ),
          ),
        ],
      ),
    );
  }
}
