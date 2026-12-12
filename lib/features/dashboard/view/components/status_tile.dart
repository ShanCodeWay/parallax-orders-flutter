import 'package:flutter/material.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/status_style.dart';
import '../../../../shared/components/app_card.dart';
import '../../../../shared/components/mini_stat_card.dart';
import '../../../../shared/components/status_badge.dart';
import '../../model/status_stat_model.dart';

/// Expandable card for one order status.
class StatusTile extends StatelessWidget {
  const StatusTile({
    super.key,
    required this.stat,
    required this.isExpanded,
    required this.onToggle,
  });

  final StatusStatModel stat;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final style = StatusStyle.of(stat.name);

    return AppCard(
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: Column(
          children: [
            _Header(
              name: stat.name,
              style: style,
              showChevron: !isExpanded,
              onTap: onToggle,
            ),
            if (isExpanded) ...[
              AppSpacing.gapMd,
              Row(
                children: [
                  Expanded(
                    child: MiniStatCard(
                      title: 'No of Orders',
                      iconPath: AssetPaths.ordersCount,
                      value: stat.orderCount.toString(),
                    ),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: MiniStatCard(
                      title: 'Delivery Charge',
                      iconPath: AssetPaths.deliveryCharge,
                      value: stat.deliveryCharge.toStringAsFixed(2),
                    ),
                  ),
                ],
              ),
              AppSpacing.gapMd,
              GestureDetector(
                onTap: onToggle,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      'Ratio  :  ${stat.ratio.toStringAsFixed(0)}%',
                      style: AppTextStyles.subtitle.copyWith(fontSize: 16),
                    ),
                    const Icon(Icons.keyboard_arrow_up, color: AppColors.grey),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.style,
    required this.showChevron,
    required this.onTap,
  });

  final String name;
  final StatusStyle style;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            StatusBadge(color: style.color, icon: style.icon),
            AppSpacing.gapMd,
            Expanded(
              child: Text(
                name,
                style: AppTextStyles.subtitle.copyWith(fontSize: 16),
              ),
            ),
            if (showChevron)
              const Icon(Icons.keyboard_arrow_down, color: AppColors.grey),
          ],
        ),
      );
}