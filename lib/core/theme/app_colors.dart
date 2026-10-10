import 'package:flutter/material.dart';

abstract final class AppColors {
  // Colores principales de marca (manual de identidad).
  static const primary = Color(0xFF5102C6);
  static const primaryDark = Color(0xFF3A028D);
  static const secondary = Color(0xFF771CFF);
  static const accent = secondary;
  static const lavender = Color(0xFFE0D7FF);

  static const background = Color(0xFFF8F6FE);
  static const surface = Colors.white;
  static const surfaceVariant = Color(0xFFEFEAFB);

  static const textPrimary = Color(0xFF231640);
  static const textSecondary = Color(0xFF5E5578);
  static const textHint = Color(0xFF9C93B5);

  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFE65100);
  static const error = Color(0xFFC62828);

  // Acentos de dominio, alineados a la paleta de marca.
  static const flightBlue = Color(0xFF5B2EFF);
  static const hotelPurple = primary;
  static const activityGreen = Color(0xFF6B3DFF);

  // Alias usados por el logo y el splash.
  static const logoPurple = primary;
  static const logoPurpleDark = primaryDark;
  static const logoForeground = lavender;
}
