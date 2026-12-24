import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/shared/repositories/alert_repository.dart';
import 'package:m_trace_mobile/shared/repositories/auth_repository.dart';
import 'package:m_trace_mobile/shared/repositories/mock_alert_repository.dart';
import 'package:m_trace_mobile/shared/repositories/mock_auth_repository.dart';
import 'package:m_trace_mobile/shared/repositories/mock_parcel_repository.dart';
import 'package:m_trace_mobile/shared/repositories/parcel_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return const MockAuthRepository();
});

final parcelRepositoryProvider = Provider<ParcelRepository>((ref) {
  return const MockParcelRepository();
});

final alertRepositoryProvider = Provider<AlertRepository>((ref) {
  return const MockAlertRepository();
});
