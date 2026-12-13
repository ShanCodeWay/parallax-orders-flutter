import 'package:flutter/material.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/app_asset_icon.dart';
import '../../../../shared/components/app_card.dart';

/// Collapsed status card: icon, title and a "show details" link.
class StatusStatsSection extends StatelessWidget {
  const StatusStatsSection({super.key, this.onShowDetails});

  final VoidCallback? onShowDetails;

  @override
 @override
Widget build(BuildContext context) => AppCard(
      borderRadius: AppSpacing.radiusCardnew,
      child: Row(
          children: [
            const AppAssetIcon(path: AssetPaths.status),
            AppSpacing.gapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Status Statistics', style: AppTextStyles.label),
                  AppSpacing.gapSm,
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: onShowDetails,
                      child: Text('show details', style: AppTextStyles.labelAccent),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}