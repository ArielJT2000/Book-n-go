import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:book_n_go/core/theme/app_colors.dart';

abstract final class AppTextStyles {
  static TextStyle get _base => GoogleFonts.poppins(
    color: AppColors.textPrimary,
  );

  static TextStyle get displayLarge => _base.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: AppColors.heading,
  );

  static TextStyle get displayMedium => _base.copyWith(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.heading,
  );

  static TextStyle get headlineLarge => _base.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.heading,
  );

  static TextStyle get headlineMedium => _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.heading,
  );

  static TextStyle get titleLarge => _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get titleMedium => _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get bodyLarge => _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static TextStyle get bodyMedium => _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static TextStyle get bodySmall => _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
  );

  static TextStyle get labelLarge => _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  static TextStyle get labelSmall => _base.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textHint,
    letterSpacing: 0.5,
  );

  /// Tipografía secundaria de marca (Brittany Signature).
  static const signature = TextStyle(
    fontFamily: 'BrittanySignature',
    fontSize: 34,
    color: AppColors.secondary,
    height: 1.2,
  );

  /// Variante más pequeña para subtítulos de pantalla.
  static const signatureSubtitle = TextStyle(
    fontFamily: 'BrittanySignature',
    fontSize: 22,
    color: AppColors.secondary,
    height: 1.2,
  );
}
