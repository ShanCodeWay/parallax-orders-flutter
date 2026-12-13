import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Round map marker: a colored circle with a white border and an icon.
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    required this.icon,
    required this.color,
    this.size = 36,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white, width: 3),
         boxShadow: [
  BoxShadow(
    color: Colors.black.withOpacity(0.25),
    blurRadius: 8,
    offset: const Offset(0, 3),
  ),
],
        ),
        child: Icon(icon, color: AppColors.white, size: size * 0.5),
      );
}