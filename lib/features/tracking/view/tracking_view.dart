import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_scaffold.dart';
import '../../../shared/components/back_title_row.dart';
import '../../../shared/components/error_view.dart';
import '../repository/tracking_repository.dart';
import '../viewmodel/tracking_viewmodel.dart';
import 'components/tracking_info_card.dart';
import 'components/tracking_map.dart';

/// "Track Order" screen: live map plus a status card.
class TrackingView extends StatelessWidget {
  const TrackingView({super.key});

  /// Route that creates the ViewModel and starts listening to the order.
  static Route<void> route(String orderNumber) => MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => TrackingViewModel(TrackingRepository(), orderNumber)..start(),
          child: const TrackingView(),
        ),
      );

  static Future<void> open(BuildContext context, String orderNumber) =>
      Navigator.of(context).push(route(orderNumber));

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TrackingViewModel>();

    return AppScaffold(
      title: 'My Orders',
      current: AppDestination.myOrders,
      isRootScreen: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              AppSpacing.sm,
            ),
            child: BackTitleRow(title: 'Track Order  ${vm.orderNumber}'),
          ),
          Expanded(
            child: switch (vm.state) {
              LoadState.loading => const AppLoader(),
              LoadState.error => ErrorView(
                  message: vm.errorMessage ?? 'Something went wrong.',
                  onRetry: vm.start,
                ),
              LoadState.success => Column(
                  children: [
                    Expanded(child: TrackingMap(tracking: vm.tracking!)),
                    TrackingInfoCard(tracking: vm.tracking!),
                  ],
                ),
            },
          ),
        ],
      ),
    );
  }
}