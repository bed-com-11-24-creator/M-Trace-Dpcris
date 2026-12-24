import 'package:m_trace_mobile/shared/models/compliance_alert.dart';

final List<ComplianceAlert> mockAlerts = [
  ComplianceAlert(
    id: 'alt-001',
    referenceCode: 'ALT-2026-0142',
    title: 'Missing courier licence reference on manifest',
    operatorName: 'Rift Courier Services',
    region: 'Central Region (Kasungu)',
    severity: AlertSeverity.high,
    status: AlertStatus.open,
    createdAt: DateTime(2026, 12, 23, 15, 12),
    summary:
        'Parcel MW-KSG71204 was recorded without a valid operator permit code during checkpoint intake.',
    relatedTrackingCode: 'MW-KSG71204',
  ),
  ComplianceAlert(
    id: 'alt-002',
    referenceCode: 'ALT-2026-0139',
    title: 'Delivery SLA threshold exceeded by 48 hours',
    operatorName: 'Lakeview Logistics MW',
    region: 'Northern Region (Mzuzu)',
    severity: AlertSeverity.medium,
    status: AlertStatus.underReview,
    createdAt: DateTime(2026, 12, 22, 8, 45),
    summary:
        'Multiple inter-regional shipments through Kanengo Hub experienced unlogged transit delays.',
    relatedTrackingCode: 'MW-BLZ88412',
    assignedOfficerName: 'Kondwani Chirwa',
  ),
  ComplianceAlert(
    id: 'alt-003',
    referenceCode: 'ALT-2026-0134',
    title: 'Duplicate QR tracking identifier detected',
    operatorName: 'Savannah Parcel Line',
    region: 'Southern Region (Blantyre)',
    severity: AlertSeverity.critical,
    status: AlertStatus.escalated,
    createdAt: DateTime(2026, 12, 21, 16, 20),
    summary:
        'Two separate drop-off scans submitted identical label payloads within twenty minutes.',
    assignedOfficerName: 'Kondwani Chirwa',
  ),
  ComplianceAlert(
    id: 'alt-004',
    referenceCode: 'ALT-2026-0128',
    title: 'Consumer complaint escalation resolved',
    operatorName: 'Warm Heart Express Courier',
    region: 'Eastern Region (Mangochi)',
    severity: AlertSeverity.low,
    status: AlertStatus.closed,
    createdAt: DateTime(2026, 12, 19, 10, 5),
    summary:
        'Damaged outer packaging complaint closed after operator compensation verification.',
    relatedTrackingCode: 'MW-ZMB55301',
    assignedOfficerName: 'Kondwani Chirwa',
  ),
];
