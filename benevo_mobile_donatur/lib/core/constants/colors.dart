import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF4A359F);
  static const Color primaryIndigo = Color(0xFF5138A8);
  static const Color primaryDark = Color(0xFF2C1952);
  static const Color primaryLight = Color(0xFF7A58B0);

  // Secondary / pastel accents
  static const Color secondaryPastel = Color(0xFFB3A7E6);
  static const Color secondaryPastelLight = Color(0xFFD6CEF2);

  // Neutral & text colors
  static const Color textPrimary = Color(0xFF1E192B);
  static const Color textSecondary = Color(0xFF757185);
  static const Color textHint = Color(0xFFA8A3B8);
  static const Color textLink = Color(0xFF4A359F);

  // Border & background
  static const Color inputBorder = Color(0xFFD4CDE6);
  static const Color inputIcon = Color(0xFFA59EBA);
  static const Color background = Color(0xFFFFFFFF);
  static const Color cardBackground = Colors.white;
  static const Color cardShadow = Color(0x1A4A359F);

  // Accent
  static const Color accentHeart = Color(0xFFF6E784);

  // Grayscale filter for frozen campaigns
  static const ColorFilter grayscaleFilter = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}
