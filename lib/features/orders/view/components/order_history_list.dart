import 'package:flutter/material.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/timeline_tile.dart';
import '../../../../shared/components/user_avatar_row.dart';
import '../../model/order_history_model.dart';

class OrderHistoryList extends StatelessWidget {
  const OrderHistoryList({super.key, required this.items});

  final List<OrderHistoryModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(child: Text('No history yet', style: AppTextStyles.subtitle));
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (_, i) {
        final item = items[i];
        return TimelineTile(
          isLast: i == items.length - 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.status.toUpperCase(), style: AppTextStyles.detail),
              AppSpacing.gapXs,
              Text(item.description, style: AppTextStyles.detail),
              AppSpacing.gapSm,
              UserAvatarRow(
                name: item.userName,
                role: item.userRole,
                avatarPath: AssetPaths.userPhoto,
                ringed: true,
              ),
            ],
          ),
        );
      },
    );
  }
}