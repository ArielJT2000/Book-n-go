import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/features/flights/presentation/widgets/flight_card.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';
import 'package:book_n_go/shared/models/flight.dart';

class FlightDetailScreen extends StatelessWidget {
  const FlightDetailScreen({super.key, required this.flightId});

  final String flightId;

  @override
  Widget build(BuildContext context) {
    final flight = MockData.flightById(flightId);

    if (flight == null) {
      return AppScaffold(
        title: AppStrings.flightDetail,
        body: const Center(child: Text('Vuelo no encontrado')),
      );
    }

    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('EEEE, d MMMM yyyy', 'es');

    return AppScaffold(
      title: AppStrings.flightDetail,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FlightCard(flight: flight),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Información de embarque', style: AppTextStyles.titleLarge),
                  const SizedBox(height: 16),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Fecha',
                    value: dateFormat.format(flight.departureTime),
                  ),
                  if (flight.boardingTime != null)
                    _InfoRow(
                      icon: Icons.schedule,
                      label: AppStrings.boarding,
                      value: timeFormat.format(flight.boardingTime!),
                    ),
                  _InfoRow(
                    icon: Icons.airline_seat_recline_normal,
                    label: AppStrings.seat,
                    value: flight.seat,
                  ),
                  _InfoRow(
                    icon: Icons.door_front_door_outlined,
                    label: AppStrings.terminal,
                    value: flight.terminal,
                  ),
                  _InfoRow(
                    icon: Icons.meeting_room_outlined,
                    label: AppStrings.gate,
                    value: flight.gate,
                  ),
                ],
              ),
            ),
          ),
          if (flight.status == FlightStatus.delayed) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Este vuelo tiene un retraso de ${flight.delayMinutes} minutos.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textHint),
          const SizedBox(width: 12),
          Text(label, style: AppTextStyles.bodyMedium),
          const Spacer(),
          Text(value, style: AppTextStyles.titleMedium),
        ],
      ),
    );
  }
}
