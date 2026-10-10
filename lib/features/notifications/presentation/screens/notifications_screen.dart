import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/widgets/app_scaffold.dart';
import 'package:book_n_go/core/widgets/empty_state.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = MockData.notifications;
    final timeFormat = DateFormat('d MMM, HH:mm', 'es');

    return AppScaffold(
      title: AppStrings.notifications,
      body: notifications.isEmpty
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
                final notif = notifications[index];
                final isDelay = notif.type == 'delay';

                return Card(
                  color: notif.isRead
                      ? null
                      : AppColors.primary.withValues(alpha: 0.04),
                  child: ListTile(
                    onTap: () => context.push('/flights/${notif.flightId}'),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (isDelay ? AppColors.warning : AppColors.flightBlue)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isDelay
                            ? Icons.schedule
                            : Icons.meeting_room_outlined,
                        color: isDelay
                            ? AppColors.warning
                            : AppColors.flightBlue,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      notif.title,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight:
                            notif.isRead ? FontWeight.w500 : FontWeight.w600,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(notif.message, style: AppTextStyles.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          timeFormat.format(notif.createdAt),
                          style: AppTextStyles.labelSmall,
                        ),
                      ],
                    ),
                    trailing: notif.isRead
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
    );
  }
}
