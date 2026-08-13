import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  static TextStyle get _base => GoogleFonts.inter(letterSpacing: -0.4);

  // ── iOS-Inspired Hierarchy ────────────────────────────────────────────────
  
  static TextStyle largeTitle(bool isDark) => _base.copyWith(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
    letterSpacing: -1.0,
  );

  static TextStyle title1(bool isDark) => _base.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
    letterSpacing: -0.8,
  );

  static TextStyle title2(bool isDark) => _base.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  );

  static TextStyle title3(bool isDark) => _base.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  );

  static TextStyle headline(bool isDark) => _base.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  );

  static TextStyle body(bool isDark) => _base.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  );

  static TextStyle callout(bool isDark) => _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  );

  static TextStyle subheadline(bool isDark) => _base.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
  );

  static TextStyle footnote(bool isDark) => _base.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
  );

  static TextStyle caption(bool isDark) => _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
  );

  // ── Commerce Specific ─────────────────────────────────────────────────────
  
  static TextStyle price(bool isDark) => _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle salePrice(bool isDark) => _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.discount,
    letterSpacing: -0.5,
  );

  static TextStyle metric(bool isDark) => _base.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  );

  static TextStyle aiHeading(bool isDark) => _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.aiAccent,
  );
}
