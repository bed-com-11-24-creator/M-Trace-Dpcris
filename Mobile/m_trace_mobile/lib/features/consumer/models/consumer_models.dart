enum ComplaintCategory {
  delayedDelivery,
  damagedParcel,
  missingParcel,
  incorrectCharges,
  poorService,
  unlicensedOperator;

  String get label {
    switch (this) {
      case ComplaintCategory.delayedDelivery:
        return 'Delayed Delivery';
      case ComplaintCategory.damagedParcel:
        return 'Damaged Parcel';
      case ComplaintCategory.missingParcel:
        return 'Missing Parcel';
      case ComplaintCategory.incorrectCharges:
        return 'Incorrect Charges';
      case ComplaintCategory.poorService:
        return 'Poor Service';
      case ComplaintCategory.unlicensedOperator:
        return 'Unlicensed Operator';
    }
  }
}

enum ComplaintStatus {
  submitted,
  underReview,
  resolved;

  String get label {
    switch (this) {
      case ComplaintStatus.submitted:
        return 'Submitted';
      case ComplaintStatus.underReview:
        return 'Under Review';
      case ComplaintStatus.resolved:
        return 'Resolved';
    }
  }
}

class ConsumerComplaint {
  const ConsumerComplaint({
    required this.id,
    required this.referenceCode,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAt,
    this.trackingCode,
    this.evidenceFileName,
  });

  final String id;
  final String referenceCode;
  final ComplaintCategory category;
  final String description;
  final ComplaintStatus status;
  final DateTime createdAt;
  final String? trackingCode;
  final String? evidenceFileName;
}

class ConsumerNotification {
  const ConsumerNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    this.trackingCode,
  });

  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final String? trackingCode;

  ConsumerNotification copyWith({bool? isRead}) {
    return ConsumerNotification(
      id: id,
      title: title,
      message: message,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      trackingCode: trackingCode,
    );
  }
}

class DeliveryRating {
  const DeliveryRating({
    required this.trackingCode,
    required this.stars,
    required this.comment,
    required this.submittedAt,
  });

  final String trackingCode;
  final int stars;
  final String comment;
  final DateTime submittedAt;
}

class HelpMessage {
  const HelpMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
}

class TrackingStageItem {
  const TrackingStageItem({
    required this.title,
    required this.subtitle,
    required this.isCompleted,
    required this.isCurrent,
    this.timestamp,
    this.location,
  });

  final String title;
  final String subtitle;
  final bool isCompleted;
  final bool isCurrent;
  final DateTime? timestamp;
  final String? location;
}
