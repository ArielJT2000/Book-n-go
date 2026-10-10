import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/shared/models/flight.dart';

class FlightCard extends StatelessWidget {
  const FlightCard({
    super.key,
    required this.flight,
    this.onTap,
    this.compact = false,
  });

  final Flight flight;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.flightBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.flight,
                      color: AppColors.flightBlue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${flight.airline} ${flight.flightNumber}',
                          style: AppTextStyles.titleMedium,
                        ),
                        Text(flight.route, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  _StatusBadge(status: flight.status, delay: flight.delayMinutes),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _AirportInfo(
                      code: flight.departureAirport,
                      city: flight.departureCity,
                      time: timeFormat.format(flight.departureTime),
                      label: AppStrings.departure,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.flight,
                          color: AppColors.textHint,
                          size: 16,
                        ),
                        Container(
                          height: 1,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: AppColors.surfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _AirportInfo(
                      code: flight.arrivalAirport,
                      city: flight.arrivalCity,
                      time: timeFormat.format(flight.arrivalTime),
                      label: AppStrings.arrival,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
              if (!compact) ...[
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _DetailChip(
                      icon: Icons.airline_seat_recline_normal,
                      label: AppStrings.seat,
                      value: flight.seat,
                    ),
                    _DetailChip(
                      icon: Icons.door_front_door_outlined,
                      label: AppStrings.terminal,
                      value: flight.terminal,
                    ),
                    _DetailChip(
                      icon: Icons.meeting_room_outlined,
                      label: AppStrings.gate,
                      value: flight.gate,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AirportInfo extends StatelessWidget {
  const _AirportInfo({
    required this.code,
    required this.city,
    required this.time,
    required this.label,
    this.alignEnd = false,
  });

  final String code;
  final String city;
  final String time;
  final String label;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(time, style: AppTextStyles.headlineMedium),
        Text(code, style: AppTextStyles.titleMedium),
        Text(city, style: AppTextStyles.bodySmall),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.textHint),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.labelSmall),
        Text(value, style: AppTextStyles.titleMedium),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.delay});

  final FlightStatus status;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      FlightStatus.onTime => ('A tiempo', AppColors.success),
      FlightStatus.delayed => ('+$delay min', AppColors.warning),
      FlightStatus.cancelled => ('Cancelado', AppColors.error),
      FlightStatus.boarding => ('Embarque', AppColors.flightBlue),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(color: color),
      ),
    );
  }
}
