import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/time_ago.dart';
import '../../model/app_notification.dart';

/// One row of the notification list. Unread rows are tinted, bold and have a dot.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    required this.isUnread,
    required this.onTap,
  });

  final AppNotification notification;
  final bool isUnread;
  final VoidCallback onTap;

  (IconData, Color) get _style => switch (notification.type) {
        'remark_created' => (Icons.chat_bubble_outline, AppColors.statOrange),
        'excel_created' => (Icons.table_chart_outlined, AppColors.statGreen),
        'order_status' => (Icons.local_shipping_outlined, AppColors.primary),
        _ => (Icons.notifications_none, AppColors.grey),
      };

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isUnread ? AppColors.surfaceTint : AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            AppSpacing.gapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 14,
                      fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  AppSpacing.gapXs,
                  Text(
                    notification.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.detail,
                  ),
                  AppSpacing.gapXs,
                  Text(
                    timeAgo(notification.createdAt),
                    style: AppTextStyles.detail.copyWith(color: AppColors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isUnread)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm, top: 4),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}