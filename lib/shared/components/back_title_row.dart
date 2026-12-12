import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Sub-header with a back arrow, a title and an optional trailing widget.
class BackTitleRow extends StatelessWidget {
  const BackTitleRow({super.key, required this.title, this.onBack, this.trailing});

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          GestureDetector(
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            child: const Icon(Icons.arrow_back_ios_new,
                size: 18, color: AppColors.primaryDark),
          ),
          AppSpacing.gapMd,
          Expanded(child: Text(title, style: AppTextStyles.label)),
          if (trailing != null) trailing!,
        ],
      );
}