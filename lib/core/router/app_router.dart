import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/auth/repository/auth_repository.dart';
import '../../features/auth/view/login_view.dart';
import '../../features/auth/viewmodel/login_viewmodel.dart';
import '../../features/dashboard/repository/dashboard_repository.dart';
import '../../features/dashboard/view/dashboard_view.dart';
import '../../features/dashboard/viewmodel/dashboard_viewmodel.dart';
import '../../features/exports/repository/export_history_repository.dart';
import '../../features/exports/view/exports_view.dart';
import '../../features/exports/viewmodel/exports_viewmodel.dart';
import '../../features/notifications/view/notifications_view.dart';
import '../../features/orders/repository/orders_repository.dart';
import '../../features/orders/view/my_orders_view.dart';
import '../../features/orders/viewmodel/my_orders_viewmodel.dart';
import '../services/notification_service.dart';

/// Screens reachable from the drawer.
enum AppDestination { dashboard, myOrders, exports, notifications }

/// Top-level navigation. Each call clears the back stack, so switching
/// between drawer destinations never piles up screens.
class AppNavigator {
  AppNavigator._();

  static void _replaceAll(BuildContext context, Widget page) =>
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => page),
        (_) => false,
      );

  /// Called when the splash finishes: Dashboard if a session was kept, else Login.
  static Future<void> startApp(BuildContext context) async {
    final loggedIn = await AuthRepository().restoreSession();
    if (!context.mounted) return;

    loggedIn ? goToDashboard(context) : goToLogin(context);

    // A notification tapped while the app was closed opens its screen now.
    NotificationService.instance.onAppStarted();
  }

  static void goTo(BuildContext context, AppDestination destination) {
    switch (destination) {
      case AppDestination.dashboard:
        goToDashboard(context);
      case AppDestination.myOrders:
        goToMyOrders(context);
      case AppDestination.exports:
        goToExports(context);
      case AppDestination.notifications:
        goToNotifications(context);
    }
  }

  static void goToLogin(BuildContext context) => _replaceAll(
        context,
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(AuthRepository()),
          child: Builder(
            builder: (ctx) => LoginView(onLoggedIn: () => goToDashboard(ctx)),
          ),
        ),
      );

  static void goToDashboard(BuildContext context) => _replaceAll(
        context,
        ChangeNotifierProvider(
          create: (_) => DashboardViewModel(DashboardRepository())..load(),
          child: const DashboardView(),
        ),
      );

  static void goToMyOrders(BuildContext context) => _replaceAll(
        context,
        ChangeNotifierProvider(
          create: (_) => MyOrdersViewModel(OrdersRepository())..load(),
          child: const MyOrdersView(),
        ),
      );

  static void goToExports(BuildContext context) => _replaceAll(
        context,
        ChangeNotifierProvider(
          create: (_) => ExportsViewModel(ExportHistoryRepository())..load(),
          child: const ExportsView(),
        ),
      );

  /// The notification list uses the app-wide view model, so it needs no provider here.
  static void goToNotifications(BuildContext context) =>
      _replaceAll(context, const NotificationsView());
}