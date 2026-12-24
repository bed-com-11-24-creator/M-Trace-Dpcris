import 'package:m_trace_mobile/shared/models/app_result.dart';
import 'package:m_trace_mobile/shared/models/compliance_alert.dart';

abstract interface class AlertRepository {
  Future<AppResult<List<ComplianceAlert>>> getAlerts();
  Future<AppResult<ComplianceAlert>> getAlertById(String id);
}
