import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/shared/models/trip.dart';

class TripSummaryHeader extends StatelessWidget {
  const TripSummaryHeader({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM', 'es');

    return Stack(
      children: [
        Image.network(
          trip.imageUrl,
          height: 220,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 220,
            color: AppColors.surfaceVariant,
            child: const Icon(Icons.image_outlined, size: 48),
          ),
        ),
        Container(
          height: 220,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.75),
              ],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trip.title,
                style: AppTextStyles.headlineLarge.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Colors.white70,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    trip.destination,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${dateFormat.format(trip.startDate)} – ${dateFormat.format(trip.endDate)} · ${trip.durationDays} días',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white60,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
