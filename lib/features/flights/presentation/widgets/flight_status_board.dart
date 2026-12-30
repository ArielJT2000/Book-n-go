import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/shared/models/trip_event.dart';

/// Tablero de vuelo: salida y llegada, horarios, terminal y puerta.
class FlightStatusBoard extends StatelessWidget {
  const FlightStatusBoard({super.key, required this.event});

  final TripEvent event;

  @override
  Widget build(BuildContext context) {
    final details = event.details ?? const <String, String>{};
    final flightNumber = _value(details, 'flightNumber', event.title);
    final airline = _value(details, 'airline', event.subtitle);
    final departureCode = _value(details, 'departureAirport', '—');
    final arrivalCode = _value(details, 'arrivalAirport', '—');
    final status = _statusLabel(_value(details, 'status', 'scheduled'));
    final punctuality = _punctualityLabel(_value(details, 'punctuality', ''));
    final tone = _statusColor(details['status']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(flightNumber, style: AppTextStyles.headlineMedium),
                          Text(airline, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: tone,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Text(
                            status,
                            style: AppTextStyles.titleMedium.copyWith(color: Colors.white),
                          ),
                          if (punctuality.isNotEmpty)
                            Text(
                              punctuality,
                              style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _AirportBlock(
                        code: departureCode,
                        name: _value(details, 'departureCity', event.location ?? ''),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.flight, color: AppColors.primary),
                    ),
                    Expanded(
                      child: _AirportBlock(
                        code: arrivalCode,
                        name: _value(details, 'arrivalCity', ''),
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _SideCard(
                title: 'Salida',
                scheduled: _time(details['departureScheduled'], event.startTime),
                estimated: _time(details['departureEstimated'], null),
                actual: _time(details['departureActual'], null),
                runway: _time(details['departureRunway'], null),
                terminal: _value(details, 'departureTerminal', '—'),
                gate: _value(details, 'departureGate', '—'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SideCard(
                title: 'Llegada',
                scheduled: _time(details['arrivalScheduled'], event.endTime),
                estimated: _time(details['arrivalEstimated'], null),
                actual: _time(details['arrivalActual'], null),
                runway: _time(details['arrivalRunway'], null),
                terminal: _value(details, 'arrivalTerminal', '—'),
                gate: _value(details, 'arrivalGate', '—'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Salida: ${_value(details, 'departureTimezone', 'hora local')}  ·  '
          'Llegada: ${_value(details, 'arrivalTimezone', 'hora local')}',
          style: AppTextStyles.bodySmall,
          textAlign: TextAlign.center,
        ),
        if (_value(details, 'seat', '').isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Asiento ${details['seat']}',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _AirportBlock extends StatelessWidget {
  const _AirportBlock({
    required this.code,
    required this.name,
    this.alignEnd = false,
  });

  final String code;
  final String name;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(code, style: AppTextStyles.headlineMedium),
        if (name.isNotEmpty)
          Text(
            name,
            style: AppTextStyles.bodySmall,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          ),
      ],
    );
  }
}

class _SideCard extends StatelessWidget {
  const _SideCard({
    required this.title,
    required this.scheduled,
    required this.estimated,
    required this.actual,
    required this.runway,
    required this.terminal,
    required this.gate,
  });

  final String title;
  final String scheduled;
  final String estimated;
  final String actual;
  final String runway;
  final String terminal;
  final String gate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.titleMedium),
            const SizedBox(height: 8),
            _TimeRow(label: 'Programado', value: scheduled),
            _TimeRow(label: 'Estimado', value: estimated),
            _TimeRow(label: 'Real', value: actual),
            _TimeRow(label: 'En pista', value: runway),
            const SizedBox(height: 8),
            _Chip(label: 'Terminal', value: terminal),
            const SizedBox(height: 6),
            _Chip(label: 'Puerta', value: gate),
          ],
        ),
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          Text(value, style: AppTextStyles.titleMedium),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('$label  $value', style: AppTextStyles.labelLarge),
    );
  }
}

String _value(Map<String, String> details, String key, String fallback) {
  final value = details[key]?.trim();
  if (value == null || value.isEmpty) return fallback;
  return value;
}

String _time(String? raw, DateTime? fallback) {
  final parsed = raw == null ? null : DateTime.tryParse(raw);
  final value = parsed ?? fallback;
  if (value == null) return '—';
  return DateFormat('d MMM, HH:mm', 'es').format(value);
}

String _statusLabel(String status) {
  return switch (status) {
    'airborne' => 'En vuelo',
    'delayed' => 'Retrasado',
    'cancelled' => 'Cancelado',
    'boarding' => 'Abordando',
    'landed' => 'Aterrizó',
    _ => 'Programado',
  };
}

String _punctualityLabel(String value) {
  return switch (value) {
    'onTime' => 'A tiempo',
    'delayed' => 'Con atraso',
    _ => '',
  };
}

Color _statusColor(String? status) {
  return switch (status) {
    'delayed' => AppColors.warning,
    'cancelled' => AppColors.error,
    'airborne' || 'landed' => AppColors.success,
    _ => AppColors.primary,
  };
}
