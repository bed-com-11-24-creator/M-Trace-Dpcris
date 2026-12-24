import 'package:m_trace_mobile/shared/models/parcel_event.dart';

enum ParcelStatus {
  registered,
  inTransit,
  atHub,
  outForDelivery,
  delivered,
  delayed,
  flagged;

  String get label {
    switch (this) {
      case ParcelStatus.registered:
        return 'Registered';
      case ParcelStatus.inTransit:
        return 'In Transit';
      case ParcelStatus.atHub:
        return 'At Sorting Hub';
      case ParcelStatus.outForDelivery:
        return 'Out for Delivery';
      case ParcelStatus.delivered:
        return 'Delivered';
      case ParcelStatus.delayed:
        return 'Delayed';
      case ParcelStatus.flagged:
        return 'Compliance Flag';
    }
  }
}

enum ParcelServiceType {
  standard,
  express,
  sameDayHub,
  fragilePriority;

  String get label {
    switch (this) {
      case ParcelServiceType.standard:
        return 'Standard Ground';
      case ParcelServiceType.express:
        return 'Express Inter-City';
      case ParcelServiceType.sameDayHub:
        return 'Same-Day Hub';
      case ParcelServiceType.fragilePriority:
        return 'Fragile Priority';
    }
  }

  int get estimatedDays {
    switch (this) {
      case ParcelServiceType.standard:
        return 3;
      case ParcelServiceType.express:
        return 1;
      case ParcelServiceType.sameDayHub:
        return 0;
      case ParcelServiceType.fragilePriority:
        return 2;
    }
  }

  double get ratePerKgMwk {
    switch (this) {
      case ParcelServiceType.standard:
        return 4500;
      case ParcelServiceType.express:
        return 8500;
      case ParcelServiceType.sameDayHub:
        return 12000;
      case ParcelServiceType.fragilePriority:
        return 10500;
    }
  }
}

class Parcel {
  const Parcel({
    required this.id,
    required this.trackingCode,
    required this.senderName,
    required this.recipientName,
    required this.origin,
    required this.destination,
    required this.courierName,
    required this.weightKg,
    required this.declaredValueMwk,
    required this.status,
    required this.registeredAt,
    required this.estimatedDelivery,
    required this.events,
    this.senderPhone = '+265 991 000 000',
    this.recipientPhone = '+265 882 000 000',
    this.description = 'General courier package',
    this.serviceType = ParcelServiceType.standard,
    this.isPendingSync = false,
  });

  final String id;
  final String trackingCode;
  final String senderName;
  final String senderPhone;
  final String recipientName;
  final String recipientPhone;
  final String origin;
  final String destination;
  final String courierName;
  final double weightKg;
  final double declaredValueMwk;
  final String description;
  final ParcelServiceType serviceType;
  final ParcelStatus status;
  final DateTime registeredAt;
  final DateTime estimatedDelivery;
  final List<ParcelEvent> events;
  final bool isPendingSync;

  Parcel copyWith({
    ParcelStatus? status,
    List<ParcelEvent>? events,
    bool? isPendingSync,
    String? description,
    ParcelServiceType? serviceType,
  }) {
    return Parcel(
      id: id,
      trackingCode: trackingCode,
      senderName: senderName,
      senderPhone: senderPhone,
      recipientName: recipientName,
      recipientPhone: recipientPhone,
      origin: origin,
      destination: destination,
      courierName: courierName,
      weightKg: weightKg,
      declaredValueMwk: declaredValueMwk,
      description: description ?? this.description,
      serviceType: serviceType ?? this.serviceType,
      status: status ?? this.status,
      registeredAt: registeredAt,
      estimatedDelivery: estimatedDelivery,
      events: events ?? this.events,
      isPendingSync: isPendingSync ?? this.isPendingSync,
    );
  }
}
