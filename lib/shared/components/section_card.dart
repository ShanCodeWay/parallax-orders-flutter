import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_card.dart';

/// Card with a centered section title and custom content.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          children: [
            Text(title, style: AppTextStyles.label, textAlign: TextAlign.center),
            AppSpacing.gapLg,
            child,
          ],
        ),
      );
}