import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_button.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.formPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, style: AppTextStyles.body, textAlign: TextAlign.center),
              AppSpacing.gapLg,
              AppButton(label: 'Retry', onPressed: onRetry),
            ],
          ),
        ),
      );
}