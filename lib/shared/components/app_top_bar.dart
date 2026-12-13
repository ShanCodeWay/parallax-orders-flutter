import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'notification_bell.dart';

/// Top bar: menu (opens the drawer), optional centered title, notification bell.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    this.title,
    this.onMenuTap,
    this.onNotificationTap,
    this.showBell = true,
  });

  final String? title;
  final VoidCallback? onMenuTap;

  /// Overrides what the bell does. By default it opens the notification list.
  final VoidCallback? onNotificationTap;

  /// Hide the bell on the notification screen itself.
  final bool showBell;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (ctx) => IconButton(
            tooltip: MaterialLocalizations.of(ctx).openAppDrawerTooltip,
            icon: const Icon(Icons.menu, color: Color(0xFF2E3A59)),
            onPressed: onMenuTap ??
                () {
                  final scaffold = Scaffold.of(ctx);
                  if (scaffold.hasDrawer) scaffold.openDrawer();
                },
          ),
        ),
        title: title == null ? null : Text(title!, style: AppTextStyles.title),
        actions: [
          if (showBell) NotificationBell(onTap: onNotificationTap),
        ],
      );
}