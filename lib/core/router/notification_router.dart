import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/exports/repository/export_history_repository.dart';
import '../../features/exports/view/export_viewer_view.dart';
import '../../features/notifications/viewmodel/notifications_viewmodel.dart';
import '../../features/orders/model/order_model.dart';
import '../../features/orders/view/order_details_view.dart';
import '../../features/orders/viewmodel/order_details_viewmodel.dart';
import '../../features/tracking/view/tracking_view.dart';
import '../errors/app_exception.dart';
import '../services/notification_target.dart';
import 'app_keys.dart';

/// Opens the right screen for a notification, from a tapped push or from the list.
class NotificationRouter {
  NotificationRouter._();

  static Future<void> open(NotificationTarget target) async {
    final navigator = navigatorKey.currentState;
    final context = navigator?.overlay?.context;
    if (navigator == null || context == null || !context.mounted) return;

    // Only logged-in users may see order data.
    if (FirebaseAuth.instance.currentUser == null) return;
    if (!target.canOpen) return;

    final id = target.notificationId;
    if (id != null) context.read<NotificationsViewModel>().markReadById(id);

    switch (target.type) {
      case 'remark_created':
        OrderDetailsView.show(
          context,
          OrderModel(orderNumber: target.orderNumber!, status: ''),
          initialTab: OrderDetailsViewModel.remarksTab,
        );
      case 'excel_created':
        await _openExport(navigator, target.exportId!);
      default:
        // order_status and anything else that names an order
        navigator.push(TrackingView.route(target.orderNumber!));
    }
  }

  static Future<void> _openExport(NavigatorState navigator, String exportId) async {
    try {
      final record = await ExportHistoryRepository().fetchById(exportId);
      navigator.push(ExportViewerView.route(record));
    } catch (e) {
      messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(friendlyMessage(e, fallback: 'Could not open the exported file.')),
        ),
      );
    }
  }
}