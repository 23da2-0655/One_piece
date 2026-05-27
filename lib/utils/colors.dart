import 'package:flutter/material.dart';

class AppColors {
  // Main surface backgrounds
  static const Color surface = Color(0xFFF9F9F9);
  static const Color surfaceContainer = Color(0xFFEEEEEE);
  static const Color surfaceContainerLow = Color(0xFFF3F3F3);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerHighest = Color(0xFFE2E2E2);
  
  // Interactions & Elements
  static const Color primary = Color(0xFF5E5E5E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A1C1C);
  static const Color onSurfaceVariant = Color(0xFF4D4635);
  
  // Accents & Secondary (Gold)
  static const Color secondary = Color(0xFF735C00);
  static const Color onSecondary = Color(0xFFFFFFFF);
  
  // Custom Dark Mode values (if we used dark mode, following the CSS map loosely)
  static const Color darkSurface = Color(0xFF1B1B1B);
  static const Color darkOnSurface = Color(0xFFF9F9F9);
}
