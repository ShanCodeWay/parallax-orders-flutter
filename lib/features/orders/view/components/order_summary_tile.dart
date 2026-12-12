import 'package:flutter/material.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/app_asset_icon.dart';
import '../../model/order_details_model.dart';
import 'order_number_chip.dart';

/// Receipt icon, order number chip, COD, weight and created date.
class OrderSummaryTile extends StatelessWidget {
  const OrderSummaryTile({super.key, required this.details});

  final OrderDetailsModel details;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppAssetIcon(path: AssetPaths.status, size: 64),
          AppSpacing.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OrderNumberChip(orderNumber: details.orderNumber),
                AppSpacing.gapMd,
                Text('COD: ${details.codLabel}', style: AppTextStyles.detail),
                AppSpacing.gapXs,
                Text('Weight: ${details.weightLabel}', style: AppTextStyles.detail),
                AppSpacing.gapXs,
                Text('Created on: ${details.createdLabel}', style: AppTextStyles.detail),
              ],
            ),
          ),
        ],
      );
}