import 'package:flutter/cupertino.dart';

class AppColors {
  AppColors._();

  /// The green for labels like "Theme" and "Default target".
  /// Deeper in light mode so it stays readable, brighter in dark mode.
  static const labelGreen = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF0B7A75),
    darkColor: Color(0xFF30D158),
  );
}