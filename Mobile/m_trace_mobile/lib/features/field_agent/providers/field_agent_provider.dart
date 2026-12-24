import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/features/field_agent/models/agent_activity.dart';
import 'package:m_trace_mobile/mock_data/mock_field_agent_data.dart';
import 'package:m_trace_mobile/mock_data/mock_parcels.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/models/parcel_event.dart';

class NewParcelInput {
  const NewParcelInput({
    required this.senderName,
    required this.senderPhone,
    required this.recipientName,
    required this.recipientPhone,
    required this.origin,
    required this.destination,
    required this.weightKg,
    required this.description,
    required this.serviceType,
  });

  final String senderName;
  final String senderPhone;
  final String recipientName;
  final String recipientPhone;
  final String origin;
  final String destination;
  final double weightKg;
  final String description;
  final ParcelServiceType serviceType;
}

class FieldAgentState {
  const FieldAgentState({
    required this.parcels,
    required this.activities,
    this.isOffline = false,
    this.isSyncing = false,
    this.simulateSyncFailure = false,
    this.syncErrorMessage,
    this.lastSyncedAt,
  });

  final List<Parcel> parcels;
  final List<AgentActivity> activities;
  final bool isOffline;
  final bool isSyncing;
  final bool simulateSyncFailure;
  final String? syncErrorMessage;
  final DateTime? lastSyncedAt;

  List<Parcel> get pendingSyncParcels =>
      parcels.where((parcel) => parcel.isPendingSync).toList();

  int get deliveredCount =>
      parcels.where((parcel) => parcel.status == ParcelStatus.delivered).length;

  int get inTransitCount => parcels
      .where(
        (parcel) =>
            parcel.status == ParcelStatus.inTransit ||
            parcel.status == ParcelStatus.atHub ||
            parcel.status == ParcelStatus.outForDelivery,
      )
      .length;

  int get flaggedCount =>
      parcels.where((parcel) => parcel.status == ParcelStatus.flagged).length;

