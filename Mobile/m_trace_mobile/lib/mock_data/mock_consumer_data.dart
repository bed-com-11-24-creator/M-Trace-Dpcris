import 'package:m_trace_mobile/features/consumer/models/consumer_models.dart';

final List<ConsumerComplaint> initialConsumerComplaints = [
  ConsumerComplaint(
    id: 'cmp-001',
    referenceCode: 'CMP-2026-0412',
    trackingCode: 'MW-BLZ88412',
    category: ComplaintCategory.delayedDelivery,
    description:
        'Expected delivery in Mzuzu passed by 24 hours with no dispatch scan after Lilongwe Kanengo Hub.',
    status: ComplaintStatus.underReview,
    createdAt: DateTime(2026, 12, 23, 10, 20),
    evidenceFileName: 'receipt_scan_mzuzu.jpg',
  ),
  ConsumerComplaint(
    id: 'cmp-002',
    referenceCode: 'CMP-2026-0398',
    trackingCode: 'MW-ZMB55301',
    category: ComplaintCategory.damagedParcel,
    description:
        'Outer sleeve arrived slightly torn, though books inside remained intact.',
    status: ComplaintStatus.resolved,
    createdAt: DateTime(2026, 12, 20, 16, 45),
  ),
];

final List<ConsumerNotification> initialConsumerNotifications = [
  ConsumerNotification(
    id: 'ntf-001',
    title: 'Parcel passed Dedza checkpoint',
    message:
        'Shipment MW-LLW24019 is in transit along the M1 corridor toward Blantyre.',
    timestamp: DateTime(2026, 12, 23, 6, 45),
    trackingCode: 'MW-LLW24019',
  ),
  ConsumerNotification(
    id: 'ntf-002',
    title: 'Complaint status updated',
    message:
        'Case CMP-2026-0412 is now Under Review by the simulated support desk.',
    timestamp: DateTime(2026, 12, 23, 11, 5),
    trackingCode: 'MW-BLZ88412',
  ),
  ConsumerNotification(
    id: 'ntf-003',
    title: 'Delivery completed',
    message:
        'Parcel MW-ZMB55301 was delivered in Mangochi Boma. Leave a satisfaction rating.',
    timestamp: DateTime(2026, 12, 20, 13, 30),
    isRead: true,
    trackingCode: 'MW-ZMB55301',
  ),
];

final List<HelpMessage> initialHelpMessages = [
  HelpMessage(
    id: 'hlp-001',
    text:
        'Welcome to the M-TRACE Digital Help Assistant (Simulated). Ask about tracking parcels, identity verification, delivery delays, or filing a MACRA complaint.',
    isUser: false,
    timestamp: DateTime(2026, 12, 24, 9, 0),
  ),
];

const List<String> sampleEvidenceOptions = [
  'damaged_parcel_photo.jpg',
  'courier_receipt_lilongwe.jpg',
  'delivery_note_scan.png',
];
