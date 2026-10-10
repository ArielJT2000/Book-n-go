import 'package:book_n_go/shared/models/flight.dart';
import 'package:book_n_go/shared/models/hotel.dart';
import 'package:book_n_go/shared/models/travel_package.dart';
import 'package:book_n_go/shared/models/trip.dart';
import 'package:book_n_go/shared/models/trip_event.dart';

class TravelDocument {
  const TravelDocument({
    required this.id,
    required this.tripId,
    required this.name,
    required this.type,
    required this.sizeKb,
    required this.uploadedAt,
    required this.assetPath,
  });

  final String id;
  final String tripId;
  final String name;
  final String type;
  final int sizeKb;
  final DateTime uploadedAt;
  final String assetPath;
}

class FlightNotification {
  const FlightNotification({
    required this.id,
    required this.flightId,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
    this.type = 'delay',
  });

  final String id;
  final String flightId;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String type;
}

abstract final class MockData {
  static final categories = [
    'Safari',
    'Conciertos',
    'Playa',
    'Aventura',
    'Cultura',
  ];

  static final packages = <TravelPackage>[
    const TravelPackage(
      id: 'pkg-1',
      title: 'Safari en Serengeti',
      category: 'Safari',
      destination: 'Tanzania',
      imageUrl: 'https://images.unsplash.com/photo-1516426122078-c23e76319801?w=800',
      price: 2890,
      durationDays: 8,
      rating: 4.9,
      description: 'Observa los Cinco Grandes en su hábitat natural.',
      highlights: ['Guía experto', 'Lodge 5 estrellas', 'Vuelos incluidos'],
    ),
    const TravelPackage(
      id: 'pkg-2',
      title: 'Safari en Kruger',
      category: 'Safari',
      destination: 'Sudáfrica',
      imageUrl: 'https://images.unsplash.com/photo-1547471080-7cc2caa01a7e?w=800',
      price: 2150,
      durationDays: 6,
      rating: 4.7,
      highlights: ['Big Five', 'Campamento de lujo'],
    ),
    const TravelPackage(
      id: 'pkg-3',
      title: 'Coldplay World Tour',
      category: 'Conciertos',
      destination: 'Barcelona',
      imageUrl: 'https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?w=800',
      price: 890,
      durationDays: 3,
      rating: 4.8,
      highlights: ['Entrada VIP', 'Hotel céntrico'],
    ),
    const TravelPackage(
      id: 'pkg-4',
      title: 'Taylor Swift Eras',
      category: 'Conciertos',
      destination: 'Madrid',
      imageUrl: 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800',
      price: 1200,
      durationDays: 2,
      rating: 5.0,
      highlights: ['Asiento premium', 'Traslados'],
    ),
    const TravelPackage(
      id: 'pkg-5',
      title: 'Maldivas Paradise',
      category: 'Playa',
      destination: 'Maldivas',
      imageUrl: 'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=800',
      price: 3500,
      durationDays: 7,
      rating: 4.9,
      highlights: ['Villa sobre el agua', 'Todo incluido'],
    ),
    const TravelPackage(
      id: 'pkg-6',
      title: 'Trekking Machu Picchu',
      category: 'Aventura',
      destination: 'Perú',
      imageUrl: 'https://images.unsplash.com/photo-1526392060635-9d6019884377?w=800',
      price: 1680,
      durationDays: 5,
      rating: 4.8,
      highlights: ['Camino Inca', 'Guía certificado'],
    ),
    const TravelPackage(
      id: 'pkg-7',
      title: 'Roma Imperial',
      category: 'Cultura',
      destination: 'Italia',
      imageUrl: 'https://images.unsplash.com/photo-1552832230-c0197dd311b5?w=800',
      price: 1450,
      durationDays: 5,
      rating: 4.6,
      highlights: ['Coliseo', 'Vaticano', 'Guía local'],
    ),
  ];

  static List<TravelPackage> packagesForCategory(String category) {
    return packages.where((p) => p.category == category).toList();
  }

  static final flights = <Flight>[
    Flight(
      id: 'flt-1',
      airline: 'Iberia',
      flightNumber: 'IB 6251',
      departureAirport: 'MAD',
      arrivalAirport: 'BCN',
      departureCity: 'Madrid',
      arrivalCity: 'Barcelona',
      departureTime: DateTime(2026, 7, 15, 8, 30),
      arrivalTime: DateTime(2026, 7, 15, 9, 45),
      terminal: 'T4',
      gate: 'H12',
      seat: '14A',
      status: FlightStatus.onTime,
      boardingTime: DateTime(2026, 7, 15, 7, 50),
    ),
    Flight(
      id: 'flt-2',
      airline: 'Vueling',
      flightNumber: 'VY 3102',
      departureAirport: 'BCN',
      arrivalAirport: 'MAD',
      departureCity: 'Barcelona',
      arrivalCity: 'Madrid',
      departureTime: DateTime(2026, 7, 18, 19, 15),
      arrivalTime: DateTime(2026, 7, 18, 20, 30),
      terminal: 'T1',
      gate: 'D8',
      seat: '22C',
      status: FlightStatus.delayed,
      delayMinutes: 45,
      boardingTime: DateTime(2026, 7, 18, 18, 30),
    ),
  ];

