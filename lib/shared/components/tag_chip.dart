import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: const ShapeDecoration(color: AppColors.tagBg, shape: StadiumBorder()),
        child: Text(label,
            style: AppTextStyles.detail.copyWith(color: AppColors.tagText)),
      );
}