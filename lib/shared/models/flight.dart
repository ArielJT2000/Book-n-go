enum FlightStatus { onTime, delayed, cancelled, boarding }

class Flight {
  const Flight({
    required this.id,
    required this.airline,
    required this.flightNumber,
    required this.departureAirport,
    required this.arrivalAirport,
    required this.departureCity,
    required this.arrivalCity,
    required this.departureTime,
    required this.arrivalTime,
    required this.terminal,
    required this.gate,
    required this.seat,
    required this.status,
    this.delayMinutes = 0,
    this.boardingTime,
  });

  final String id;
  final String airline;
  final String flightNumber;
  final String departureAirport;
  final String arrivalAirport;
  final String departureCity;
  final String arrivalCity;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final String terminal;
  final String gate;
  final String seat;
  final FlightStatus status;
  final int delayMinutes;
  final DateTime? boardingTime;

  String get route => '$departureCity → $arrivalCity';
}
