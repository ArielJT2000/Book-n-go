import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/session/app_session.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';

class FlightAlertBanner extends StatelessWidget {
  const FlightAlertBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final alert = MockData.visibleNotifications(isGuest: AppSession.isGuest)
        .firstWhere((n) => !n.isRead);

    return GestureDetector(
      onTap: () {
        if (alert.packageId != null) {
          context.push('/packages/${alert.packageId}');
        } else if (alert.flightId != null) {
          context.push('/flights/${alert.flightId}');
        } else {
          context.push('/vouchers');
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert.title,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                  Text(
                    alert.message,
                    style: AppTextStyles.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.warning),
          ],
        ),
      ),
    );
  }
}
