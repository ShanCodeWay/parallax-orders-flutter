import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../features/notifications/view/notifications_view.dart';
import '../../features/notifications/viewmodel/notifications_viewmodel.dart';
import 'app_asset_icon.dart';

/// The bell in the top bar, with a red badge showing the unread count.
/// Tapping opens the notification list unless [onTap] is given.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<NotificationsViewModel>().unreadCount;

    return IconButton(
      tooltip: 'Notifications',
      onPressed: onTap ?? () => NotificationsView.open(context),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: AppColors.statRed,
        label: Text(count > 99 ? '99+' : '$count'),
        child: const AppAssetIcon(path: AssetPaths.notification, size: 24),
      ),
    );
  }
}