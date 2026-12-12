import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle _inter({
    required double size,
    required FontWeight weight,
    required double height,
    double letterSpacing = 0,
    Color color = Colors.black,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color,
      );

  // Inter Extra Bold 24 / 100%
  static TextStyle get heading => _inter(size: 24, weight: FontWeight.w800, height: 1.0);

  // Inter Bold 20 / 100%
  static TextStyle get title => _inter(size: 20, weight: FontWeight.w700, height: 1.0);

  // Inter Bold 16 / 24px / +0.5 (button label)
  static TextStyle get button =>
      _inter(size: 16, weight: FontWeight.w700, height: 1.5, letterSpacing: 0.5, color: AppColors.white);

  // Inter Medium 16 / 24px / -0.25 (body)
  static TextStyle get body =>
      _inter(size: 16, weight: FontWeight.w500, height: 1.5, letterSpacing: -0.25);

  // Inter Medium 16 / 100% (labels)
  static TextStyle get label => _inter(size: 16, weight: FontWeight.w500, height: 1.0);

  // Inter Medium 16 / 100% light blue
  static TextStyle get labelAccent => label.copyWith(color: AppColors.primaryLight);

// Inter Medium 16 grey (stat labels)
static TextStyle get statLabel =>
    _inter(size: 16, weight: FontWeight.w500, height: 1.2, color: AppColors.grey);

// Inter SemiBold 12 grey (footer)
static TextStyle get footer =>
    _inter(size: 12, weight: FontWeight.w600, height: 1.0, color: AppColors.grey);

  // Inter SemiBold 14 grey (order number)
static TextStyle get orderId =>
    _inter(size: 14, weight: FontWeight.w600, height: 1.2, color: AppColors.grey);

// Inter Medium 14 (status chip; color is set by StatusChip)
static TextStyle get chip =>
    _inter(size: 14, weight: FontWeight.w500, height: 1.2);

    // Inter Medium 14 (tabs)
static TextStyle get tab => _inter(size: 14, weight: FontWeight.w500, height: 1.2);

// Inter Regular 14 (detail rows)
static TextStyle get detail => _inter(size: 14, weight: FontWeight.w400, height: 1.3);

 // Inter Medium 16 in the link color
static TextStyle get link => label.copyWith(color: AppColors.link);


  // Inter Medium 18 / 100% grey
  static TextStyle get subtitle =>
      _inter(size: 18, weight: FontWeight.w500, height: 1.0, color: AppColors.grey);
}