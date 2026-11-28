import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const String fontFamilyArabic = 'Cairo';
  static const String fontFamilyLatin = 'Inter';

  static TextStyle displayLarge(Color color) => TextStyle(
    fontFamily: fontFamilyArabic,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: color,
    height: 1.25,
    letterSpacing: -0.5,
  );

  static TextStyle titleLarge(Color color) => TextStyle(
    fontFamily: fontFamilyArabic,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.3,
  );

  static TextStyle titleMedium(Color color) => TextStyle(
    fontFamily: fontFamilyArabic,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.35,
  );

  static TextStyle bodyMedium(Color color) => TextStyle(
    fontFamily: fontFamilyArabic,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.5,
  );

  static TextStyle bodySmall(Color color) => TextStyle(
    fontFamily: fontFamilyArabic,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.4,
  );

  static TextStyle labelLarge(Color color) => TextStyle(
    fontFamily: fontFamilyArabic,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.2,
  );
}
