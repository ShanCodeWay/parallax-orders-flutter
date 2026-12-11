import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const primaryDark = Color(0xFF03519B);
  static const primary = Color(0xFF0598D1);
  static const primaryLight = Color(0xFF68B6EF);

  // Backgrounds
  static const white = Color(0xFFFFFFFF);
  static const background = Color(0xFFF9FCFE);

  // Text / neutral
  static const grey = Color(0xFF6C6868);
  static const border = grey; // TODO: confirm input border color in Figma

  // Gradient (splash / login background)
  static const primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryDark, primary],
  );

  // Statistic / chart palette
  static const statPurple = Color(0xFF7E72F2);
  static const statOrange = Color(0xFFFF9F43);
  static const statGreen = Color(0xFF28C76F);
  static const statAqua = Color(0xFF72F2E3);
  static const statBlue = Color(0xFF0598D1);
  static const statDeepOrange = Color(0xFFE97019);
  static const statLime = Color(0xFF05D13E);
  static const statYellow = Color(0xFFE8EC41);
  static const statPink = Color(0xFFF864FB);

  static const statPalette = [
    statPurple, statOrange, statGreen, statAqua, statBlue,
    statDeepOrange, statLime, statYellow, statPink,
  ];
}