class ParcelEvent {
  const ParcelEvent({
    required this.id,
    required this.title,
    required this.location,
    required this.timestamp,
    required this.recordedBy,
    this.notes,
  });

  final String id;
  final String title;
  final String location;
  final DateTime timestamp;
  final String recordedBy;
  final String? notes;
}
