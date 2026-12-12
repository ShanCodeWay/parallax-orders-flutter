import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_confirm_dialog.dart';
import 'app_logo.dart';
import 'powered_by_footer.dart';

/// Side menu opened by ☰.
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
    // TODO: await FirebaseAuth.instance.signOut() once real auth is connected.
    Navigator.of(context).pop(); // close the drawer
    AppNavigator.goToLogin(context);
  }

  @override
  Widget build(BuildContext context) => Drawer(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        child: Column(
          children: [
            const _DrawerHeader(),
            AppSpacing.gapMd,
            for (final (destination, icon, label) in _items)
              _DrawerTile(
                icon: icon,
                label: label,
                selected: destination == current,
                onTap: () => _select(context, destination),
              ),
            const Spacer(),
            const Divider(height: 1),
            _DrawerTile(
              icon: Icons.logout,
              label: 'Log Out',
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

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        // White status-bar icons over the gradient while the drawer is open.
        value: SystemUiOverlayStyle.light,
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            MediaQuery.paddingOf(context).top + AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: const Align(
            alignment: Alignment.centerLeft,
            child: AppLogo(height: 48, light: true),
          ),
        ),
      );
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.grey;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs / 2,
      ),
      child: ListTile(
        selected: selected,
        selectedTileColor: AppColors.surfaceTint,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        ),
        leading: Icon(icon, color: color),
        title: Text(label, style: AppTextStyles.label.copyWith(color: color)),
        onTap: onTap,
      ),
    );
  }
}