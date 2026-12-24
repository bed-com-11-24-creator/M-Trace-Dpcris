import 'package:m_trace_mobile/core/constants/app_constants.dart';
import 'package:m_trace_mobile/mock_data/mock_parcels.dart';
import 'package:m_trace_mobile/shared/models/app_result.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/repositories/parcel_repository.dart';

class MockParcelRepository implements ParcelRepository {
  const MockParcelRepository();

  @override
  Future<AppResult<List<Parcel>>> getParcels() async {
    await Future<void>.delayed(AppConstants.simulatedLatency);
    return AppSuccess<List<Parcel>>(List<Parcel>.unmodifiable(mockParcels));
  }

  @override
  Future<AppResult<Parcel>> getByTrackingCode(String trackingCode) async {
    await Future<void>.delayed(AppConstants.simulatedLatency);
    final normalized = trackingCode.trim().toUpperCase();
    for (final parcel in mockParcels) {
      if (parcel.trackingCode.toUpperCase() == normalized) {
        return AppSuccess<Parcel>(parcel);
      }
    }
    return AppFailure<Parcel>('Parcel $normalized was not found in mock data.');
  }

  @override
  Future<AppResult<List<Parcel>>> getPendingSyncParcels() async {
    await Future<void>.delayed(AppConstants.simulatedLatency);
    final pending = mockParcels.where((parcel) => parcel.isPendingSync).toList();
    return AppSuccess<List<Parcel>>(List<Parcel>.unmodifiable(pending));
  }
}
