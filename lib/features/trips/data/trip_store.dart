import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:book_n_go/shared/models/trip.dart';
import 'package:book_n_go/shared/models/trip_event.dart';

/// Viajes del cliente en `users/{uid}/trips`. El teléfono solo los lee.
class TripStore {
  static Stream<List<Trip>> watch(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('trips')
        .snapshots()
        .map((snapshot) {
          final trips = <Trip>[];
          for (final doc in snapshot.docs) {
            final trip = _fromDoc(doc);
            if (trip != null) trips.add(trip);
          }
          trips.sort((a, b) => a.startDate.compareTo(b.startDate));
          return trips;
        });
  }

  static Stream<Trip?> watchOne(String uid, String tripId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('trips')
        .doc(tripId)
        .snapshots()
        .map(_fromDoc);
  }
}

Trip? _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data();
  if (data == null) return null;
  final start = _date(data['startDate']);
  if (start == null) return null;
  final end = _date(data['endDate']) ?? start;
  final events = _events(data['events']);
  final includesFlight = data['includesFlight'] == true;
  return Trip(
    id: doc.id,
    title: _text(data['title'], 'Viaje'),
    destination: _text(data['destination'], ''),
    imageUrl: _text(data['imageUrl'], ''),
    startDate: start,
    endDate: end.isBefore(start) ? start : end,
    status: _status(data['status']),
    description: data['description'] is String ? data['description'] as String : null,
    includesFlight: includesFlight,
    origin: data['source'] == 'supplied' ? TripOrigin.supplied : TripOrigin.own,
    events: events,
  );
}

List<TripEvent> _events(Object? raw) {
  if (raw is! List) return const [];
  final events = <TripEvent>[];
  for (var index = 0; index < raw.length; index++) {
    final item = raw[index];
    if (item is! Map) continue;
    final start = _date(item['startTime']);
    if (start == null) continue;
    events.add(
      TripEvent(
        id: _text(item['id'], '$index'),
        type: _eventType(item['type']),
        title: _text(item['title'], 'Actividad'),
        subtitle: _text(item['subtitle'], ''),
        startTime: start,
        endTime: _date(item['endTime']),
        location: item['location'] is String ? item['location'] as String : null,
        details: _details(item),
      ),
    );
  }
  return events;
}

Map<String, String>? _details(Map<dynamic, dynamic> item) {
  final details = <String, String>{};
  final raw = item['details'];
  if (raw is Map) {
    for (final entry in raw.entries) {
      if (entry.value == null) continue;
      details['${entry.key}'] = '${entry.value}';
    }
  }
  const keys = [
    'flightNumber',
    'airline',
    'departureAirport',
    'arrivalAirport',
    'departureCity',
    'arrivalCity',
    'departureTerminal',
    'departureGate',
    'arrivalTerminal',
    'arrivalGate',
    'status',
    'punctuality',
    'departureScheduled',
    'departureEstimated',
    'departureActual',
    'departureRunway',
    'arrivalScheduled',
    'arrivalEstimated',
    'arrivalActual',
    'arrivalRunway',
    'departureTimezone',
    'arrivalTimezone',
    'seat',
  ];
  for (final key in keys) {
    final value = item[key];
    if (value == null) continue;
    details[key] = '$value';
  }
  return details.isEmpty ? null : details;
}

DateTime? _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value);
  return null;
}

String _text(Object? value, String fallback) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return fallback;
}

TripStatus _status(Object? value) {
  return switch (value) {
    'active' => TripStatus.active,
    'completed' => TripStatus.completed,
    _ => TripStatus.upcoming,
  };
}

TripEventType _eventType(Object? value) {
  return switch (value) {
    'flight' => TripEventType.flight,
    'hotel' => TripEventType.hotel,
    'activity' => TripEventType.activity,
    'transfer' => TripEventType.transfer,
    _ => TripEventType.note,
  };
}
