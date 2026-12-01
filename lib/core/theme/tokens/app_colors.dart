import 'package:flutter/material.dart';

abstract final class AppColors {
  // Light Mode Colors (iOS Refined + MUNJIZ Copper Accent)
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightBgGradientStart = Color(0xFFF2F2F7);
  static const Color lightBgGradientEnd = Color(0xFFE5E5EA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSecondarySurface = Color(0xFFF2F2F7);
  static const Color lightTextPrimary = Color(0xFF000000);
  static const Color lightTextSecondary = Color(0x993C3C43); // #3C3C43 at 60% opacity
  static const Color lightBorder = Color(0xFFC6C6C8);
  static const Color lightCopper = Color(0xFFB86F45);

  // Dark Mode Colors (iOS Refined + MUNJIZ Copper Accent)
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkBgGradientStart = Color(0xFF000000);
  static const Color darkBgGradientMid = Color(0xFF1C1C1E);
  static const Color darkBgGradientEnd = Color(0xFF1C1C1E);
  static const Color darkCard = Color(0xFF1C1C1E);
  static const Color darkSecondarySurface = Color(0xFF2C2C2E);
  static const Color darkElevatedSurface = Color(0xFF2C2C2E);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0x99EBEBF5); // #EBEBF5 at 60% opacity
  static const Color darkBorder = Color(0xFF38383A);
  static const Color darkCopper = Color(0xFFE39A6B);

  // Supporting Semantic Colors
  static const Color oliveLight = Color(0xFF7A8060);
  static const Color oliveDark = Color(0xFFA3AA80);

  static const Color aiPurpleLight = Color(0xFF8565B5);
  static const Color aiPurpleDark = Color(0xFFB69AE8);

  static const Color infoBlueLight = Color(0xFF557FA6);
  static const Color infoBlueDark = Color(0xFF8DB9E1);

  static const Color successLight = Color(0xFF4F8A65);
  static const Color successDark = Color(0xFF75B78A);

  static const Color warningLight = Color(0xFFC58A3A);
  static const Color warningDark = Color(0xFFE5B567);

  static const Color errorLight = Color(0xFFC85D53);
  static const Color errorDark = Color(0xFFF08B80);

  // Convenient Primary & Semantic Aliases
  static const Color primaryCopper = lightCopper;
  static const Color primaryBlue = infoBlueLight;   // alias مستخدم في بعض الصفحات
  static const Color warningAmber = warningLight;
  static const Color errorRed = errorLight;
  static const Color successGreen = successLight;
  static const Color infoBlue = infoBlueLight;
  static const Color oliveGreen = oliveLight;
  static const Color aiPurple = aiPurpleLight;
}
