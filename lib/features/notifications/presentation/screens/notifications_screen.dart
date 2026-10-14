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
import 'package:book_n_go/shared/data/mock/mock_trips.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NoticeCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('d MMM, HH:mm', 'es');
    final visible = MockData.visibleNotifications(isGuest: AppSession.isGuest);
    final notifications = _filter == null
        ? visible
        : visible.where((notice) => notice.category == _filter).toList();

    return AppScaffold(
      title: AppStrings.notifications,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Todas',
                  selected: _filter == null,
                  onSelected: () => setState(() => _filter = null),
                ),
                if (!AppSession.isGuest) ...[
                  _FilterChip(
                    label: 'Vuelos',
                    selected: _filter == NoticeCategory.flight,
                    onSelected: () =>
                        setState(() => _filter = NoticeCategory.flight),
                  ),
                  _FilterChip(
                    label: 'Documentos',
                    selected: _filter == NoticeCategory.document,
                    onSelected: () =>
                        setState(() => _filter = NoticeCategory.document),
                  ),
                ],
                _FilterChip(
                  label: 'Paquetes',
                  selected: _filter == NoticeCategory.package,
                  onSelected: () =>
                      setState(() => _filter = NoticeCategory.package),
                ),
              ],
            ),
          ),
          Expanded(
            child: notifications.isEmpty
                ? const EmptyState(
                    icon: Icons.notifications_none_outlined,
                    title: AppStrings.noNotifications,
                    subtitle: AppStrings.noNotificationsSubtitle,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final notice = notifications[index];
                      return Card(
                        color: notice.isRead
                            ? null
                            : AppColors.primary.withValues(alpha: 0.04),
                        child: ListTile(
                          onTap: () => _open(context, notice),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _color(notice).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _icon(notice),
                              color: _color(notice),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            notice.title,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: notice.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w600,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(notice.message, style: AppTextStyles.bodySmall),
                              const SizedBox(height: 4),
                              Text(
                                '${_categoryLabel(notice.category)} · ${timeFormat.format(notice.createdAt)}',
                                style: AppTextStyles.labelSmall,
                              ),
                            ],
                          ),
                          trailing: notice.isRead
                              ? null
                              : Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, FlightNotification notice) {
    if (notice.packageId != null) {
      context.push('/packages/${notice.packageId}');
      return;
    }
    if (notice.flightId != null) {
      context.push('/flights/${notice.flightId}');
      return;
    }
    context.push(AppRoutes.vouchers);
  }

  IconData _icon(FlightNotification notice) {
    switch (notice.category) {
      case NoticeCategory.flight:
        return notice.type == 'delay'
            ? Icons.schedule
            : Icons.meeting_room_outlined;
      case NoticeCategory.package:
        return Icons.card_travel_outlined;
      case NoticeCategory.document:
        return Icons.picture_as_pdf_outlined;
    }
  }

  Color _color(FlightNotification notice) {
    switch (notice.category) {
      case NoticeCategory.flight:
        return notice.type == 'delay' ? AppColors.warning : AppColors.flightBlue;
      case NoticeCategory.package:
        return AppColors.secondary;
      case NoticeCategory.document:
        return AppColors.primary;
    }
  }

  String _categoryLabel(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.flight:
        return 'Vuelos';
      case NoticeCategory.package:
        return 'Paquetes';
      case NoticeCategory.document:
        return 'Documentos';
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
