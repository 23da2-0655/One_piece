import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTheme {
  // ─── Light Theme ──────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
      ),
      scaffoldBackgroundColor: AppColors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.epilogue(color: AppColors.onSurface, fontWeight: FontWeight.w800),
        displayMedium: GoogleFonts.epilogue(color: AppColors.onSurface, fontWeight: FontWeight.w800),
        displaySmall: GoogleFonts.epilogue(color: AppColors.onSurface, fontWeight: FontWeight.bold),
        headlineLarge: GoogleFonts.epilogue(color: AppColors.onSurface, fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.epilogue(color: AppColors.onSurface, fontWeight: FontWeight.bold),
        headlineSmall: GoogleFonts.epilogue(color: AppColors.onSurface, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.epilogue(color: AppColors.onSurface, fontWeight: FontWeight.w700),
        titleMedium: GoogleFonts.manrope(color: AppColors.onSurface, fontWeight: FontWeight.w600),
        titleSmall: GoogleFonts.manrope(color: AppColors.onSurface, fontWeight: FontWeight.w500),
        bodyLarge: GoogleFonts.manrope(color: AppColors.onSurface),
        bodyMedium: GoogleFonts.manrope(color: AppColors.onSurface),
        bodySmall: GoogleFonts.manrope(color: AppColors.onSurfaceVariant),
        labelLarge: GoogleFonts.manrope(color: AppColors.onSurface, fontWeight: FontWeight.w700, letterSpacing: 1.5),
        labelMedium: GoogleFonts.manrope(color: AppColors.onSurface, fontWeight: FontWeight.w700, letterSpacing: 1.5),
        labelSmall: GoogleFonts.manrope(color: AppColors.onSurface, fontWeight: FontWeight.w700, letterSpacing: 1.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.onSurface,
          foregroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurface,
          side: const BorderSide(color: AppColors.onSurface),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.surfaceContainerHighest),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.surfaceContainerHighest),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.onSurface),
        ),
        labelStyle: GoogleFonts.manrope(color: AppColors.onSurfaceVariant),
      ),
    );
  }

  // ─── Dark / Night Theme ───────────────────────────────────────────────────
  static ThemeData get darkTheme {
    const darkSurface = Color(0xFF121212);
    const darkSurfaceContainer = Color(0xFF1E1E1E);
    const darkSurfaceContainerHighest = Color(0xFF2C2C2C);
    const darkSurfaceContainerLowest = Color(0xFF0A0A0A);
    const darkOnSurface = Color(0xFFF0EDE6);
    const darkOnSurfaceVariant = Color(0xFFB0A899);
    const darkSecondary = Color(0xFFD4AF5A); // brighter gold for dark bg
    const darkPrimary = Color(0xFF9E9E9E);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        surface: darkSurface,
        onSurface: darkOnSurface,
        primary: darkPrimary,
        onPrimary: darkSurface,
        secondary: darkSecondary,
        onSecondary: darkSurface,
      ),
      scaffoldBackgroundColor: darkSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: darkOnSurface,
        elevation: 0,
        centerTitle: true,
      ),
      cardColor: darkSurfaceContainer,
      dividerColor: darkSurfaceContainerHighest,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.epilogue(color: darkOnSurface, fontWeight: FontWeight.w800),
        displayMedium: GoogleFonts.epilogue(color: darkOnSurface, fontWeight: FontWeight.w800),
        displaySmall: GoogleFonts.epilogue(color: darkOnSurface, fontWeight: FontWeight.bold),
        headlineLarge: GoogleFonts.epilogue(color: darkOnSurface, fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.epilogue(color: darkOnSurface, fontWeight: FontWeight.bold),
        headlineSmall: GoogleFonts.epilogue(color: darkOnSurface, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.epilogue(color: darkOnSurface, fontWeight: FontWeight.w700),
        titleMedium: GoogleFonts.manrope(color: darkOnSurface, fontWeight: FontWeight.w600),
        titleSmall: GoogleFonts.manrope(color: darkOnSurface, fontWeight: FontWeight.w500),
        bodyLarge: GoogleFonts.manrope(color: darkOnSurface),
        bodyMedium: GoogleFonts.manrope(color: darkOnSurface),
        bodySmall: GoogleFonts.manrope(color: darkOnSurfaceVariant),
        labelLarge: GoogleFonts.manrope(color: darkOnSurface, fontWeight: FontWeight.w700, letterSpacing: 1.5),
        labelMedium: GoogleFonts.manrope(color: darkOnSurface, fontWeight: FontWeight.w700, letterSpacing: 1.5),
        labelSmall: GoogleFonts.manrope(color: darkOnSurface, fontWeight: FontWeight.w700, letterSpacing: 1.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkOnSurface,
          foregroundColor: darkSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkOnSurface,
          side: const BorderSide(color: darkOnSurface),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceContainerLowest,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: darkSurfaceContainerHighest),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: darkSurfaceContainerHighest),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: darkOnSurface),
        ),
        labelStyle: GoogleFonts.manrope(color: darkOnSurfaceVariant),
      ),
    );
  }
}

