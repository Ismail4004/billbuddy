import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// BillBuddy design tokens.
/// Visual world: a real paper receipt — thermal paper cream, ink black,
/// a stamped "amount due" orange, a settled-up green, faded carbon-copy gray.
class AppColors {
  static const Color ink = Color(0xFF1B1B1F);
  static const Color paper = Color(0xFFFAF8F2);
  static const Color paperShade = Color(0xFFF0ECE1);
  static const Color stamp = Color(0xFFE4521B);
  static const Color settled = Color(0xFF2F6B4F);
  static const Color faded = Color(0xFF8B8578);
  static const Color hairline = Color(0xFFD8D2C2);
  static const Color danger = Color(0xFFC23B3B);
}

class AppTextStyles {
  // Display / totals: monospace, like a receipt printer.
  static TextStyle get mono => GoogleFonts.jetBrainsMono();
  // Body / UI labels: clean humanist sans.
  static TextStyle get sans => GoogleFonts.workSans();
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.paperShade,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.stamp,
      primary: AppColors.stamp,
      secondary: AppColors.settled,
      surface: AppColors.paper,
      error: AppColors.danger,
      brightness: Brightness.light,
    ),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
      fontFamily: AppTextStyles.sans.fontFamily,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.paperShade,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.mono.copyWith(
        color: AppColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.stamp,
        foregroundColor: AppColors.paper,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        textStyle: AppTextStyles.sans.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.hairline, width: 1.4),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        textStyle: AppTextStyles.sans.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.stamp, width: 1.6),
      ),
      hintStyle: AppTextStyles.sans.copyWith(color: AppColors.faded),
      labelStyle: AppTextStyles.sans.copyWith(color: AppColors.faded),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.hairline,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: AppTextStyles.sans.copyWith(color: AppColors.paper),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  );
}
