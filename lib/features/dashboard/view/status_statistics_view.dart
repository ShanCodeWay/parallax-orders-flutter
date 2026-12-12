import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_scaffold.dart';
import '../../../shared/components/back_title_row.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/powered_by_footer.dart';
import '../../../shared/components/see_more_button.dart';
import '../viewmodel/status_statistics_viewmodel.dart';
import 'components/status_tile.dart';

class StatusStatisticsView extends StatelessWidget {
  const StatusStatisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StatusStatisticsViewModel>();

    return AppScaffold(
      current: AppDestination.dashboard,
      isRootScreen: false,
      body: switch (vm.state) {
        LoadState.loading => const AppLoader(),
        LoadState.error => ErrorView(
            message: vm.errorMessage ?? 'Something went wrong.',
            onRetry: vm.load,
          ),
        LoadState.success => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              const BackTitleRow(title: 'Status Statistics'),
              AppSpacing.gapMd,
              for (var i = 0; i < vm.visible.length; i++) ...[
                StatusTile(
                  stat: vm.visible[i],
                  isExpanded: vm.expandedIndex == i,
                  onToggle: () => vm.toggle(i),
                ),
                AppSpacing.gapMd,
              ],
              if (vm.hasMore) SeeMoreButton(onTap: vm.showMore),
              AppSpacing.gapLg,
              const PoweredByFooter(),
            ],
          ),
      },
    );
  }
}