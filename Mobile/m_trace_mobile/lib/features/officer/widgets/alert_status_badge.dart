import 'package:flutter/material.dart';
import 'package:m_trace_mobile/features/officer/models/officer_models.dart';
import 'package:m_trace_mobile/shared/widgets/status_badge.dart';

class AlertStatusBadge extends StatelessWidget {
  const AlertStatusBadge({
    required this.status,
    super.key,
  });

  final OfficerAlertStatus status;

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      OfficerAlertStatus.open => StatusBadgeTone.primary,
      OfficerAlertStatus.acknowledged => StatusBadgeTone.warning,
      OfficerAlertStatus.underReview => StatusBadgeTone.warning,
      OfficerAlertStatus.escalated => StatusBadgeTone.error,
      OfficerAlertStatus.closed => StatusBadgeTone.success,
    };

    return StatusBadge(
      label: status.label,
      tone: tone,
    );
  }
}
