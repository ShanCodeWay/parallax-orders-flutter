import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Light rounded box showing the order number.
class OrderNumberChip extends StatelessWidget {
  const OrderNumberChip({super.key, required this.orderNumber});

  final String orderNumber;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        ),
        child: Text(orderNumber, style: AppTextStyles.label),
      );
}