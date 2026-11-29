import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color ink = Color(0xFF17171A);
  static const Color red = Color(0xFFD9261C);
  static const Color redLight = Color(0xFFFF5A4D);
  static const Color gold = Color(0xFFFFC21A);
  static const Color goldDeep = Color(0xFFE5A400);
  static const Color cream = Color(0xFFFBF7EF);
  static const Color creamDeep = Color(0xFFF3ECDD);

  static const Color error = Color(0xFFE5484D);
  static const Color success = Color(0xFF2FB36D);
  static const Color info = Color(0xFF1E88F0);

  static const LinearGradient flagGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [ink, red, gold],
  );
}
