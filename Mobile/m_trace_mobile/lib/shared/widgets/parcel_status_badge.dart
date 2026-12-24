import 'package:flutter/material.dart';
import 'package:m_trace_mobile/shared/models/parcel.dart';
import 'package:m_trace_mobile/shared/widgets/status_badge.dart';

class ParcelStatusBadge extends StatelessWidget {
  const ParcelStatusBadge({
    required this.status,
    super.key,
  });

  final ParcelStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (status) {
      ParcelStatus.registered => (
          StatusBadgeTone.neutral,
          Icons.inventory_2_outlined,
        ),
      ParcelStatus.inTransit => (
          StatusBadgeTone.primary,
          Icons.local_shipping_outlined,
        ),
      ParcelStatus.atHub => (
          StatusBadgeTone.warning,
          Icons.warehouse_outlined,
        ),
      ParcelStatus.outForDelivery => (
          StatusBadgeTone.warning,
          Icons.delivery_dining_outlined,
        ),
      ParcelStatus.delivered => (
          StatusBadgeTone.success,
          Icons.check_circle_outline,
        ),
      ParcelStatus.delayed => (
          StatusBadgeTone.warning,
          Icons.schedule_outlined,
        ),
      ParcelStatus.flagged => (
          StatusBadgeTone.error,
          Icons.flag_outlined,
        ),
    };

    return StatusBadge(
      label: status.label,
      tone: tone,
      icon: icon,
    );
  }
}
