import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF4A90E2);
  static const Color primaryDark = Color(0xFF2C5F8A);
  static const Color primaryLight = Color(0xFF7CB8F7);
  static const Color primaryGradientStart = Color(0xFF4A90E2);
  static const Color primaryGradientEnd = Color(0xFF357ABD);

  // Status Colors
  static const Color connected = Color(0xFF4CAF50);
  static const Color disconnected = Color(0xFFF44336);
  static const Color connecting = Color(0xFFFF9800);
  static const Color warning = Color(0xFFFFC107);

  // Neutral Colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF43A047);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Card Colors
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1E1E1E);

  // Gradient Colors
  static const List<Color> primaryGradient = [
    primaryGradientStart,
    primaryGradientEnd,
  ];
  static const List<Color> successGradient = [success, Color(0xFF2E7D32)];
  static const List<Color> errorGradient = [error, Color(0xFFC62828)];
}
