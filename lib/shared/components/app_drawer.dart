import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/router/app_router.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/auth/repository/auth_repository.dart';
import '../../features/notifications/viewmodel/notifications_viewmodel.dart';
import 'app_confirm_dialog.dart';
import 'app_logo.dart';
import 'powered_by_footer.dart';

/// Side menu opened by the menu icon.
/// [current] highlights the section the user is in.
/// [isRootScreen] is false on sub-screens (Status Statistics, All Orders):
/// tapping the highlighted item there goes back to that section's main screen.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.current, this.isRootScreen = true});

  final AppDestination current;
  final bool isRootScreen;

  static const _items = [
    (AppDestination.dashboard, Icons.dashboard_outlined, 'Dashboard'),
    (AppDestination.myOrders, Icons.inventory_2_outlined, 'My Orders'),
    (AppDestination.exports, Icons.table_chart_outlined, 'Exported Files'),
    (AppDestination.notifications, Icons.notifications_none_outlined, 'Notifications'),
  ];

  void _select(BuildContext context, AppDestination target) {
    Navigator.of(context).pop(); // close the drawer
    if (target == current && isRootScreen) return;
    AppNavigator.goTo(context, target);
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Log out?',
      message: 'Are you sure you want to log out?',
      confirmLabel: 'Log Out',
    );
    if (!confirmed || !context.mounted) return;

    // Stop pushes to this device before the session ends.
    await NotificationService.instance.unregisterDevice();
    await AuthRepository().signOut();
    if (!context.mounted) return;

    Navigator.of(context).pop(); // close the drawer
    AppNavigator.goToLogin(context);
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationsViewModel>().unreadCount;

    return Drawer(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _DrawerHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Text(
              'MENU',
              style: AppTextStyles.footer.copyWith(letterSpacing: 1.2),
            ),
          ),
          for (final (destination, icon, label) in _items)
            _DrawerTile(
              icon: icon,
              label: label,
              selected: destination == current,
              badgeCount: destination == AppDestination.notifications ? unread : 0,
              onTap: () => _select(context, destination),
            ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
          const SizedBox(height: 8),
          _DrawerTile(
            icon: Icons.logout_rounded,
            label: 'Log Out',
            isDestructive: true,
            onTap: () => _logout(context),
          ),
          AppSpacing.gapMd,
          const SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: PoweredByFooter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  static const _headerBackground = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemStatusBarContrastEnforced: false,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: _headerBackground,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppLogo(height: 58, light: false),
                      const SizedBox(height: 12),
                      Text.rich(
                        TextSpan(
                          style: AppTextStyles.title.copyWith(
                            letterSpacing: 0.3,
                          ),
                          children: const [
                            TextSpan(
                              text: 'Parallax ',
                              style: TextStyle(color: AppColors.primaryDark),
                            ),
                            TextSpan(
                              text: 'Orders',
                              style: TextStyle(color: AppColors.primaryLight),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Merchant Portal',
                        style: AppTextStyles.footer,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Thin brand accent line separating header from menu items.
            Container(
              height: 3,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
              ),
            ),
          ],
        ),
      );
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.isDestructive = false,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool isDestructive;

  /// Unread count shown as a red pill; 0 hides it.
  final int badgeCount;

  static const _destructiveColor = Color(0xFFDC2626);

  Widget? _trailing() {
    if (badgeCount > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.statRed,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          badgeCount > 99 ? '99+' : '$badgeCount',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    if (selected) {
      return Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? _destructiveColor
        : (selected ? AppColors.primary : AppColors.grey);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs / 2,
      ),
      child: ListTile(
        selected: selected,
        selectedTileColor: AppColors.surfaceTint,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        ),
        leading: Icon(icon, color: color, size: 22),
        title: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: color,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        trailing: _trailing(),
        onTap: onTap,
      ),
    );
  }
}