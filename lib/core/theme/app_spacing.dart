import 'package:flutter/material.dart';

class AppSpacing {
  AppSpacing._();

  // Spacing scale
  static const double xs = 4, sm = 8, md = 16, lg = 24, xl = 32, xxl = 48;

  // Screen padding (Figma: login form x=37, other screens x=18)
  static const double formPadding = 37;
  static const double screenPadding = 18;

static const double radiusCard = 8;
static const double radiusCardnew = 16;
  // Radius
  static const double radiusButton = 8;

  // Component sizes (Figma)
  static const double buttonHeight = 46;
  static const double dropdownHeight = 57;
  static const double inputBorderWidth = 1;

  // Gaps
  static const gapXs = SizedBox(width: xs, height: xs);
  static const gapSm = SizedBox(width: sm, height: sm);
  static const gapMd = SizedBox(width: md, height: md);
  static const gapLg = SizedBox(width: lg, height: lg);
  static const gapXl = SizedBox(width: xl, height: xl);
}