import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color red = Color(0xFFE50914);
  static const Color black = Color(0xFF000000);
  static const Color cardBg = Color(0xFF1F1F1F);
  static const Color greyText = Color(0xFFB3B3B3);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.black,
    colorScheme: ColorScheme.dark(
      primary: AppColors.red,
      onPrimary: Colors.white,
      surface: AppColors.black,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.black,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.black
              : Colors.white,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.cardBg,
        ),
      ),
    ),
  );
}
