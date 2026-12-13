import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_scaffold.dart';
import '../../../shared/components/error_view.dart';
import '../model/export_record.dart';
import '../viewmodel/exports_viewmodel.dart';
import 'components/export_card.dart';
import 'export_viewer_view.dart';

/// "Exported Files": every Excel file the user has exported.
class ExportsView extends StatelessWidget {
  const ExportsView({super.key});

  void _open(BuildContext context, ExportRecord record) =>
      Navigator.of(context).push(ExportViewerView.route(record));

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExportsViewModel>();

    return AppScaffold(
      title: 'Exported Files',
      current: AppDestination.exports,
      body: switch (vm.state) {
        LoadState.loading => const AppLoader(),
        LoadState.error => ErrorView(
            message: vm.errorMessage ?? 'Something went wrong.',
            onRetry: vm.load,
          ),
        LoadState.success when vm.exports.isEmpty => _EmptyState(onRefresh: vm.load),
        LoadState.success => RefreshIndicator(
            onRefresh: vm.load,
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              itemCount: vm.exports.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) => ExportCard(
                record: vm.exports[i],
                onTap: () => _open(context, vm.exports[i]),
              ),
            ),
          ),
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.folder_open_outlined, size: 48, color: AppColors.grey),
              AppSpacing.gapMd,
              Text('No exported files yet', style: AppTextStyles.title),
              AppSpacing.gapSm,
              Text(
                'Open an orders list and tap the download icon to create one.',
                style: AppTextStyles.detail,
                textAlign: TextAlign.center,
              ),
              AppSpacing.gapMd,
              TextButton(
                onPressed: onRefresh,
                child: Text('Refresh', style: AppTextStyles.labelAccent),
              ),
            ],
          ),
        ),
      );
}