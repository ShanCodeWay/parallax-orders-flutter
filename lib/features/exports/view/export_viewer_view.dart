import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/excel_reader.dart';
import '../../../core/services/excel_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_scaffold.dart';
import '../../../shared/components/back_title_row.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/underline_tabs.dart';
import '../model/export_record.dart';
import '../viewmodel/export_viewer_viewmodel.dart';
import 'components/excel_table_view.dart';

/// Reads an exported Excel file inside the app.
class ExportViewerView extends StatelessWidget {
  const ExportViewerView({super.key});

  static Route<void> route(ExportRecord record) => MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => ExportViewerViewModel(record, ExcelReader(), ExcelService())..load(),
          child: const ExportViewerView(),
        ),
      );

  Future<void> _share(BuildContext context, ExportViewerViewModel vm) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await vm.share();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExportViewerViewModel>();
    final record = vm.record;

    return AppScaffold(
      title: 'Exported Files',
      current: AppDestination.exports,
      isRootScreen: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              AppSpacing.xs,
            ),
            child: BackTitleRow(
              title: record.fileName,
              trailing: vm.isSharing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      icon: const Icon(Icons.share_outlined, color: AppColors.grey),
                      onPressed: vm.state == LoadState.success ? () => _share(context, vm) : null,
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.sm,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${record.filter} \u00B7 ${record.rowCount} rows \u00B7 ${record.sizeLabel} \u00B7 ${record.createdLabel}',
                style: AppTextStyles.detail.copyWith(color: AppColors.grey),
              ),
            ),
          ),
          if (vm.state == LoadState.success && vm.sheets.length > 1)
            UnderlineTabs(
              labels: [for (final s in vm.sheets) s.name],
              selectedIndex: vm.selectedSheet,
              onChanged: vm.selectSheet,
            ),
          Expanded(
            child: switch (vm.state) {
              LoadState.loading => const AppLoader(),
              LoadState.error => ErrorView(
                  message: vm.errorMessage ?? 'This file could not be read.',
                  onRetry: vm.load,
                ),
              LoadState.success => ExcelTableView(sheet: vm.sheet),
            },
          ),
        ],
      ),
    );
  }
}