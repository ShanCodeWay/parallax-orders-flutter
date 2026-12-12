import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class AppTextLink extends StatelessWidget {
  const AppTextLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
        child: TextButton(onPressed: onTap, child: Text(label, style: AppTextStyles.link)),
      );
}