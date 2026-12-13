import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/notification_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_scaffold.dart';
import '../../../shared/components/error_view.dart';
import '../model/app_notification.dart';
import '../viewmodel/notifications_viewmodel.dart';
import 'components/notification_card.dart';

/// The notification list: unread first in colour, tap to open, mark all as read.
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key, this.isRootScreen = true});

  /// False when opened from the bell, on top of another screen.
  final bool isRootScreen;

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const NotificationsView(isRootScreen: false)),
      );

  Future<void> _openNotification(
    BuildContext context,
    NotificationsViewModel vm,
    AppNotification notification,
  ) async {
    unawaited(vm.markRead(notification));

    if (!notification.target.canOpen) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('There is nothing to open for this notification.')),
      );
      return;
    }
    await NotificationRouter.open(notification.target);
  }

  Future<void> _markAll(BuildContext context, NotificationsViewModel vm) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await vm.markAllRead();
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationsViewModel>();

    return AppScaffold(
      title: 'Notifications',
      current: AppDestination.notifications,
      isRootScreen: isRootScreen,
      showBell: false,
      body: switch (vm.state) {
        LoadState.loading => const AppLoader(),
        LoadState.error => ErrorView(
            message: vm.errorMessage ?? 'Something went wrong.',
            onRetry: vm.retry,
          ),
        LoadState.success when vm.items.isEmpty => const _EmptyState(),
        LoadState.success => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        vm.unreadCount == 0 ? 'All caught up' : '${vm.unreadCount} unread',
                        style: AppTextStyles.subtitle.copyWith(fontSize: 16),
                      ),
                    ),
                    TextButton(
                      onPressed: vm.unreadCount == 0 ? null : () => _markAll(context, vm),
                      child: Text(
                        'Mark all as read',
                        style: AppTextStyles.labelAccent.copyWith(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => vm.retry(),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    itemCount: vm.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final item = vm.items[i];
                      return NotificationCard(
                        notification: item,
                        isUnread: vm.isUnread(item),
                        onTap: () => _openNotification(context, vm, item),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.notifications_off_outlined, size: 48, color: AppColors.grey),
              AppSpacing.gapMd,
              Text('No notifications yet', style: AppTextStyles.title),
              AppSpacing.gapSm,
              Text(
                'New remarks, exported files and order status changes will show up here.',
                style: AppTextStyles.detail,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}