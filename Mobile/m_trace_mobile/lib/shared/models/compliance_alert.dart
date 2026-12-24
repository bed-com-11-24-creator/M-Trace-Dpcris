enum AlertSeverity {
  low,
  medium,
  high,
  critical;

  String get label {
    switch (this) {
      case AlertSeverity.low:
        return 'Low';
      case AlertSeverity.medium:
        return 'Medium';
      case AlertSeverity.high:
        return 'High';
      case AlertSeverity.critical:
        return 'Critical';
    }
  }
}

enum AlertStatus {
  open,
  underReview,
  escalated,
  closed;

  String get label {
    switch (this) {
      case AlertStatus.open:
        return 'Open';
      case AlertStatus.underReview:
        return 'Under Review';
      case AlertStatus.escalated:
        return 'Escalated';
      case AlertStatus.closed:
        return 'Closed';
    }
  }
}

class ComplianceAlert {
  const ComplianceAlert({
    required this.id,
    required this.referenceCode,
    required this.title,
    required this.operatorName,
    required this.region,
    required this.severity,
    required this.status,
    required this.createdAt,
    required this.summary,
    this.relatedTrackingCode,
    this.assignedOfficerName,
  });

  final String id;
  final String referenceCode;
  final String title;
  final String operatorName;
  final String region;
  final AlertSeverity severity;
  final AlertStatus status;
  final DateTime createdAt;
  final String summary;
  final String? relatedTrackingCode;
  final String? assignedOfficerName;
}
