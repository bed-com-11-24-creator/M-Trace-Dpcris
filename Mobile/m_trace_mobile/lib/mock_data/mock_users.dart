import 'package:m_trace_mobile/shared/models/app_user.dart';
import 'package:m_trace_mobile/shared/models/user_role.dart';

const List<AppUser> mockUsers = [
  AppUser(
    id: 'usr-agent-01',
    fullName: 'Chisomo Banda',
    email: 'chisomo.banda@example.mw',
    phoneNumber: '+265 991 000 101',
    role: UserRole.fieldAgent,
    organization: 'Warm Heart Express Courier',
    location: 'Lilongwe Area 3 Hub',
    isVerified: true,
  ),
  AppUser(
    id: 'usr-consumer-01',
    fullName: 'Thandiwe Phiri',
    email: 'thandiwe.phiri@example.mw',
    phoneNumber: '+265 882 000 204',
    role: UserRole.consumer,
    organization: 'Individual Account',
    location: 'Blantyre, Namiwawa',
    isVerified: true,
  ),
  AppUser(
    id: 'usr-officer-01',
    fullName: 'Kondwani Chirwa',
    email: 'kondwani.chirwa@example.mw',
    phoneNumber: '+265 999 000 309',
    role: UserRole.officer,
    organization: 'MACRA Postal Compliance Unit (Simulated)',
    location: 'Blantyre Head Office',
    isVerified: true,
  ),
];
