import 'package:flutter/material.dart';

/// Blue, white, and purple color palette for RemindMeThere.
class AppColors {
  AppColors._();

  // Brand colors
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryBlueLight = Color(0xFF60A5FA);
  static const Color primaryBlueDark = Color(0xFF1D4ED8);

  static const Color secondaryPurple = Color(0xFF7C3AED);
  static const Color secondaryPurpleLight = Color(0xFFA78BFA);
  static const Color secondaryPurpleDark = Color(0xFF6D28D9);

  static const Color accentIndigo = Color(0xFF4F46E5);

  // Backward-compatible seed alias
  static const Color seed = primaryBlue;

  // Light mode surfaces
  static const Color lightBackground = Color(0xFFF5F7FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF2FF);
  static const Color lightOutline = Color(0xFFDCE3F8);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  // Dark mode surfaces
  static const Color darkBackground = Color(0xFF0B1020);
  static const Color darkSurface = Color(0xFF141B31);
  static const Color darkSurfaceVariant = Color(0xFF1D2642);
  static const Color darkOutline = Color(0xFF2C385E);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Semantic & badge colors
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);

  static const Color arriveBadge = Color(0xFF2563EB);
  static const Color leaveBadge = Color(0xFF7C3AED);

  // Signature gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, secondaryPurple],
  );

  static const LinearGradient brandGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
  );

  static LinearGradient subtleSurfaceGradient(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF17203A), Color(0xFF1C1B3A)],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFFFF), Color(0xFFF3F1FF)],
    );
  }
}
