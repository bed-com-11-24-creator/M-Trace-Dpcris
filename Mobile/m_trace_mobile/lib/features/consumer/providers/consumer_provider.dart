import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/features/consumer/models/consumer_models.dart';
import 'package:m_trace_mobile/mock_data/mock_consumer_data.dart';
import 'package:m_trace_mobile/mock_data/mock_parcels.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';

class ConsumerPortalState {
  const ConsumerPortalState({
    required this.parcels,
    required this.complaints,
    required this.notifications,
    required this.ratings,
    required this.helpMessages,
    this.isIdentityVerified = false,
    this.smsAlertsEnabled = true,
    this.emailAlertsEnabled = true,
    this.promotionalUpdatesEnabled = false,
  });

  final List<Parcel> parcels;
  final List<ConsumerComplaint> complaints;
  final List<ConsumerNotification> notifications;
  final List<DeliveryRating> ratings;
  final List<HelpMessage> helpMessages;
  final bool isIdentityVerified;
  final bool smsAlertsEnabled;
  final bool emailAlertsEnabled;
  final bool promotionalUpdatesEnabled;

  int get unreadNotificationCount =>
      notifications.where((item) => !item.isRead).length;

  int get deliveredCount =>
      parcels.where((parcel) => parcel.status == ParcelStatus.delivered).length;

  int get activeParcelCount =>
      parcels.where((parcel) => parcel.status != ParcelStatus.delivered).length;

  Parcel? findParcel(String trackingCode) {
    final normalized = trackingCode.trim().toUpperCase();
    for (final parcel in parcels) {
      if (parcel.trackingCode.toUpperCase() == normalized) {
        return parcel;
      }
    }
    return null;
  }

  DeliveryRating? ratingFor(String trackingCode) {
    final normalized = trackingCode.trim().toUpperCase();
    for (final rating in ratings) {
      if (rating.trackingCode.toUpperCase() == normalized) {
        return rating;
      }
    }
    return null;
  }

  ConsumerPortalState copyWith({
    List<Parcel>? parcels,
    List<ConsumerComplaint>? complaints,
    List<ConsumerNotification>? notifications,
    List<DeliveryRating>? ratings,
    List<HelpMessage>? helpMessages,
    bool? isIdentityVerified,
    bool? smsAlertsEnabled,
    bool? emailAlertsEnabled,
    bool? promotionalUpdatesEnabled,
  }) {
    return ConsumerPortalState(
      parcels: parcels ?? this.parcels,
      complaints: complaints ?? this.complaints,
      notifications: notifications ?? this.notifications,
      ratings: ratings ?? this.ratings,
      helpMessages: helpMessages ?? this.helpMessages,
      isIdentityVerified: isIdentityVerified ?? this.isIdentityVerified,
      smsAlertsEnabled: smsAlertsEnabled ?? this.smsAlertsEnabled,
      emailAlertsEnabled: emailAlertsEnabled ?? this.emailAlertsEnabled,
      promotionalUpdatesEnabled:
          promotionalUpdatesEnabled ?? this.promotionalUpdatesEnabled,
    );
  }
}

class ConsumerNotifier extends StateNotifier<ConsumerPortalState> {
  ConsumerNotifier() : super(_initialState());

  int _sequence = 200;

  static ConsumerPortalState _initialState() {
    return ConsumerPortalState(
      parcels: List<Parcel>.from(mockParcels),
      complaints: List<ConsumerComplaint>.from(initialConsumerComplaints),
      notifications:
          List<ConsumerNotification>.from(initialConsumerNotifications),
      ratings: const [],
      helpMessages: List<HelpMessage>.from(initialHelpMessages),
    );
  }

  void completeIdentityVerification() {
    state = state.copyWith(isIdentityVerified: true);
  }

  void resetIdentityVerification() {
    state = state.copyWith(isIdentityVerified: false);
  }

