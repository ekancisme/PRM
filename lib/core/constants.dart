import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF2563EB); // Stitch Royal Blue
  static const Color primaryDark = Color(0xFF004AC6); // Alternative Blue
  static const Color secondary = Color(0xFF006E2F); // Stitch Emerald Green
  static const Color tertiary = Color(0xFF8E3C00); // Stitch Orange
  
  static const Color background = Color(0xFFF7F9FB);
  static const Color surface = Colors.white;
  static const Color onSurface = Color(0xFF191C1E);
  static const Color onSurfaceVariant = Color(0xFF434655);
  static const Color outline = Color(0xFF737686);
  static const Color outlineVariant = Color(0xFFC3C6D7);
  static const Color error = Color(0xFFBA1A1A);
  
  // Custom shades for glassmorphic cards
  static Color glassBg = Colors.white.withOpacity(0.8);
  static Color glassBorder = Colors.white.withOpacity(0.2);
}

class AppRadius {
  static const double base = 20.0;     // For cards, containers, modals
  static const double button = 16.0;   // For buttons and text inputs
  static const double small = 8.0;     // Small tags
  
  static BorderRadius baseBorder = BorderRadius.circular(base);
  static BorderRadius buttonBorder = BorderRadius.circular(button);
  static BorderRadius smallBorder = BorderRadius.circular(small);
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  
  static const double containerMargin = 24.0;
}
