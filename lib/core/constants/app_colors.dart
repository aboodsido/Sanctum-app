import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Deep Purple/Indigo theme
  static const Color primaryDark = Color(0xFF1A1B2E);
  static const Color primaryLight = Color(0xFF2D2F48);
  static const Color accent = Color(0xFF6C63FF);
  static const Color accentLight = Color(0xFF8B84FF);

  // Gradient Colors
  static const Color gradientStart = Color(0xFF6C63FF);
  static const Color gradientEnd = Color(0xFF9D5CFF);

  // Background Colors
  static const Color backgroundDark = Color(0xFF0F1014);
  static const Color backgroundLight = Color(0xFFF5F5F7);
  static const Color cardDark = Color(0xFF1E1F2E);
  static const Color cardLight = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B3C1);
  static const Color textDark = Color(0xFF1A1B2E);
  static const Color textGray = Color(0xFF6B6D7C);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFFF5252);
  static const Color warning = Color(0xFFFFB74D);
  static const Color info = Color(0xFF42A5F5);

  // Utility Colors
  static const Color divider = Color(0xFF2D2F48);
  static const Color shadow = Color(0x1A000000);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E1F2E), Color(0xFF2D2F48)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
