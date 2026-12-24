class AppRoutes {
  const AppRoutes._();

  static const String roleSelection = '/';

  static const String fieldAgent = '/field-agent';
  static const String fieldAgentRegister = '/field-agent/register';
  static const String fieldAgentParcels = '/field-agent/parcels';
  static const String fieldAgentUpdateStatus = '/field-agent/update-status';
  static const String fieldAgentScan = '/field-agent/scan';
  static const String fieldAgentPendingSync = '/field-agent/pending-sync';
  static const String fieldAgentActivities = '/field-agent/activities';

  static const String consumer = '/consumer';
  static const String consumerTrack = '/consumer/track';
  static const String consumerParcels = '/consumer/parcels';
  static const String consumerVerify = '/consumer/verify';
  static const String consumerComplaints = '/consumer/complaints';
  static const String consumerNotifications = '/consumer/notifications';
  static const String consumerRatings = '/consumer/ratings';
  static const String consumerProfile = '/consumer/profile';
  static const String consumerHelp = '/consumer/help';

  static const String officer = '/officer';
  static const String officerDashboard = '/officer/dashboard';
  static const String officerAlerts = '/officer/alerts';
  static const String officerActivity = '/officer/activity';

  static String fieldAgentParcelDetail(String trackingCode) {
    return '/field-agent/parcels/${trackingCode.trim().toUpperCase()}';
  }

  static String consumerParcelDetail(String trackingCode) {
    return '/consumer/parcels/${trackingCode.trim().toUpperCase()}';
  }

  static String officerAlertDetail(String alertId) {
    return '/officer/alerts/$alertId';
  }

  static String officerAlertEvidence(String alertId) {
    return '/officer/alerts/$alertId/evidence';
  }
}
