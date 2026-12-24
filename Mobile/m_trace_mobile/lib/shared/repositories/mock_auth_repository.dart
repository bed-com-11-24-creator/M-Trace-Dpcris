import 'package:m_trace_mobile/core/constants/app_constants.dart';
import 'package:m_trace_mobile/mock_data/mock_users.dart';
import 'package:m_trace_mobile/shared/models/app_result.dart';
import 'package:m_trace_mobile/shared/models/app_user.dart';
import 'package:m_trace_mobile/shared/models/user_role.dart';
import 'package:m_trace_mobile/shared/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  @override
  Future<AppResult<AppUser>> getDemoUserForRole(UserRole role) async {
    await Future<void>.delayed(AppConstants.simulatedLatency);
    for (final user in mockUsers) {
      if (user.role == role) {
        return AppSuccess<AppUser>(user);
      }
    }
    return const AppFailure<AppUser>('No simulated profile found for this role.');
  }

  @override
  Future<AppResult<void>> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return const AppSuccess<void>(null);
  }
}
