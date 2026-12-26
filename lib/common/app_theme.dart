import 'package:flutter/material.dart';

/// Nightreel colours: a night-sky background with a warm projector-light accent.
class AppColors {
  AppColors._();

  static const Color accent = Color(0xFFFFB84D);
  static const Color onAccent = Color(0xFF1B1204);
  static const Color background = Color(0xFF0A0D1C);
  static const Color cardBg = Color(0xFF171C33);
  static const Color outline = Color(0xFF333A5C);
  static const Color greyText = Color(0xFFADB2CB);
}

/// Display font for the wordmark and page headings.
const displayFont = "KronaOne";

const pageHeadingStyle = TextStyle(
  fontFamily: displayFont,
  color: Colors.white,
  fontSize: 21,
  height: 1.25,
);

ThemeData buildAppTheme() {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      surface: AppColors.background,
      surfaceContainerHigh: AppColors.cardBg,
      outline: AppColors.outline,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    sliderTheme: const SliderThemeData(inactiveTrackColor: Colors.white30),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        disabledBackgroundColor: AppColors.outline,
        minimumSize: const Size(64, 50),
        shape: shape,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: AppColors.outline),
        minimumSize: const Size(64, 48),
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardBg,
      labelStyle: const TextStyle(color: AppColors.greyText),
      border: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.accent, width: 2),
      ),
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
