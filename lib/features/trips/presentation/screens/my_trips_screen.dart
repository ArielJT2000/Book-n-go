import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/session/app_session.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/core/widgets/empty_state.dart';
import 'package:book_n_go/features/trips/data/trip_store.dart';
import 'package:book_n_go/shared/models/trip.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (AppSession.isGuest) {
      return AppScaffold(
        title: AppStrings.myTrips,
        body: EmptyState(
          icon: Icons.luggage_outlined,
          title: AppStrings.noTrips,
          subtitle:
              'Inicia sesión para ver tus viajes. El catálogo se puede revisar sin cuenta.',
          actionLabel: AppStrings.signIn,
          onAction: () => context.go(AppRoutes.login),
        ),
      );
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return AppScaffold(
        title: AppStrings.myTrips,
        body: EmptyState(
          icon: Icons.luggage_outlined,
          title: AppStrings.noTrips,
          subtitle: AppStrings.noTripsSubtitle,
          actionLabel: AppStrings.explore,
          onAction: () => context.go(AppRoutes.home),
        ),
      );
    }

    return StreamBuilder<List<Trip>>(
      stream: TripStore.watch(uid),
      builder: (context, snapshot) {
        final trips = snapshot.data ?? const <Trip>[];
        final upcoming = trips
            .where((trip) => trip.status != TripStatus.completed)
            .toList();
        final past = trips
            .where((trip) => trip.status == TripStatus.completed)
            .toList();
        final dateFormat = DateFormat('d MMM yyyy', 'es');

        return AppScaffold(
          title: AppStrings.myTrips,
          body: snapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : trips.isEmpty
              ? EmptyState(
                  icon: Icons.luggage_outlined,
                  title: AppStrings.noTrips,
                  subtitle: AppStrings.noTripsSubtitle,
                  actionLabel: AppStrings.explore,
                  onAction: () => context.go(AppRoutes.home),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (upcoming.isNotEmpty) ...[
                      Text(
                        AppStrings.upcomingTrips,
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      ...upcoming.map(
                        (trip) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _TripListTile(
                            trip: trip,
                            dateFormat: dateFormat,
                            onTap: () => context.push('/trips/${trip.id}'),
                          ),
                        ),
                      ),
                    ],
                    if (past.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.pastTrips,
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      ...past.map(
                        (trip) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _TripListTile(
                            trip: trip,
                            dateFormat: dateFormat,
                            isPast: true,
                            onTap: () => context.push('/trips/${trip.id}'),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: 1,
            onDestinationSelected: (index) {
              switch (index) {
                case 0:
                  context.go(AppRoutes.home);
                case 1:
                  break;
                case 2:
                  final trip = upcoming.firstOrNull;
                  if (trip != null) context.push('/documents/${trip.id}');
              }
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Explorar',
              ),
              NavigationDestination(
                icon: Icon(Icons.luggage_outlined),
                selectedIcon: Icon(Icons.luggage),
                label: 'Viajes',
              ),
              NavigationDestination(
                icon: Icon(Icons.folder_outlined),
                selectedIcon: Icon(Icons.folder),
                label: 'Docs',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TripListTile extends StatelessWidget {
  const _TripListTile({
    required this.trip,
    required this.dateFormat,
    required this.onTap,
    this.isPast = false,
  });

  final Trip trip;
  final DateFormat dateFormat;
  final VoidCallback onTap;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Image.network(
              trip.imageUrl,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              color: isPast ? Colors.grey : null,
              colorBlendMode: isPast ? BlendMode.saturation : null,
              errorBuilder: (_, __, ___) => Container(
                width: 100,
                height: 100,
                color: AppColors.surfaceVariant,
                child: const Icon(Icons.image_outlined),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.title, style: AppTextStyles.titleMedium),
                    const SizedBox(height: 4),
                    Text(trip.destination, style: AppTextStyles.bodySmall),
                    const SizedBox(height: 8),
                    Text(
                      '${dateFormat.format(trip.startDate)} – ${dateFormat.format(trip.endDate)}',
                      style: AppTextStyles.bodySmall,
                    ),
                    Text(
                      '${trip.durationDays} ${AppStrings.days}',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}
