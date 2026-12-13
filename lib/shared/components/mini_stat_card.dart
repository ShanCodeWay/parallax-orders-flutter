import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_asset_icon.dart';

/// Light-blue card: title on top, icon and value below.
class MiniStatCard extends StatelessWidget {
  const MiniStatCard({
    super.key,
    required this.title,
    required this.iconPath,
    required this.value,
  });

  final String title;
  final String iconPath;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceTint,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCardnew),
        ),
        child: Column(
          children: [
            Text(title, style: AppTextStyles.label, textAlign: TextAlign.center),
            AppSpacing.gapMd,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppAssetIcon(path: iconPath, size: 40),
                AppSpacing.gapMd,
                Flexible(child: Text(value, style: AppTextStyles.label)),
              ],
            ),
          ],
        ),
      );
}