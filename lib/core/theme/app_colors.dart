import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primaryRose = Color(0xFFE91E63);
  static const Color primaryGold = Color(0xFFFFD700);
  static const Color darkBg = Color(0xFF0D0D0D);
  static const Color darkSurface = Color(0xFF1A1A1A);
  static const Color darkCard = Color(0xFF242424);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color accent = Color(0xFFFF4081);
  static const Color surfaceGlass = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color shimmerBase = Color(0xFF2A2A2A);
  static const Color shimmerHighlight = Color(0xFF3A3A3A);
  static const Color errorRed = Color(0xFFCF6679);
  static const Color successGreen = Color(0xFF4CAF50);

  static const List<Color> roseGoldGradient = [
    Color(0xFFE91E63),
    Color(0xFFFFD700),
  ];

  static const List<Color> darkBgGradient = [
    Color(0xFF0D0D0D),
    Color(0xFF1A1A1A),
  ];
}
