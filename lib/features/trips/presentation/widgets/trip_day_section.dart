import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/shared/models/trip_event.dart';

class TripDaySection extends StatelessWidget {
  const TripDaySection({
    super.key,
    required this.day,
    required this.dayNumber,
    required this.events,
    this.tripId,
  });

  final DateTime day;
  final int dayNumber;
  final List<TripEvent> events;
  final String? tripId;

  @override
  Widget build(BuildContext context) {
    final dayFormat = DateFormat('EEEE, d MMMM', 'es');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$dayNumber',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                dayFormat.format(day),
                style: AppTextStyles.titleLarge,
              ),
            ],
          ),
        ),
        ...events.map((event) => _EventTile(event: event, tripId: tripId)),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event, this.tripId});

  final TripEvent event;
  final String? tripId;

  IconData get _icon {
    switch (event.type) {
      case TripEventType.flight:
        return Icons.flight;
      case TripEventType.hotel:
        return Icons.hotel;
      case TripEventType.activity:
        return Icons.local_activity;
      case TripEventType.transfer:
        return Icons.directions_car;
      case TripEventType.note:
        return Icons.note;
    }
  }

  Color get _color {
    switch (event.type) {
      case TripEventType.flight:
        return AppColors.flightBlue;
      case TripEventType.hotel:
        return AppColors.hotelPurple;
      case TripEventType.activity:
        return AppColors.activityGreen;
      case TripEventType.transfer:
        return AppColors.secondary;
      case TripEventType.note:
        return AppColors.textHint;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');

    return Padding(
      padding: const EdgeInsets.only(left: 18, bottom: 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                Container(
                  width: 2,
                  height: 8,
                  color: AppColors.surfaceVariant,
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                ),
                Expanded(
                  child: Container(width: 2, color: AppColors.surfaceVariant),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Card(
                margin: EdgeInsets.zero,
                child: InkWell(
                  onTap: event.type == TripEventType.flight && tripId != null
                      ? () => context.push('/trips/$tripId/flights/${event.id}')
                      : null,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_icon, color: _color, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: AppTextStyles.titleMedium,
                              ),
                              Text(
                                event.subtitle,
                                style: AppTextStyles.bodySmall,
                              ),
                              if (event.location != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  event.location!,
                                  style: AppTextStyles.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                        Text(
                          timeFormat.format(event.startTime),
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
