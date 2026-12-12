import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class SeeMoreButton extends StatelessWidget {
  const SeeMoreButton({super.key, required this.onTap, this.label = 'see more'});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Text(label, style: AppTextStyles.labelAccent),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.primaryLight),
          ],
        ),
      );
}