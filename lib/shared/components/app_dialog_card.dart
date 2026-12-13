import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// White rounded dialog body with a close (✕) button in the top right.
class AppDialogCard extends StatelessWidget {
  const AppDialogCard({super.key, required this.child, this.onClose});

  final Widget child;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCardnew),
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.close, size: 18, color: AppColors.grey),
                onPressed: onClose ?? () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      );
}