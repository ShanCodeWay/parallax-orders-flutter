import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/app_dialog_card.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/scroll_hint_button.dart';
import '../../../shared/components/underline_tabs.dart';
import '../../tracking/view/tracking_view.dart';
import '../model/order_model.dart';
import '../repository/orders_repository.dart';
import '../viewmodel/order_details_viewmodel.dart';
import 'components/add_remark_sheet.dart';
import 'components/invoice_history_list.dart';
import 'components/order_history_list.dart';
import 'components/order_info_page.dart';
import 'components/remarks_list.dart';

class OrderDetailsView extends StatelessWidget {
  const OrderDetailsView({super.key});

  /// Opens the dialog for [order]. Leave [initialTab] null to start on the
  /// "View Order Details" page, or pass 0 / 1 / 2 to jump to a tab.
  static Future<void> show(BuildContext context, OrderModel order, {int? initialTab}) =>
      showDialog<void>(
        context: context,
        builder: (_) => ChangeNotifierProvider(
          create: (_) => OrderDetailsViewModel(
            OrdersRepository(),
            order.orderNumber,
            initialTab: initialTab,
          )..load(),
          child: const OrderDetailsView(),
        ),
      );

  /// Closes the dialog and opens the live tracking map for the order.
  void _track(BuildContext context, String orderNumber) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(TrackingView.route(orderNumber));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrderDetailsViewModel>();

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(12, 90, 12, 50),
      child: AppDialogCard(
        child: switch (vm.state) {
          LoadState.loading => const AppLoader(),
          LoadState.error => ErrorView(
              message: vm.errorMessage ?? 'Something went wrong.',
              onRetry: vm.load,
            ),
          LoadState.success => vm.showTabs
              ? _TabsPage(vm: vm)
              : OrderInfoPage(
                  details: vm.details!,
                  onMore: vm.openTabs,
                  onTrack: () => _track(context, vm.orderNumber),
                ),
        },
      ),
    );
  }
}

class _TabsPage extends StatelessWidget {
  const _TabsPage({required this.vm});

  final OrderDetailsViewModel vm;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          UnderlineTabs(
            labels: OrderDetailsViewModel.tabs,
            selectedIndex: vm.selectedTab,
            onChanged: vm.selectTab,
          ),
          AppSpacing.gapLg,
          Expanded(
            child: switch (vm.selectedTab) {
              0 => OrderHistoryList(items: vm.orderHistory),
              1 => InvoiceHistoryList(items: vm.invoiceHistory),
              _ => RemarksList(remarks: vm.remarks),
            },
          ),
          if (vm.selectedTab == OrderDetailsViewModel.remarksTab) ...[
            AppSpacing.gapMd,
            AppButton(
              label: 'Add Remark',
              onPressed: () => showAddRemarkSheet(context, vm),
            ),
          ],
          ScrollHintButton(up: true, onTap: vm.backToDetails),
        ],
      );
}