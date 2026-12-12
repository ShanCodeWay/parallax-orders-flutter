import 'package:flutter/material.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Merchant logo from assets, with a text fallback until the file is added.
/// Set [light] for dark or gradient backgrounds (uses the white logo).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 56, this.light = false});

  final double height;
  final bool light;

  @override
  Widget build(BuildContext context) => Image.asset(
        light ? AssetPaths.logoLight : AssetPaths.logo,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Text(
          'LOGO',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading.copyWith(
            color: light ? AppColors.white : AppColors.primaryDark,
            letterSpacing: 2,
          ),
        ),
      );
}