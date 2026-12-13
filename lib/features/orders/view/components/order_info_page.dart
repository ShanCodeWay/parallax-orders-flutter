import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/info_block.dart';
import '../../../../shared/components/scroll_hint_button.dart';
import '../../../../shared/components/timeline_tile.dart';
import '../../model/order_details_model.dart';
import 'order_summary_tile.dart';

/// "View Order Details" page: summary, merchant and customer on a timeline.
class OrderInfoPage extends StatelessWidget {
  const OrderInfoPage({
    super.key,
    required this.details,
    required this.onMore,
    required this.onTrack,
  });

  final OrderDetailsModel details;
  final VoidCallback onMore;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text('View Order Details',
              style: AppTextStyles.subtitle.copyWith(fontSize: 16)),
          AppSpacing.gapLg,
          Expanded(
            child: ListView(
              children: [
                TimelineTile(child: OrderSummaryTile(details: details)),
                TimelineTile(
                  child: InfoBlock(
                    title: 'Merchant Details',
                    lines: [
                      details.merchantName,
                      details.merchantCode,
                      'Pickup Address: ${details.pickupAddress}',
                      'Origin City: ${details.originCity}',
                      'Origin Warehouse: ${details.originWarehouse}',
                    ],
                  ),
                ),
                TimelineTile(
                  isLast: true,
                  child: InfoBlock(
                    title: 'Customer Details',
                    lines: [
                      details.customerName,
                      details.customerCity,
                      details.customerEmail,
                      details.customerPhone,
                      'Destination City: ${details.destinationCity}',
                      'Destination Warehouse: ${details.destinationWarehouse}',
                    ],
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onTrack,
            icon: const Icon(Icons.route, color: AppColors.primary),
            label: Text(
              'Track order',
              style: AppTextStyles.label.copyWith(color: AppColors.primary),
            ),
          ),
          ScrollHintButton(onTap: onMore),
        ],
      );
}