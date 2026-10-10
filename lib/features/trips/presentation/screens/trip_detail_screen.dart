import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/features/activities/presentation/widgets/activity_card.dart';
import 'package:book_n_go/features/flights/presentation/widgets/flight_card.dart';
import 'package:book_n_go/features/hotels/presentation/widgets/hotel_card.dart';
import 'package:book_n_go/features/trips/presentation/widgets/trip_day_section.dart';
import 'package:book_n_go/features/trips/presentation/widgets/trip_summary_header.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';
import 'package:book_n_go/shared/models/trip_event.dart';

class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final trip = MockData.tripById(tripId);

    if (trip == null) {
      return AppScaffold(
        title: AppStrings.tripDetail,
        body: const Center(child: Text('Viaje no encontrado')),
      );
    }

    final flightEvents = trip.events
        .where((e) => e.type == TripEventType.flight)
        .toList();
    final hotelEvents = trip.events
        .where((e) => e.type == TripEventType.hotel)
        .toList();
    final activityEvents = trip.events
        .where((e) => e.type == TripEventType.activity)
        .toList();

    return AppScaffold(
      title: AppStrings.tripDetail,
      actions: [
        IconButton(
          icon: const Icon(Icons.folder_outlined),
          onPressed: () => context.push('/documents/$tripId'),
        ),
      ],
      body: ListView(
        children: [
          TripSummaryHeader(trip: trip),
          if (trip.description != null)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(trip.description!, style: AppTextStyles.bodyLarge),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              AppStrings.dayTimeline,
              style: AppTextStyles.headlineMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (var i = 0; i < trip.days.length; i++)
                  TripDaySection(
                    day: trip.days[i],
                    dayNumber: i + 1,
                    events: trip.eventsForDay(trip.days[i]),
                  ),
              ],
            ),
          ),
          if (flightEvents.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text('Vuelos', style: AppTextStyles.headlineMedium),
            ),
            ...flightEvents.map((event) {
              final flight = event.relatedId != null
                  ? MockData.flightById(event.relatedId!)
                  : null;
              if (flight == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: FlightCard(
                  flight: flight,
                  onTap: () => context.push('/flights/${flight.id}'),
                ),
              );
            }),
          ],
          if (hotelEvents.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text('Hoteles', style: AppTextStyles.headlineMedium),
            ),
            ...hotelEvents.map((event) {
              final hotel = event.relatedId != null
                  ? MockData.hotels
                      .where((h) => h.id == event.relatedId)
                      .firstOrNull
                  : null;
              if (hotel == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: HotelCard(hotel: hotel),
              );
            }),
          ],
          if (activityEvents.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text('Actividades', style: AppTextStyles.headlineMedium),
            ),
            ...activityEvents.map(
              (event) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: ActivityCard(event: event),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
