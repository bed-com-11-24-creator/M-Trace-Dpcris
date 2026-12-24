enum UserRole {
  fieldAgent,
  consumer,
  officer;

  String get displayName {
    switch (this) {
      case UserRole.fieldAgent:
        return 'Field Agent';
      case UserRole.consumer:
        return 'Consumer';
      case UserRole.officer:
        return 'MACRA Officer';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.fieldAgent:
        return 'Courier Operations';
      case UserRole.consumer:
        return 'Customer Tracking';
      case UserRole.officer:
        return 'Regulatory Oversight';
    }
  }
}
