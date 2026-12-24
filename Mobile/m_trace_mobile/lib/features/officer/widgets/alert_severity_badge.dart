import 'package:flutter/material.dart';
import 'package:m_trace_mobile/shared/models/compliance_alert.dart';
import 'package:m_trace_mobile/shared/widgets/status_badge.dart';

class AlertSeverityBadge extends StatelessWidget {
  const AlertSeverityBadge({
    required this.severity,
    super.key,
  });

  final AlertSeverity severity;

  @override
  Widget build(BuildContext context) {
    final tone = switch (severity) {
      AlertSeverity.critical => StatusBadgeTone.error,
      AlertSeverity.high => StatusBadgeTone.primary,
      AlertSeverity.medium => StatusBadgeTone.warning,
      AlertSeverity.low => StatusBadgeTone.neutral,
    };

    return StatusBadge(
      label: severity.label,
      tone: tone,
    );
  }
}
