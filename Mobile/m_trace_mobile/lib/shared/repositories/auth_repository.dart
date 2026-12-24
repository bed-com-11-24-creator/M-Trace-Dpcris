import 'package:m_trace_mobile/shared/models/app_result.dart';
import 'package:m_trace_mobile/shared/models/app_user.dart';
import 'package:m_trace_mobile/shared/models/user_role.dart';

abstract interface class AuthRepository {
  Future<AppResult<AppUser>> getDemoUserForRole(UserRole role);
  Future<AppResult<void>> signOut();
}
