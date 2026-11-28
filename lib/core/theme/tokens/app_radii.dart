import 'package:flutter/material.dart';

abstract final class AppRadii {
  static const Radius radiusXs = Radius.circular(4.0);
  static const Radius radiusSm = Radius.circular(8.0);
  static const Radius radiusMd = Radius.circular(12.0);
  static const Radius radiusLg = Radius.circular(16.0);
  static const Radius radiusXl = Radius.circular(20.0);
  static const Radius radiusFull = Radius.circular(100.0);

  static const BorderRadius xs = BorderRadius.all(radiusXs);
  static const BorderRadius sm = BorderRadius.all(radiusSm);
  static const BorderRadius md = BorderRadius.all(radiusMd);
  static const BorderRadius lg = BorderRadius.all(radiusLg);
  static const BorderRadius xl = BorderRadius.all(radiusXl);
  static const BorderRadius full = BorderRadius.all(radiusFull);

  static const double xsVal = 4.0;
  static const double smVal = 8.0;
  static const double mdVal = 12.0;
  static const double lgVal = 16.0;
  static const double xlVal = 20.0;
  static const double fullVal = 100.0;
}
