import 'package:flutter/material.dart';
import 'package:book_n_go/core/theme/appearance_controller.dart';

abstract final class AppColors {
  // Colores principales de marca (manual de identidad).
  static const primary = Color(0xFF5102C6);
  static const primaryDark = Color(0xFF3A028D);
  static const secondary = Color(0xFF771CFF);
  static const accent = secondary;
  static const lavender = Color(0xFFE0D7FF);
  static const mint = Color(0xFF2FE0C0);

  static bool get _dark => AppearanceController.instance.isDark;

  static Color get background =>
      _dark ? const Color(0xFF12081F) : const Color(0xFFF8F6FE);
  static Color get surface =>
      _dark ? const Color(0xFF1C1030) : const Color(0xFFFFFFFF);
  static Color get surfaceVariant =>
      _dark ? const Color(0xFF2A1B45) : const Color(0xFFEFEAFB);

  static Color get textPrimary =>
      _dark ? const Color(0xFFF4F0FF) : const Color(0xFF231640);
  static Color get textSecondary =>
      _dark ? const Color(0xFFC8BEDD) : const Color(0xFF5E5578);
  static Color get textHint =>
      _dark ? const Color(0xFF9B90B4) : const Color(0xFF9C93B5);
  static Color get heading =>
      _dark ? const Color(0xFFD4C2FF) : primary;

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
