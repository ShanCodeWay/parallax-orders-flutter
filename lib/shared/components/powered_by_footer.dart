import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class PoweredByFooter extends StatelessWidget {
  const PoweredByFooter({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Text('Powered by curfox.lk', style: AppTextStyles.footer),
      );
}