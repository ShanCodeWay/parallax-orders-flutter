import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Colored pill showing an order status.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  (Color, Color) get _colors => switch (status.toLowerCase()) {
        'confirmed' => (AppColors.chipBlueBg, AppColors.chipBlueText),
        'cancelled' || 'failed to deliver' => (AppColors.chipRedBg, AppColors.chipRedText),
        'delivered' || 'partially delivered' => (AppColors.chipGreenBg, AppColors.chipGreenText),
        _ => (AppColors.chipGreyBg, AppColors.grey),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Text(status, style: AppTextStyles.chip.copyWith(color: fg)),
    );
  }
}