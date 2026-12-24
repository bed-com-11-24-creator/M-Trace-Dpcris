import 'package:m_trace_mobile/shared/models/user_role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.organization,
    required this.location,
    this.isVerified = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final UserRole role;
  final String organization;
  final String location;
  final bool isVerified;
}
