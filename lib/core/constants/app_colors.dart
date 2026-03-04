import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFF6750A4);
  static const Color primaryLight = Color(0xFF7F67BE);
  static const Color primaryDark = Color(0xFF4F378B);

  // Secondary colors
  static const Color secondary = Color(0xFF625B71);
  static const Color secondaryLight = Color(0xFF7D5260);

  // Surface colors
  static const Color surfaceLight = Color(0xFFFFFBFE);
  static const Color surfaceDark = Color(0xFF1C1B1F);

  // Background colors
  static const Color backgroundLight = Color(0xFFFFFBFE);
  static const Color backgroundDark = Color(0xFF1C1B1F);

  // Editor colors
  static const Color lineNumberBackground = Color(0xFFF5F5F5);
  static const Color lineNumberBackgroundDark = Color(0xFF2D2D2D);
  static const Color lineNumberText = Color(0xFF999999);
  static const Color lineNumberTextDark = Color(0xFF666666);

  // Highlight colors
  static const Color matchHighlight = Color(0xFFFFEB3B);
  static const Color matchHighlightDark = Color(0xFF806D00);
  static const Color currentMatchHighlight = Color(0xFFFF9800);
  static const Color currentMatchHighlightDark = Color(0xFFB36B00);

  // Diff colors
  static const Color diffAdded = Color(0xFFE8F5E9);
  static const Color diffAddedDark = Color(0xFF1B5E20);
  static const Color diffRemoved = Color(0xFFFFEBEE);
  static const Color diffRemovedDark = Color(0xFFB71C1C);
  static const Color diffAddedText = Color(0xFF2E7D32);
  static const Color diffRemovedText = Color(0xFFC62828);

  // Error and success
  static const Color error = Color(0xFFB3261E);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFE65100);

  // Josa correction colors
  static const Color josaCorrect = Color(0xFF4CAF50);
  static const Color josaIncorrect = Color(0xFFFF5722);
}
