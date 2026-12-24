import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/features/officer/models/officer_models.dart';
import 'package:m_trace_mobile/mock_data/mock_officer_data.dart';

class OfficerState {
  const OfficerState({
    required this.alerts,
    required this.operators,
    required this.auditLog,
    this.isMfaVerified = false,
    this.activeParcelsCount = 128,
    this.delayedParcelsCount = 9,
    this.openComplaintsCount = 14,
  });

  final List<OfficerAlert> alerts;
  final List<OperatorPerformance> operators;
  final List<OfficerAuditEntry> auditLog;
  final bool isMfaVerified;
  final int activeParcelsCount;
  final int delayedParcelsCount;
  final int openComplaintsCount;

  static const List<String> availableOfficers = availableOfficerNames;

  int get openAlertsCount =>
      alerts.where((alert) => alert.status != OfficerAlertStatus.closed).length;

  int get escalatedAlertsCount => alerts
      .where((alert) => alert.status == OfficerAlertStatus.escalated)
      .length;

  OfficerAlert? findAlertById(String id) {
    for (final alert in alerts) {
      if (alert.id == id) {
        return alert;
      }
    }
    return null;
  }

  OfficerState copyWith({
    List<OfficerAlert>? alerts,
    List<OperatorPerformance>? operators,
    List<OfficerAuditEntry>? auditLog,
    bool? isMfaVerified,
  }) {
    return OfficerState(
      alerts: alerts ?? this.alerts,
      operators: operators ?? this.operators,
      auditLog: auditLog ?? this.auditLog,
      isMfaVerified: isMfaVerified ?? this.isMfaVerified,
      activeParcelsCount: activeParcelsCount,
      delayedParcelsCount: delayedParcelsCount,
      openComplaintsCount: openComplaintsCount,
    );
  }
}

class OfficerNotifier extends StateNotifier<OfficerState> {
  OfficerNotifier() : super(_initialState());

  int _sequence = 300;

  static OfficerState _initialState() {
    return OfficerState(
      alerts: List<OfficerAlert>.from(initialOfficerAlerts),
      operators: List<OperatorPerformance>.from(initialOperatorPerformance),
      auditLog: List<OfficerAuditEntry>.from(initialOfficerAuditLog),
    );
  }

  void completeMfaVerification() {
    state = state.copyWith(isMfaVerified: true);
  }

  void resetMfaVerification() {
    state = state.copyWith(isMfaVerified: false);
  }

  void _updateAlert({
    required String alertId,
    required OfficerAlert Function(OfficerAlert) updater,
    required String action,
    required String details,
    required String officerName,
  }) {
    _sequence += 1;
    final now = DateTime.now();
    String? referenceCode;

    final updatedAlerts = state.alerts.map((alert) {
      if (alert.id != alertId) {
        return alert;
      }
      referenceCode = alert.referenceCode;
      return updater(alert);
    }).toList();

    if (referenceCode == null) {
      return;
    }

    final entry = OfficerAuditEntry(
      id: 'aud-local-$_sequence',
      alertReference: referenceCode!,
      action: action,
      officerName: officerName,
      details: details,
      timestamp: now,
    );

    state = state.copyWith(
      alerts: updatedAlerts,
      auditLog: [entry, ...state.auditLog],
    );
  }

  void acknowledgeAlert(String alertId, {required String officerName}) {
    _updateAlert(
      alertId: alertId,
      officerName: officerName,
      action: 'Acknowledged',
      details: 'Officer acknowledged alert for initial triage.',
      updater: (alert) => alert.copyWith(
        status: OfficerAlertStatus.acknowledged,
        assignedOfficer: alert.assignedOfficer ?? officerName,
      ),
    );
  }

  void assignAlert({
    required String alertId,
    required String assignee,
    required String actorName,
  }) {
    _updateAlert(
      alertId: alertId,
      officerName: actorName,
      action: 'Assigned',
      details: 'Assigned case to $assignee.',
      updater: (alert) => alert.copyWith(
        assignedOfficer: assignee,
        status: alert.status == OfficerAlertStatus.open
            ? OfficerAlertStatus.underReview
            : alert.status,
      ),
    );
  }

  void addReviewNote({
    required String alertId,
    required String content,
    required String officerName,
  }) {
    _sequence += 1;
    final note = OfficerReviewNote(
      id: 'note-local-$_sequence',
      author: officerName,
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    _updateAlert(
      alertId: alertId,
      officerName: officerName,
      action: 'Note Added',
      details: content.trim(),
      updater: (alert) => alert.copyWith(
        notes: [note, ...alert.notes],
      ),
    );
  }

  void escalateAlert({
    required String alertId,
    required String reason,
    required String officerName,
  }) {
    _updateAlert(
      alertId: alertId,
      officerName: officerName,
      action: 'Escalated',
      details: reason.trim(),
      updater: (alert) => alert.copyWith(
        status: OfficerAlertStatus.escalated,
        escalationReason: reason.trim(),
      ),
    );
  }

  void closeAlert({
    required String alertId,
    required String summary,
    required String officerName,
  }) {
    _updateAlert(
      alertId: alertId,
      officerName: officerName,
      action: 'Closed',
      details: summary.trim(),
      updater: (alert) => alert.copyWith(
        status: OfficerAlertStatus.closed,
        closureSummary: summary.trim(),
      ),
    );
  }
}

final officerProvider =
    StateNotifierProvider<OfficerNotifier, OfficerState>((ref) {
  return OfficerNotifier();
});
