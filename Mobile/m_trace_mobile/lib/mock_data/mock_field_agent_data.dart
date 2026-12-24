import 'package:m_trace_mobile/features/field_agent/models/agent_activity.dart';

final List<AgentActivity> initialAgentActivities = [
  AgentActivity(
    id: 'act-001',
    type: AgentActivityType.statusUpdate,
    title: 'Parcel flagged at checkpoint',
    description: 'MW-KSG71204 queued offline after missing permit reference.',
    timestamp: DateTime(2026, 12, 23, 15, 5),
    trackingCode: 'MW-KSG71204',
    isPendingSync: true,
  ),
  AgentActivity(
    id: 'act-002',
    type: AgentActivityType.qrScan,
    title: 'QR label verified in transit',
    description: 'MW-LLW24019 scanned at Dedza Transit Checkpoint.',
    timestamp: DateTime(2026, 12, 23, 6, 40),
    trackingCode: 'MW-LLW24019',
  ),
  AgentActivity(
    id: 'act-003',
    type: AgentActivityType.registration,
    title: 'New parcel registered',
    description:
        'MW-LLW24019 registered for route Lilongwe to Blantyre, Limbe.',
    timestamp: DateTime(2026, 12, 22, 9, 15),
    trackingCode: 'MW-LLW24019',
  ),
  AgentActivity(
    id: 'act-004',
    type: AgentActivityType.sync,
    title: 'Batch synchronisation completed',
    description: '3 parcel manifests uploaded to simulated ledger.',
    timestamp: DateTime(2026, 12, 21, 18, 20),
  ),
];

final DateTime initialAgentLastSyncedAt = DateTime(2026, 12, 21, 18, 20);