  static Flight? flightById(String id) {
    try {
      return flights.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  static final hotels = <Hotel>[
    Hotel(
      id: 'htl-1',
      name: 'Hotel Arts Barcelona',
      address: 'Carrer de la Marina, 19-21',
      city: 'Barcelona',
      checkIn: DateTime(2026, 7, 15),
      checkOut: DateTime(2026, 7, 18),
      roomType: 'Habitación Doble Superior',
      confirmationCode: 'ART-78234',
      imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      rating: 4.8,
    ),
  ];

  static final trips = <Trip>[
    Trip(
      id: 'trip-1',
      title: 'Concierto Coldplay Barcelona',
      destination: 'Barcelona, España',
      imageUrl: 'https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?w=800',
      startDate: DateTime(2026, 7, 15),
      endDate: DateTime(2026, 7, 18),
      status: TripStatus.upcoming,
      description: 'Fin de semana musical en Barcelona con entrada VIP.',
      events: [
        TripEvent(
          id: 'evt-1',
          type: TripEventType.flight,
          title: 'Vuelo Madrid → Barcelona',
          subtitle: 'Iberia IB 6251',
          startTime: DateTime(2026, 7, 15, 8, 30),
          endTime: DateTime(2026, 7, 15, 9, 45),
          location: 'Aeropuerto MAD T4',
          relatedId: 'flt-1',
          details: {'seat': '14A', 'gate': 'H12', 'terminal': 'T4'},
        ),
        TripEvent(
          id: 'evt-2',
          type: TripEventType.hotel,
          title: 'Check-in Hotel Arts',
          subtitle: 'Habitación Doble Superior',
          startTime: DateTime(2026, 7, 15, 14, 0),
          location: 'Barcelona',
          relatedId: 'htl-1',
        ),
        TripEvent(
          id: 'evt-3',
          type: TripEventType.activity,
          title: 'Concierto Coldplay',
          subtitle: 'Estadio Olímpico Lluís Companys',
          startTime: DateTime(2026, 7, 16, 20, 0),
          endTime: DateTime(2026, 7, 16, 23, 30),
          location: 'Barcelona',
        ),
        TripEvent(
          id: 'evt-4',
          type: TripEventType.activity,
          title: 'Tour Sagrada Familia',
          subtitle: 'Visita guiada con acceso prioritario',
          startTime: DateTime(2026, 7, 17, 10, 0),
          endTime: DateTime(2026, 7, 17, 12, 30),
          location: 'Barcelona',
        ),
        TripEvent(
          id: 'evt-5',
          type: TripEventType.flight,
          title: 'Vuelo Barcelona → Madrid',
          subtitle: 'Vueling VY 3102',
          startTime: DateTime(2026, 7, 18, 19, 15),
          endTime: DateTime(2026, 7, 18, 20, 30),
          location: 'Aeropuerto BCN T1',
          relatedId: 'flt-2',
          details: {'seat': '22C', 'gate': 'D8', 'terminal': 'T1'},
        ),
      ],
    ),
    Trip(
      id: 'trip-2',
      title: 'Safari Serengeti',
      destination: 'Tanzania',
      imageUrl: 'https://images.unsplash.com/photo-1516426122078-c23e76319801?w=800',
      startDate: DateTime(2025, 11, 10),
      endDate: DateTime(2025, 11, 17),
      status: TripStatus.completed,
      events: [
        TripEvent(
          id: 'evt-6',
          type: TripEventType.activity,
          title: 'Game Drive Mañana',
          subtitle: 'Observación de leones y elefantes',
          startTime: DateTime(2025, 11, 12, 6, 0),
          endTime: DateTime(2025, 11, 12, 10, 0),
          location: 'Serengeti National Park',
        ),
      ],
    ),
  ];

  static Trip? tripById(String id) {
    try {
      return trips.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static final documents = <TravelDocument>[
    TravelDocument(
      id: 'doc-1',
      tripId: 'trip-1',
      name: 'Billete electrónico - IB 6251',
      type: 'PDF',
      sizeKb: 134,
      uploadedAt: DateTime(2026, 6, 1),
      assetPath: 'assets/documents/billete_ib6251.pdf',
    ),
    TravelDocument(
      id: 'doc-2',
      tripId: 'trip-1',
      name: 'Confirmación Hotel Arts',
      type: 'PDF',
      sizeKb: 134,
      uploadedAt: DateTime(2026, 6, 1),
      assetPath: 'assets/documents/hotel_arts.pdf',
    ),
    TravelDocument(
      id: 'doc-3',
      tripId: 'trip-1',
      name: 'Entrada Concierto VIP',
      type: 'PDF',
      sizeKb: 134,
      uploadedAt: DateTime(2026, 6, 5),
      assetPath: 'assets/documents/entrada_vip.pdf',
    ),
  ];

  static List<TravelDocument> documentsForTrip(String tripId) {
    return documents.where((d) => d.tripId == tripId).toList();
  }

  static final notifications = <FlightNotification>[
    FlightNotification(
      id: 'notif-1',
      flightId: 'flt-2',
      title: 'Retraso de vuelo',
      message: 'El vuelo VY 3102 se ha retrasado 45 minutos. Nueva salida: 20:00.',
      createdAt: DateTime(2026, 7, 18, 16, 30),
      isRead: false,
      type: 'delay',
    ),
    FlightNotification(
      id: 'notif-2',
      flightId: 'flt-2',
      title: 'Cambio de puerta',
      message: 'La puerta de embarque ha cambiado a D12.',
      createdAt: DateTime(2026, 7, 18, 17, 0),
      isRead: true,
      type: 'gate_change',
    ),
  ];
}
