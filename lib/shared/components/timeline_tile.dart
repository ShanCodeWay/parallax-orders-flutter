import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// One timeline entry: blue dot, connecting line and content on the right.
class TimelineTile extends StatelessWidget {
  const TimelineTile({super.key, required this.child, this.isLast = false});

  final Widget child;
  final bool isLast;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 16,
              child: Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                        color: AppColors.timeline, shape: BoxShape.circle),
                  ),
                  if (!isLast)
                    Expanded(child: Container(width: 2, color: AppColors.timeline)),
                ],
              ),
            ),
            AppSpacing.gapMd,
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.xl),
                child: child,
              ),
            ),
          ],
        ),
      );
}