import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/features/activities/presentation/widgets/activity_card.dart';
import 'package:book_n_go/features/trips/data/trip_store.dart';
import 'package:book_n_go/features/trips/presentation/widgets/trip_day_section.dart';
import 'package:book_n_go/features/trips/presentation/widgets/trip_summary_header.dart';
import 'package:book_n_go/shared/models/trip.dart';
import 'package:book_n_go/shared/models/trip_event.dart';

class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return AppScaffold(
        title: AppStrings.tripDetail,
        body: const Center(child: Text('Viaje no encontrado')),
      );
    }

    return StreamBuilder<Trip?>(
      stream: TripStore.watchOne(uid, tripId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return AppScaffold(
            title: AppStrings.tripDetail,
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final trip = snapshot.data;
        if (trip == null) {
          return AppScaffold(
            title: AppStrings.tripDetail,
            body: const Center(child: Text('Viaje no encontrado')),
          );
        }
        return _TripDetail(trip: trip);
      },
    );
  }
}

class _TripDetail extends StatelessWidget {
  const _TripDetail({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {

    final activityEvents = trip.events
        .where((event) => event.type == TripEventType.activity)
        .toList();

    return AppScaffold(
      title: AppStrings.tripDetail,
      actions: [
        IconButton(
          icon: const Icon(Icons.folder_outlined),
          onPressed: () => context.push('/documents/${trip.id}'),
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
                    tripId: trip.id,
                  ),
              ],
            ),
          ),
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
