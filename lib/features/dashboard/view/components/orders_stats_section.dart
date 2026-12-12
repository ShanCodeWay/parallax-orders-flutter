import 'package:flutter/material.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../shared/components/section_card.dart';
import '../../../../shared/components/stat_grid.dart';
import '../../../../shared/components/stat_item.dart';
import '../../model/stats_model.dart';

class OrdersStatsSection extends StatelessWidget {
  const OrdersStatsSection({super.key, required this.stats});

  final StatsModel stats;

  @override
  Widget build(BuildContext context) => SectionCard(
        title: 'Orders Statistics',
        child: StatGrid(items: [
          StatItem(
            iconPath: AssetPaths.ordersCount,
            value: formatCompact(stats.ordersCount),
            label: 'Orders Count',
          ),
          StatItem(
            iconPath: AssetPaths.deliveryCharge,
            value: formatCompact(stats.deliveryCharge),
            label: 'Total Delivery Charge',
          ),
        ]),
      );
}