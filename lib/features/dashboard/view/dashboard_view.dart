import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_scaffold.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/powered_by_footer.dart';
import '../repository/status_repository.dart';
import '../viewmodel/dashboard_viewmodel.dart';
import '../viewmodel/status_statistics_viewmodel.dart';
import 'components/finance_stats_section.dart';
import 'components/orders_stats_section.dart';
import 'components/status_stats_section.dart';
import 'status_statistics_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  void _openStatusDetails(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => StatusStatisticsViewModel(StatusRepository())..load(),
            child: const StatusStatisticsView(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();

    return AppScaffold(
      title: 'Dashboard',
      current: AppDestination.dashboard,
      body: switch (vm.state) {
        LoadState.loading => const AppLoader(),
        LoadState.error => ErrorView(
            message: vm.errorMessage ?? 'Something went wrong.',
            onRetry: vm.load,
          ),
        LoadState.success => RefreshIndicator(
            onRefresh: vm.load,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                OrdersStatsSection(stats: vm.stats!),
                AppSpacing.gapLg,
                FinanceStatsSection(stats: vm.stats!),
                AppSpacing.gapLg,
                StatusStatsSection(onShowDetails: () => _openStatusDetails(context)),
                AppSpacing.gapXl,
                const PoweredByFooter(),
              ],
            ),
          ),
      },
    );
  }
}