import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/excel_service.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_state.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_scaffold.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/stat_summary_card.dart';
import '../model/order_status_count.dart';
import '../repository/export_repository.dart';
import '../repository/orders_repository.dart';
import '../viewmodel/my_orders_viewmodel.dart';
import '../viewmodel/orders_viewmodel.dart';
import 'orders_view.dart';
import '../repository/export_repository.dart';


class MyOrdersView extends StatelessWidget {
  const MyOrdersView({super.key});

  String _iconFor(String label) => switch (label) {
        'All Orders' => AssetPaths.ordersCount,
        'Draft' => AssetPaths.deliveryCharge,
        'Confirmed' => AssetPaths.invoiceValue,
        'Cancelled' => AssetPaths.pendingInvoice,
        'Delivered' || 'Rescheduled' => AssetPaths.paidInvoice,
        _ => AssetPaths.approvedInvoice,
      };

  void _openOrders(BuildContext context, OrderStatusCount item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
                   create: (_) => OrdersViewModel(
            OrdersRepository(),
            ExcelService(),
            ExportRepository(),
            status: item.filterStatus,
          )..load(),
          child: OrdersView(title: item.label),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyOrdersViewModel>();

    return AppScaffold(
      title: 'My Orders',
      current: AppDestination.myOrders,
      body: switch (vm.state) {
        LoadState.loading => const AppLoader(),
        LoadState.error => ErrorView(
            message: vm.errorMessage ?? 'Something went wrong.',
            onRetry: vm.load,
          ),
        LoadState.success => GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.lg,
              crossAxisSpacing: AppSpacing.lg,
              childAspectRatio: 1.0,
            ),
            itemCount: vm.counts.length,
            itemBuilder: (context, i) {
              final item = vm.counts[i];
              return StatSummaryCard(
                iconPath: _iconFor(item.label),
                value: formatCompact(item.count),
                label: item.label,
                onTap: () => _openOrders(context, item),
              );
            },
          ),
      },
    );
  }
}