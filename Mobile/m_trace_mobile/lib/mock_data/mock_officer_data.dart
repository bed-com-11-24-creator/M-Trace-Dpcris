import 'package:m_trace_mobile/features/officer/models/officer_models.dart';
import 'package:m_trace_mobile/shared/models/compliance_alert.dart';

const List<String> availableOfficerNames = [
  'Kondwani Chirwa',
  'Mphatso Kalua',
  'Tamala Moyo',
  'Blessings Phiri',
];

final List<OfficerAlert> initialOfficerAlerts = [
  OfficerAlert(
    id: 'alt-001',
    referenceCode: 'ALT-2026-0142',
    title: 'Possible missing courier licence reference on manifest',
    operatorName: 'Rift Courier Services',
    region: 'Central Region (Kasungu)',
    severity: AlertSeverity.high,
    status: OfficerAlertStatus.open,
    createdAt: DateTime(2026, 12, 23, 15, 12),
    summary:
        'Parcel MW-KSG71204 was logged without a matched permit reference at checkpoint intake. Requires manual verification against operator records.',
    relatedTrackingCode: 'MW-KSG71204',
    evidence: [
      OfficerEvidenceItem(
        id: 'ev-101',
        title: 'Checkpoint Intake Manifest',
        type: 'Manifest Record (Simulated)',
        reference: 'MAN-SAL-8821',
        capturedAt: DateTime(2026, 12, 23, 15, 5),
        summary:
            'Operator permit field was left blank during offline capture at Salima Weighbridge Check.',
      ),
      OfficerEvidenceItem(
        id: 'ev-102',
        title: 'Parcel Label Scan Snapshot',
        type: 'QR Payload Log (Simulated)',
        reference: 'SCN-44019',
        capturedAt: DateTime(2026, 12, 23, 15, 8),
        summary:
            'QR header decoded tracking code MW-KSG71204 with sender Central Tech Distributors.',
      ),
    ],
    notes: const [],
  ),
  OfficerAlert(
    id: 'alt-002',
    referenceCode: 'ALT-2026-0139',
    title: 'Inter-regional delivery SLA threshold exceeded',
    operatorName: 'Lakeview Logistics MW',
    region: 'Northern Region (Mzuzu)',
    severity: AlertSeverity.medium,
    status: OfficerAlertStatus.underReview,
    createdAt: DateTime(2026, 12, 22, 8, 45),
    summary:
        'Multiple parcels routing through Lilongwe Kanengo Hub exceeded the 48-hour transit benchmark. Flagged as a possible service level issue.',
    relatedTrackingCode: 'MW-BLZ88412',
    assignedOfficer: 'Kondwani Chirwa',
    evidence: [
      OfficerEvidenceItem(
        id: 'ev-103',
        title: 'Hub Dwell Time Log',
        type: 'Timeline Extract (Simulated)',
        reference: 'HUB-KNG-2201',
        capturedAt: DateTime(2026, 12, 22, 8, 40),
        summary:
            'Average dwell time recorded at 54 hours compared to 18-hour regional target.',
      ),
    ],
    notes: [
      OfficerReviewNote(
        id: 'note-01',
        author: 'Kondwani Chirwa',
        content:
            'Requested dispatch schedule clarification from Kanengo Hub coordinator.',
        createdAt: DateTime(2026, 12, 22, 11, 15),
      ),
    ],
  ),
  OfficerAlert(
    id: 'alt-003',
    referenceCode: 'ALT-2026-0134',
    title: 'Duplicate QR tracking identifier detected',
    operatorName: 'Savannah Parcel Line',
    region: 'Southern Region (Blantyre)',
    severity: AlertSeverity.critical,
    status: OfficerAlertStatus.escalated,
    createdAt: DateTime(2026, 12, 21, 16, 20),
    summary:
        'Two separate drop-off scans reported identical QR payloads within twenty minutes. Requires supervisory review to rule out label reuse.',
    assignedOfficer: 'Tamala Moyo',
    escalationReason:
        'Potential duplicate label issuance requires regional supervisor audit.',
    evidence: [
      OfficerEvidenceItem(
        id: 'ev-104',
        title: 'Duplicate Scan Comparison',
        type: 'System Audit Log (Simulated)',
        reference: 'AUD-BLZ-9012',
        capturedAt: DateTime(2026, 12, 21, 16, 18),
        summary:
            'First scan recorded in Limbe at 15:52; second scan recorded in Chichiri at 16:11.',
      ),
    ],
    notes: [
      OfficerReviewNote(
        id: 'note-02',
        author: 'Kondwani Chirwa',
        content:
            'Escalated pending inspection of printed label rolls at both branches.',
        createdAt: DateTime(2026, 12, 21, 17, 5),
      ),
    ],
  ),
  OfficerAlert(
    id: 'alt-004',
    referenceCode: 'ALT-2026-0128',
    title: 'Packaging damage complaint follow-up',
    operatorName: 'Warm Heart Express Courier',
    region: 'Eastern Region (Mangochi)',
    severity: AlertSeverity.low,
    status: OfficerAlertStatus.closed,
    createdAt: DateTime(2026, 12, 19, 10, 5),
    summary:
        'Consumer report regarding outer sleeve damage reviewed and resolved after operator confirmation.',
    relatedTrackingCode: 'MW-ZMB55301',
    assignedOfficer: 'Mphatso Kalua',
    closureSummary:
        'Operator documented corrective packaging check and recipient confirmed parcel contents intact.',
    evidence: [
      OfficerEvidenceItem(
        id: 'ev-105',
        title: 'Handover Confirmation Summary',
        type: 'Delivery Record (Simulated)',
        reference: 'POD-MNG-3310',
        capturedAt: DateTime(2026, 12, 20, 13, 25),
        summary:
            'Signed recipient acknowledgement confirmed no interior item damage.',
      ),
    ],
    notes: const [],
  ),
];

