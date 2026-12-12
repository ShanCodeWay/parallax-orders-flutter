import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_asset_icon.dart';

/// Icon on the left, bold value and grey label on the right.
class StatItem extends StatelessWidget {
  const StatItem({
    super.key,
    required this.iconPath,
    required this.value,
    required this.label,
  });

  final String iconPath;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAssetIcon(path: iconPath),
          AppSpacing.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTextStyles.heading),
                AppSpacing.gapSm,
                Text(label, style: AppTextStyles.statLabel),
              ],
            ),
          ),
        ],
      );
}