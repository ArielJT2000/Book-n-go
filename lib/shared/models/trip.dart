import 'package:book_n_go/shared/models/trip_event.dart';

enum TripStatus { upcoming, active, completed }

/// Viaje armado por la agencia, o uno que llega de la plataforma que ya usan los agentes.
enum TripOrigin { own, supplied }

class Trip {
  const Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.imageUrl,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.events,
    this.description,
    this.includesFlight = false,
    this.origin = TripOrigin.own,
  });

  final String id;
  final String title;
  final String destination;
  final String imageUrl;
  final DateTime startDate;
  final DateTime endDate;
  final TripStatus status;
  final List<TripEvent> events;
  final String? description;
  final bool includesFlight;
  final TripOrigin origin;

  /// Un crucero o un hotel no entran al control de vuelos.
  bool get hasFlight =>
      includesFlight || events.any((event) => event.type == TripEventType.flight);

  int get durationDays => endDate.difference(startDate).inDays + 1;

  List<TripEvent> eventsForDay(DateTime day) {
    return events.where((e) {
      return e.startTime.year == day.year &&
          e.startTime.month == day.month &&
          e.startTime.day == day.day;
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  List<DateTime> get days {
    final result = <DateTime>[];
    var current = DateTime(startDate.year, startDate.month, startDate.day);
    final last = DateTime(endDate.year, endDate.month, endDate.day);
    while (!current.isAfter(last)) {
      result.add(current);
      current = current.add(const Duration(days: 1));
    }
    return result;
  }
}
