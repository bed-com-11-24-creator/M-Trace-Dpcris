import 'package:m_trace_mobile/shared/models/compliance_alert.dart';

enum OfficerAlertStatus {
  open,
  acknowledged,
  underReview,
  escalated,
  closed;

  String get label {
    switch (this) {
      case OfficerAlertStatus.open:
        return 'Open';
      case OfficerAlertStatus.acknowledged:
        return 'Acknowledged';
      case OfficerAlertStatus.underReview:
        return 'Under Review';
      case OfficerAlertStatus.escalated:
        return 'Escalated';
      case OfficerAlertStatus.closed:
        return 'Closed';
    }
  }
}

class OfficerEvidenceItem {
  const OfficerEvidenceItem({
    required this.id,
    required this.title,
    required this.type,
    required this.reference,
    required this.capturedAt,
    required this.summary,
  });

  final String id;
  final String title;
  final String type;
  final String reference;
  final DateTime capturedAt;
  final String summary;
}

class OfficerReviewNote {
  const OfficerReviewNote({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String author;
  final String content;
  final DateTime createdAt;
}

class OfficerAlert {
  const OfficerAlert({
    required this.id,
    required this.referenceCode,
    required this.title,
    required this.operatorName,
    required this.region,
    required this.severity,
    required this.status,
    required this.createdAt,
    required this.summary,
    required this.evidence,
    required this.notes,
    this.relatedTrackingCode,
    this.assignedOfficer,
    this.escalationReason,
    this.closureSummary,
  });

  final String id;
  final String referenceCode;
  final String title;
  final String operatorName;
  final String region;
  final AlertSeverity severity;
  final OfficerAlertStatus status;
  final DateTime createdAt;
  final String summary;
  final List<OfficerEvidenceItem> evidence;
  final List<OfficerReviewNote> notes;
  final String? relatedTrackingCode;
  final String? assignedOfficer;
  final String? escalationReason;
  final String? closureSummary;

  OfficerAlert copyWith({
    OfficerAlertStatus? status,
    List<OfficerReviewNote>? notes,
    String? assignedOfficer,
    String? escalationReason,
    String? closureSummary,
  }) {
    return OfficerAlert(
      id: id,
      referenceCode: referenceCode,
      title: title,
      operatorName: operatorName,
      region: region,
      severity: severity,
      status: status ?? this.status,
      createdAt: createdAt,
      summary: summary,
      evidence: evidence,
      notes: notes ?? this.notes,
      relatedTrackingCode: relatedTrackingCode,
      assignedOfficer: assignedOfficer ?? this.assignedOfficer,
      escalationReason: escalationReason ?? this.escalationReason,
      closureSummary: closureSummary ?? this.closureSummary,
    );
  }
}

class OfficerAuditEntry {
  const OfficerAuditEntry({
    required this.id,
    required this.alertReference,
    required this.action,
    required this.officerName,
    required this.details,
    required this.timestamp,
  });

  final String id;
  final String alertReference;
  final String action;
  final String officerName;
  final String details;
  final DateTime timestamp;
}

class OperatorPerformance {
  const OperatorPerformance({
    required this.name,
    required this.licenceStatus,
    required this.onTimeRatePercent,
    required this.activeParcels,
    required this.delayedParcels,
    required this.openAlerts,
  });

  final String name;
  final String licenceStatus;
  final int onTimeRatePercent;
  final int activeParcels;
  final int delayedParcels;
  final int openAlerts;
}
