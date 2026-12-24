import 'package:m_trace_mobile/core/constants/app_constants.dart';
import 'package:m_trace_mobile/mock_data/mock_alerts.dart';
import 'package:m_trace_mobile/shared/models/app_result.dart';
import 'package:m_trace_mobile/shared/models/compliance_alert.dart';
import 'package:m_trace_mobile/shared/repositories/alert_repository.dart';

class MockAlertRepository implements AlertRepository {
  const MockAlertRepository();

  @override
  Future<AppResult<List<ComplianceAlert>>> getAlerts() async {
    await Future<void>.delayed(AppConstants.simulatedLatency);
    return AppSuccess<List<ComplianceAlert>>(
      List<ComplianceAlert>.unmodifiable(mockAlerts),
    );
  }

  @override
  Future<AppResult<ComplianceAlert>> getAlertById(String id) async {
    await Future<void>.delayed(AppConstants.simulatedLatency);
    for (final alert in mockAlerts) {
      if (alert.id == id) {
        return AppSuccess<ComplianceAlert>(alert);
      }
    }
    return const AppFailure<ComplianceAlert>('Compliance alert not found.');
  }
}
