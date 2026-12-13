import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Merchant logo rendered from SVG.
/// Set [light] for dark or gradient backgrounds.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 100, this.light = false});

  final double height;
  final bool light;

 @override
Widget build(BuildContext context) => Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SvgPicture.asset(
        AssetPaths.logo,
        height: height,
        fit: BoxFit.contain,
        colorFilter: light
            ? const ColorFilter.mode(AppColors.white, BlendMode.srcIn)
            : null,
        placeholderBuilder: (_) => Text(
          'LOGO',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading.copyWith(
            color: light ? AppColors.white : AppColors.primaryDark,
            letterSpacing: 2,
          ),
        ),
      ),
    );
}