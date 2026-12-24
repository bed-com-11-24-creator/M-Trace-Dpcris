class AppStrings {
  const AppStrings._();

  static const String prototypeNoticeTitle = 'Simulated Prototype Environment';
  static const String prototypeNoticeBody =
      'All data, accounts, and actions shown in this build are simulated using local mock repositories. '
      'Mock role selection is for demonstration only and does not provide real authentication or security.';

  static const String roleSelectionTitle = 'Select Demonstration Role';
  static const String roleSelectionSubtitle =
      'Choose a workspace to explore the simulated M-TRACE frontend.';

  static const String fieldAgentTitle = 'Field Agent';
  static const String fieldAgentSubtitle =
      'Register parcels, scan QR labels, update custody status, and manage offline queues.';

  static const String consumerTitle = 'Consumer';
  static const String consumerSubtitle =
      'Track deliveries, view parcel timelines, verify identity, and submit courier complaints.';

  static const String officerTitle = 'MACRA Officer';
  static const String officerSubtitle =
      'Monitor compliance alerts, inspect evidence, escalate cases, and audit operator activity.';

  static const String switchRole = 'Switch Role';
  static const String enterWorkspace = 'Open Workspace';
  static const String simulatedLabel = 'Simulated Data';
  static const String retry = 'Retry';
}
