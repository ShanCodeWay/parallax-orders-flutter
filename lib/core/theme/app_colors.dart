import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const primaryDark = Color(0xFF03519B);
  static const primary = Color(0xFF0598D1);
  static const primaryLight = Color(0xFF68B6EF);


static const statRed = Color(0xFFEA5455);      // Cancelled badge (guessed)
static const surfaceTint = Color(0xFFEAF6FD);  // light-blue mini cards (guessed)


// Status chips (guessed from the design; replace with Dev Mode values)
static const chipBlueBg = Color(0xFFD6EDFB);
static const chipBlueText = Color(0xFF1E7FC2);
static const chipRedBg = Color(0xFFF9CFC8);
static const chipRedText = Color(0xFFB3382C);
static const chipGreenBg = Color(0xFFDDF7E3);
static const chipGreenText = Color(0xFF2E8B4A);
static const chipGreyBg = Color(0xFFEDEDED);

static const timeline = Color(0xFF3FC1F0);  // dots, line, tab underline
static const tagBg = Color(0xFFFDE3E3);
static const tagText = Color(0xFFD32F2F);

static const hint = Color(0xFFB8B3B4);
static const link = Color(0xFF6C8FEF);
static const error = Color(0xFFD32F2F);
static const buttonShadow = Color(0xFF7B61FF);

// Log In button: dark blue bottom-left to light blue top-right
static const buttonGradient = LinearGradient(
  begin: Alignment.bottomLeft,
  end: Alignment.topRight,
  colors: [primaryDark, primary],
);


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