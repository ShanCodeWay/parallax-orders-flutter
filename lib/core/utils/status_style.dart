import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Badge color and icon for each order status name.
class StatusStyle {
  const StatusStyle(this.color, this.icon);
  final Color color;
  final IconData icon;

  static StatusStyle of(String status) => switch (status.toLowerCase()) {
        'pickup rider assigned' => const StatusStyle(AppColors.statPurple, Icons.add),
        'picked up' => const StatusStyle(AppColors.statOrange, Icons.check),
        'confirmed' => const StatusStyle(AppColors.statGreen, Icons.check),
        'cancelled' => const StatusStyle(AppColors.statRed, Icons.pie_chart_rounded),
        'delivered' => const StatusStyle(AppColors.statAqua, Icons.add),
        'partially delivered' => const StatusStyle(AppColors.statBlue, Icons.check),
        _ => const StatusStyle(AppColors.statPink, Icons.local_shipping_outlined),
      };
}