import 'package:flutter/material.dart';

class AppColors {
  // Palette from spec
  static const primaryGreen = Color(0xFF2E7D32);
  static const lightGreen = Color(0xFF66BB6A);
  static const soilBrown = Color(0xFF6D4C41);
  static const skyBlue = Color(0xFF29B6F6);
  static const gold = Color(0xFFD4AF37);

  static const cardWhite = Color(0xFFFFFFFF);
  static const darkBg = Color(0xFF0E1210);

  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF9A825);
  static const danger = Color(0xFFC62828);

  static LinearGradient heroGradient({bool dark = false}) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [Color(0xFF0F1B14), Color(0xFF0E1210)]
            : const [Color(0xFFE9F7EC), Color(0xFFE7F4FF)],
      );
}