  ConsumerComplaint submitComplaint({
    required ComplaintCategory category,
    required String description,
    String? trackingCode,
    String? evidenceFileName,
  }) {
    _sequence += 1;
    final now = DateTime.now();
    final refCode = 'CMP-2026-0$_sequence';
    final cleanTracking = trackingCode?.trim().toUpperCase();
    final complaint = ConsumerComplaint(
      id: 'cmp-local-$_sequence',
      referenceCode: refCode,
      trackingCode:
          (cleanTracking == null || cleanTracking.isEmpty) ? null : cleanTracking,
      category: category,
      description: description.trim(),
      status: ComplaintStatus.submitted,
      createdAt: now,
      evidenceFileName: evidenceFileName,
    );

    final notification = ConsumerNotification(
      id: 'ntf-cmp-$_sequence',
      title: 'Complaint submitted ($refCode)',
      message:
          'Your ${category.label.toLowerCase()} report has been logged in simulated state.',
      timestamp: now,
      trackingCode: complaint.trackingCode,
    );

    state = state.copyWith(
      complaints: [complaint, ...state.complaints],
      notifications: [notification, ...state.notifications],
    );
    return complaint;
  }

  void markNotificationRead(String id) {
    final updated = state.notifications
        .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
        .toList();
    state = state.copyWith(notifications: updated);
  }

  void markAllNotificationsRead() {
    final updated =
        state.notifications.map((item) => item.copyWith(isRead: true)).toList();
    state = state.copyWith(notifications: updated);
  }

  void submitRating({
    required String trackingCode,
    required int stars,
    required String comment,
  }) {
    final normalized = trackingCode.trim().toUpperCase();
    final newRating = DeliveryRating(
      trackingCode: normalized,
      stars: stars,
      comment: comment.trim(),
      submittedAt: DateTime.now(),
    );

    final remaining = state.ratings
        .where((item) => item.trackingCode.toUpperCase() != normalized)
        .toList();
    state = state.copyWith(ratings: [newRating, ...remaining]);
  }

  void updatePreferences({
    bool? smsAlertsEnabled,
    bool? emailAlertsEnabled,
    bool? promotionalUpdatesEnabled,
  }) {
    state = state.copyWith(
      smsAlertsEnabled: smsAlertsEnabled,
      emailAlertsEnabled: emailAlertsEnabled,
      promotionalUpdatesEnabled: promotionalUpdatesEnabled,
    );
  }

  void sendHelpMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    _sequence += 1;
    final userMessage = HelpMessage(
      id: 'hlp-u-$_sequence',
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );

    final replyText = _buildSimulatedReply(trimmed.toLowerCase());
    final assistantMessage = HelpMessage(
      id: 'hlp-a-$_sequence',
      text: replyText,
      isUser: false,
      timestamp: DateTime.now().add(const Duration(milliseconds: 200)),
    );

    state = state.copyWith(
      helpMessages: [...state.helpMessages, userMessage, assistantMessage],
    );
  }

  String _buildSimulatedReply(String query) {
    if (query.contains('track') || query.contains('where') || query.contains('mw-')) {
      return 'Open Track Parcel from your dashboard and enter a code such as MW-LLW24019, MW-BLZ88412, or MW-ZMB55301 to view the 5-stage vertical timeline.';
    }
    if (query.contains('verify') || query.contains('identity') || query.contains('private')) {
      return 'Private parcel details such as phone numbers, declared value, and handover notes require simulated Identity Verification using any sample Malawi National ID format and demo OTP code.';
    }
    if (query.contains('complaint') || query.contains('damage') || query.contains('delay') || query.contains('missing')) {
      return 'Use Complaints to submit a category, description, and optional simulated evidence image. A local reference code (CMP-2026-XXXX) is generated immediately.';
    }
    if (query.contains('rate') || query.contains('rating') || query.contains('star')) {
      return 'Delivered parcels can be rated from 1 to 5 stars under Satisfaction Ratings to help monitor courier service quality.';
    }
    if (query.contains('macra') || query.contains('license') || query.contains('licence')) {
      return 'If you suspect an unlicensed courier operator, select the Unlicensed Operator category in the Complaints screen (simulated workflow for the DPCRIS challenge).';
    }
    return 'This simulated assistant can help with tracking codes (MW-XXXXXXXX), identity verification, delivery complaints, satisfaction ratings, and Malawi courier guidelines.';
  }
}

final consumerProvider =
    StateNotifierProvider<ConsumerNotifier, ConsumerPortalState>((ref) {
  return ConsumerNotifier();
});
