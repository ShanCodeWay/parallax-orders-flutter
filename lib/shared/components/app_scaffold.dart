import 'package:flutter/material.dart';
import '../../core/router/app_router.dart';
import 'app_drawer.dart';
import 'app_top_bar.dart';

/// Standard screen frame: top bar plus drawer.
/// Use it on every screen that shows ☰ in the design.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.current,
    required this.body,
    this.title,
    this.isRootScreen = true,
    this.onNotificationTap,
  });

  /// Which drawer item to highlight.
  final AppDestination current;
  final Widget body;
  final String? title;

  /// False for sub-screens pushed on top of a main screen.
  final bool isRootScreen;
  final VoidCallback? onNotificationTap;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppTopBar(title: title, onNotificationTap: onNotificationTap),
        drawer: AppDrawer(current: current, isRootScreen: isRootScreen),
        body: body,
      );
}