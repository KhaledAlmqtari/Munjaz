import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppGradients {
  static const LinearGradient lightBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.lightBgGradientStart,
      AppColors.lightBgGradientEnd,
    ],
  );

  static const LinearGradient darkBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.darkBgGradientStart,
      AppColors.darkBgGradientMid,
      AppColors.darkBgGradientEnd,
    ],
  );

  static const LinearGradient copperButtonLight = LinearGradient(
    colors: [Color(0xFFC97F55), AppColors.lightCopper],
  );

  static const LinearGradient copperButtonDark = LinearGradient(
    colors: [AppColors.darkCopper, Color(0xFFD48A5B)],
  );
}
