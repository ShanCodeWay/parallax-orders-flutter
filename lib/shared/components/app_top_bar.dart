import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Top bar: ☰ (opens the drawer), optional centered title, 🔔.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    this.title,
    this.onMenuTap,
    this.onNotificationTap,
  });

  final String? title;
  final VoidCallback? onMenuTap;
  final VoidCallback? onNotificationTap;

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
            icon: const Icon(Icons.menu, color: AppColors.primaryDark),
            onPressed: onMenuTap ??
                () {
                  final scaffold = Scaffold.of(ctx);
                  if (scaffold.hasDrawer) scaffold.openDrawer();
                },
          ),
        ),
        title: title == null ? null : Text(title!, style: AppTextStyles.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: AppColors.primaryDark),
            onPressed: onNotificationTap,
          ),
        ],
      );
}