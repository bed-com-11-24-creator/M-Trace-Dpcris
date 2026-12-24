enum AgentActivityType {
  registration,
  statusUpdate,
  qrScan,
  sync;

  String get label {
    switch (this) {
      case AgentActivityType.registration:
        return 'Registration';
      case AgentActivityType.statusUpdate:
        return 'Status Update';
      case AgentActivityType.qrScan:
        return 'QR Scan';
      case AgentActivityType.sync:
        return 'Synchronisation';
    }
  }
}

class AgentActivity {
  const AgentActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    this.trackingCode,
    this.isPendingSync = false,
  });

  final String id;
  final AgentActivityType type;
  final String title;
  final String description;
  final DateTime timestamp;
  final String? trackingCode;
  final bool isPendingSync;

  AgentActivity copyWith({
    bool? isPendingSync,
  }) {
    return AgentActivity(
      id: id,
      type: type,
      title: title,
      description: description,
      timestamp: timestamp,
      trackingCode: trackingCode,
      isPendingSync: isPendingSync ?? this.isPendingSync,
    );
  }
}
