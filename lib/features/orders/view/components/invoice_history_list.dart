import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/timeline_tile.dart';
import '../../../../shared/components/user_avatar_row.dart';
import '../../model/invoice_history_model.dart';

class InvoiceHistoryList extends StatelessWidget {
  const InvoiceHistoryList({super.key, required this.items});

  final List<InvoiceHistoryModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(child: Text('No invoices yet', style: AppTextStyles.subtitle));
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
              Text(item.status, style: AppTextStyles.detail),
              AppSpacing.gapXs,
              Text(item.amount, style: AppTextStyles.detail),
              AppSpacing.gapSm,
              UserAvatarRow(name: item.userName, role: item.userRole),
            ],
          ),
        );
      },
    );
  }
}