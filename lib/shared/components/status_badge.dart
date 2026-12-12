import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Colored circle with a white icon inside.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.color,
    required this.icon,
    this.size = 40,
  });

  final Color color;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.white, size: size * 0.55),
      );
}