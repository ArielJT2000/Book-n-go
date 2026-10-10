enum TripEventType { flight, hotel, activity, transfer, note }

class TripEvent {
  const TripEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.startTime,
    this.endTime,
    this.location,
    this.details,
    this.relatedId,
  });

  final String id;
  final TripEventType type;
  final String title;
  final String subtitle;
  final DateTime startTime;
  final DateTime? endTime;
  final String? location;
  final Map<String, String>? details;
  final String? relatedId;
}
