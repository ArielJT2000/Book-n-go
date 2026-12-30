import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/features/flights/presentation/widgets/flight_status_board.dart';
import 'package:book_n_go/features/trips/data/trip_store.dart';
import 'package:book_n_go/shared/models/trip.dart';
import 'package:book_n_go/shared/models/trip_event.dart';

class MissingFlightScreen extends StatelessWidget {
  const MissingFlightScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: AppStrings.flightDetail,
      body: const Center(child: Text('Vuelo no encontrado')),
    );
  }
}

class FlightDetailScreen extends StatelessWidget {
  const FlightDetailScreen({
    super.key,
    required this.tripId,
    required this.eventId,
  });

  final String tripId;
  final String eventId;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return AppScaffold(
        title: AppStrings.flightDetail,
        body: const Center(child: Text('Vuelo no encontrado')),
      );
    }

    return StreamBuilder<Trip?>(
      stream: TripStore.watchOne(uid, tripId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return AppScaffold(
            title: AppStrings.flightDetail,
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final trip = snapshot.data;
        final event = trip?.events
            .where((item) => item.id == eventId && item.type == TripEventType.flight)
            .firstOrNull;
        if (event == null) {
          return AppScaffold(
            title: AppStrings.flightDetail,
            body: const Center(child: Text('Vuelo no encontrado')),
          );
        }
        return AppScaffold(
          title: AppStrings.flightDetail,
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [FlightStatusBoard(event: event)],
          ),
        );
      },
    );
  }
}
