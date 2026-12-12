import 'package:flutter/material.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../shared/components/section_card.dart';
import '../../../../shared/components/stat_grid.dart';
import '../../../../shared/components/stat_item.dart';
import '../../model/stats_model.dart';

class FinanceStatsSection extends StatelessWidget {
  const FinanceStatsSection({super.key, required this.stats});

  final StatsModel stats;

  @override
  Widget build(BuildContext context) => SectionCard(
        title: 'Finance Statistics',
        child: StatGrid(items: [
          StatItem(
            iconPath: AssetPaths.invoiceValue,
            value: formatCompact(stats.invoiceValue),
            label: 'Invoice value',
          ),
          StatItem(
            iconPath: AssetPaths.pendingInvoice,
            value: formatCompact(stats.pendingInvoice),
            label: 'Pending Invoice',
          ),
          StatItem(
            iconPath: AssetPaths.paidInvoice,
            value: formatCompact(stats.paidInvoice),
            label: 'Paid Invoice value',
          ),
          StatItem(
            iconPath: AssetPaths.approvedInvoice,
            value: formatCompact(stats.approvedInvoice),
            label: 'Approved Invoice',
          ),
        ]),
      );
}