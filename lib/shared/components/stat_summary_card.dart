import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_asset_icon.dart';
import 'app_card.dart';

/// Square card: icon, bold value and a grey label. Tappable.
class StatSummaryCard extends StatelessWidget {
  const StatSummaryCard({
    super.key,
    required this.iconPath,
    required this.value,
    required this.label,
    this.onTap,
  });

  final String iconPath;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
       child: AppCard(
  padding: const EdgeInsets.all(AppSpacing.sm),
  borderRadius: AppSpacing.radiusCardnew,
  child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppAssetIcon(path: iconPath, size: 48),
              AppSpacing.gapSm,
              Text(value, style: AppTextStyles.title),
              AppSpacing.gapXs,
              Text(
                label,
                style: AppTextStyles.statLabel,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
}