  Parcel? findByTrackingCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final parcel in parcels) {
      if (parcel.trackingCode.toUpperCase() == normalized) {
        return parcel;
      }
    }
    return null;
  }

  FieldAgentState copyWith({
    List<Parcel>? parcels,
    List<AgentActivity>? activities,
    bool? isOffline,
    bool? isSyncing,
    bool? simulateSyncFailure,
    String? syncErrorMessage,
    bool clearSyncError = false,
    DateTime? lastSyncedAt,
  }) {
    return FieldAgentState(
      parcels: parcels ?? this.parcels,
      activities: activities ?? this.activities,
      isOffline: isOffline ?? this.isOffline,
      isSyncing: isSyncing ?? this.isSyncing,
      simulateSyncFailure: simulateSyncFailure ?? this.simulateSyncFailure,
      syncErrorMessage:
          clearSyncError ? null : (syncErrorMessage ?? this.syncErrorMessage),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

class FieldAgentNotifier extends StateNotifier<FieldAgentState> {
  FieldAgentNotifier() : super(_initialState());

  int _sequence = 100;

  static FieldAgentState _initialState() {
    return FieldAgentState(
      parcels: List<Parcel>.from(mockParcels),
      activities: List<AgentActivity>.from(initialAgentActivities),
      lastSyncedAt: initialAgentLastSyncedAt,
    );
  }

  void toggleOfflineMode(bool offline) {
    state = state.copyWith(
      isOffline: offline,
      clearSyncError: true,
    );
  }

  void toggleSimulateSyncFailure(bool value) {
    state = state.copyWith(
      simulateSyncFailure: value,
      clearSyncError: true,
    );
  }

  String _generateTrackingCode(String origin) {
    final letters = origin.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
    final prefix = letters.length >= 3 ? letters.substring(0, 3) : 'MWI';
    final numeric = (26000 + _sequence * 7).toString().padLeft(5, '0');
    return 'MW-$prefix$numeric';
  }

  Parcel registerParcel(NewParcelInput input, {required String agentName}) {
    _sequence += 1;
    final now = DateTime.now();
    final trackingCode = _generateTrackingCode(input.origin);
    final declaredValue =
        (input.weightKg * input.serviceType.ratePerKgMwk * 3).roundToDouble();
    final isOffline = state.isOffline;

    final newParcel = Parcel(
      id: 'pcl-local-$_sequence',
      trackingCode: trackingCode,
      senderName: input.senderName.trim(),
      senderPhone: input.senderPhone.trim(),
      recipientName: input.recipientName.trim(),
      recipientPhone: input.recipientPhone.trim(),
      origin: input.origin.trim(),
      destination: input.destination.trim(),
      courierName: 'Warm Heart Express Courier',
      weightKg: input.weightKg,
      declaredValueMwk: declaredValue,
      description: input.description.trim(),
      serviceType: input.serviceType,
      status: ParcelStatus.registered,
      registeredAt: now,
      estimatedDelivery:
          now.add(Duration(days: input.serviceType.estimatedDays)),
      isPendingSync: isOffline,
      events: [
        ParcelEvent(
          id: 'evt-local-$_sequence',
          title: isOffline
              ? 'Parcel registered offline (queued for sync)'
              : 'Parcel registered at origin desk',
          location: input.origin.trim(),
          timestamp: now,
          recordedBy: agentName,
          notes: input.description.trim(),
        ),
      ],
    );

    final activity = AgentActivity(
      id: 'act-local-$_sequence',
      type: AgentActivityType.registration,
      title: isOffline
          ? 'Parcel registered offline'
          : 'New parcel registered',
      description:
          '$trackingCode registered for ${input.origin.trim()} to ${input.destination.trim()}.',
      timestamp: now,
      trackingCode: trackingCode,
      isPendingSync: isOffline,
    );

    state = state.copyWith(
      parcels: [newParcel, ...state.parcels],
      activities: [activity, ...state.activities],
    );
    return newParcel;
  }

  Parcel? updateParcelStatus({
    required String trackingCode,
    required ParcelStatus newStatus,
    required String location,
    required String agentName,
    String? notes,
  }) {
    final normalized = trackingCode.trim().toUpperCase();
    final index = state.parcels.indexWhere(
      (parcel) => parcel.trackingCode.toUpperCase() == normalized,
    );
    if (index == -1) {
      return null;
    }

    _sequence += 1;
    final now = DateTime.now();
    final isOffline = state.isOffline;
    final current = state.parcels[index];
    final cleanNotes = notes?.trim();

    final event = ParcelEvent(
      id: 'evt-upd-$_sequence',
      title: 'Status updated to ${newStatus.label}',
      location: location.trim(),
      timestamp: now,
      recordedBy: agentName,
      notes: (cleanNotes == null || cleanNotes.isEmpty) ? null : cleanNotes,
    );

    final updated = current.copyWith(
      status: newStatus,
      events: [...current.events, event],
      isPendingSync: isOffline || current.isPendingSync,
    );

    final updatedParcels = List<Parcel>.from(state.parcels);
    updatedParcels[index] = updated;

    final activity = AgentActivity(
      id: 'act-upd-$_sequence',
      type: AgentActivityType.statusUpdate,
      title: isOffline
          ? 'Status update queued offline'
          : 'Parcel status updated',
      description:
          '${updated.trackingCode} moved to ${newStatus.label} at ${location.trim()}.',
      timestamp: now,
      trackingCode: updated.trackingCode,
      isPendingSync: isOffline,
    );

    state = state.copyWith(
      parcels: updatedParcels,
      activities: [activity, ...state.activities],
    );
    return updated;
  }

  void recordScan(String trackingCode, {required bool found}) {
    _sequence += 1;
    final normalized = trackingCode.trim().toUpperCase();
    final now = DateTime.now();

    final activity = AgentActivity(
      id: 'act-scan-$_sequence',
      type: AgentActivityType.qrScan,
      title: found ? 'QR code scanned' : 'QR scan not matched',
      description: found
          ? '$normalized matched an active parcel record (simulated scan).'
          : 'No parcel matched code $normalized in local mock data.',
      timestamp: now,
      trackingCode: found ? normalized : null,
    );

    state = state.copyWith(
      activities: [activity, ...state.activities],
    );
  }

  Future<bool> syncPendingItems() async {
    if (state.isSyncing) {
      return false;
    }

    if (state.isOffline) {
      state = state.copyWith(
        syncErrorMessage:
            'Offline mode is active. Switch back online to run simulated synchronisation.',
      );
      return false;
    }

    final pendingCount = state.pendingSyncParcels.length;
    if (pendingCount == 0) {
      return true;
    }

    state = state.copyWith(isSyncing: true, clearSyncError: true);
    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (state.simulateSyncFailure) {
      state = state.copyWith(
        isSyncing: false,
        syncErrorMessage:
            'Simulated network timeout. Your queued items remain safely stored locally.',
      );
      return false;
    }

    _sequence += 1;
    final now = DateTime.now();
    final syncedParcels = state.parcels
        .map((parcel) =>
            parcel.isPendingSync ? parcel.copyWith(isPendingSync: false) : parcel)
        .toList();
    final syncedActivities = state.activities
        .map((activity) => activity.isPendingSync
            ? activity.copyWith(isPendingSync: false)
            : activity)
        .toList();

    final syncActivity = AgentActivity(
      id: 'act-sync-$_sequence',
      type: AgentActivityType.sync,
      title: 'Simulated synchronisation completed',
      description:
          '$pendingCount queued parcel ${pendingCount == 1 ? 'record' : 'records'} synced locally.',
      timestamp: now,
    );

    state = state.copyWith(
      parcels: syncedParcels,
      activities: [syncActivity, ...syncedActivities],
      isSyncing: false,
      lastSyncedAt: now,
      clearSyncError: true,
    );
    return true;
  }
}

final fieldAgentProvider =
    StateNotifierProvider<FieldAgentNotifier, FieldAgentState>((ref) {
  return FieldAgentNotifier();
});
