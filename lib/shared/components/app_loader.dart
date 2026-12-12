import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.color = AppColors.primary});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      Center(child: CircularProgressIndicator(color: color));
}