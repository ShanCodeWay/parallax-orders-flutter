import 'package:flutter/material.dart';
import '../../core/router/app_router.dart';
import 'app_drawer.dart';
import 'app_top_bar.dart';

/// Standard screen frame: top bar plus drawer.
/// Use it on every screen that shows the menu icon in the design.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.current,
    required this.body,
    this.title,
    this.isRootScreen = true,
    this.showBell = true,
    this.onNotificationTap,
  });

  /// Which drawer item to highlight.
  final AppDestination current;
  final Widget body;
  final String? title;

  /// False for sub-screens pushed on top of a main screen.
  final bool isRootScreen;

  /// False on the notification screen, where the bell would be pointless.
  final bool showBell;
  final VoidCallback? onNotificationTap;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppTopBar(
          title: title,
          showBell: showBell,
          onNotificationTap: onNotificationTap,
        ),
        drawer: AppDrawer(current: current, isRootScreen: isRootScreen),
        body: body,
      );
}