const List<OperatorPerformance> initialOperatorPerformance = [
  OperatorPerformance(
    name: 'Warm Heart Express Courier',
    licenceStatus: 'Active (Demo)',
    onTimeRatePercent: 94,
    activeParcels: 52,
    delayedParcels: 1,
    openAlerts: 0,
  ),
  OperatorPerformance(
    name: 'Lakeview Logistics MW',
    licenceStatus: 'Active (Demo)',
    onTimeRatePercent: 86,
    activeParcels: 41,
    delayedParcels: 4,
    openAlerts: 1,
  ),
  OperatorPerformance(
    name: 'Rift Courier Services',
    licenceStatus: 'Review Pending',
    onTimeRatePercent: 78,
    activeParcels: 22,
    delayedParcels: 3,
    openAlerts: 1,
  ),
  OperatorPerformance(
    name: 'Savannah Parcel Line',
    licenceStatus: 'Under Inquiry',
    onTimeRatePercent: 71,
    activeParcels: 13,
    delayedParcels: 1,
    openAlerts: 1,
  ),
];

final List<OfficerAuditEntry> initialOfficerAuditLog = [
  OfficerAuditEntry(
    id: 'aud-001',
    alertReference: 'ALT-2026-0139',
    action: 'Note Added',
    officerName: 'Kondwani Chirwa',
    details: 'Requested dispatch schedule clarification from Kanengo Hub.',
    timestamp: DateTime(2026, 12, 22, 11, 15),
  ),
  OfficerAuditEntry(
    id: 'aud-002',
    alertReference: 'ALT-2026-0134',
    action: 'Escalated',
    officerName: 'Kondwani Chirwa',
    details: 'Escalated to Tamala Moyo for regional supervisor review.',
    timestamp: DateTime(2026, 12, 21, 17, 5),
  ),
  OfficerAuditEntry(
    id: 'aud-003',
    alertReference: 'ALT-2026-0128',
    action: 'Closed',
    officerName: 'Mphatso Kalua',
    details: 'Closed after recipient confirmed parcel contents intact.',
    timestamp: DateTime(2026, 12, 20, 14, 10),
  ),
];
