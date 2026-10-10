import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/shared/models/hotel.dart';

class HotelCard extends StatelessWidget {
  const HotelCard({super.key, required this.hotel});

  final Hotel hotel;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM', 'es');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hotel.imageUrl != null)
            Image.network(
              hotel.imageUrl!,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 120,
                color: AppColors.surfaceVariant,
                child: const Icon(Icons.hotel, size: 48),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.hotelPurple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.hotel,
                        color: AppColors.hotelPurple,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(hotel.name, style: AppTextStyles.titleLarge),
                          Text(hotel.city, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    if (hotel.rating != null)
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            hotel.rating!.toStringAsFixed(1),
                            style: AppTextStyles.titleMedium,
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(hotel.address, style: AppTextStyles.bodySmall),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DateBlock(
                        label: 'Check-in',
                        date: dateFormat.format(hotel.checkIn),
                      ),
                    ),
                    Expanded(
                      child: _DateBlock(
                        label: 'Check-out',
                        date: dateFormat.format(hotel.checkOut),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  hotel.roomType,
                  style: AppTextStyles.bodyMedium,
                ),
                Text(
                  'Confirmación: ${hotel.confirmationCode}',
                  style: AppTextStyles.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.label, required this.date});

  final String label;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSmall),
        Text(date, style: AppTextStyles.titleMedium),
      ],
    );
  }
}
