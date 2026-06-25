import 'package:flutter/material.dart';

class AppColors {
  // 主色调 - 渐变
  static const Color primary = Color(0xFF667eea);
  static const Color primaryDark = Color(0xFF764ba2);

  // 功能色
  static const Color success = Color(0xFF4ade80);
  static const Color warning = Color(0xFFfbbf24);
  static const Color danger = Color(0xFFf87171);
  static const Color info = Color(0xFF60a5fa);

  // 文字色
  static const Color textPrimary = Color(0xFF1f2937);
  static const Color textSecondary = Color(0xFF6b7280);
  static const Color textLight = Color(0xFF9ca3af);

  // 背景色
  static const Color bgCard = Color(0xF2FFFFFF); // rgba(255,255,255,0.95)
  static const Color bgLight = Color(0xFFF9fafb);

  // 渐变
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF4ade80), Color(0xFF22c55e)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFf87171), Color(0xFFef4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
