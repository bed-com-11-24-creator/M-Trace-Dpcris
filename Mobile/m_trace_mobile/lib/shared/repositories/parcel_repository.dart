import 'package:m_trace_mobile/shared/models/app_result.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';

abstract interface class ParcelRepository {
  Future<AppResult<List<Parcel>>> getParcels();
  Future<AppResult<Parcel>> getByTrackingCode(String trackingCode);
  Future<AppResult<List<Parcel>>> getPendingSyncParcels();
}
