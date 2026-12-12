import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_scaffold.dart';
import '../../../shared/components/back_title_row.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/order_card.dart';
import '../viewmodel/order_details_viewmodel.dart';
import '../viewmodel/orders_viewmodel.dart';
import 'order_details_view.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key, required this.title});

  final String title;

  Future<void> _download(BuildContext context, OrdersViewModel vm) async {
    final path = await vm.downloadExcel();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(path == null
          ? 'Download failed. Please try again.'
          : 'Excel file saved: $path'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrdersViewModel>();

    return AppScaffold(
      title: 'My Orders',
      current: AppDestination.myOrders,
      isRootScreen: false,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding, AppSpacing.sm, AppSpacing.screenPadding, 0),
        child: Column(
          children: [
            BackTitleRow(
              title: title,
              trailing: vm.isDownloading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      icon: const Icon(Icons.download_outlined, color: AppColors.grey),
                      onPressed: vm.orders.isEmpty ? null : () => _download(context, vm),
                    ),
            ),
            AppSpacing.gapMd,
            Expanded(child: _Body(vm: vm)),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.vm});

  final OrdersViewModel vm;

  @override
  Widget build(BuildContext context) => switch (vm.state) {
        LoadState.loading => const AppLoader(),
        LoadState.error => ErrorView(
            message: vm.errorMessage ?? 'Something went wrong.',
            onRetry: vm.load,
          ),
        LoadState.success when vm.orders.isEmpty =>
          Center(child: Text('No orders found', style: AppTextStyles.subtitle)),
        LoadState.success => RefreshIndicator(
            onRefresh: vm.load,
            child: ListView.separated(
              padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.lg),
              itemCount: vm.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) => OrderCard(
                order: vm.orders[i],
                onTap: () => OrderDetailsView.show(context, vm.orders[i]),
                onAction: (action) => OrderDetailsView.show(
                  context,
                  vm.orders[i],
                  initialTab: action == OrderAction.addRemark
                      ? OrderDetailsViewModel.remarksTab
                      : null,
                ),
              ),
            ),
          ),
      };
}