import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized Typography Scale Engine for Swiss Science School & College.
/// Ensures consistent font sizes, weights, letter-spacing, and line-heights.
class AppTypography {
  // Font Family Constant
  static const String fontFamily = 'Roboto';

  // Display / Hero Titles (28px - 32px)
  static TextStyle displayHero({bool isDark = false, Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 30.0,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.2,
        color: color ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      );

  // Heading 1 - Page / Section Titles (22px - 24px)
  static TextStyle h1({bool isDark = false, Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 22.0,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.3,
        color: color ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      );

  // Heading 2 - Card / Modal Titles (18px - 20px)
  static TextStyle h2({bool isDark = false, Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18.0,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
        color: color ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      );

  // Heading 3 - Widget / Table Column Headers (15px - 16px)
  static TextStyle h3({bool isDark = false, Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.0,
        height: 1.4,
        color: color ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      );

  // Body Primary - Form Inputs, List Titles, Standard Text (13px - 14px)
  static TextStyle bodyPrimary({bool isDark = false, Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.0,
        height: 1.45,
        color: color ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
      );

  // Body Secondary - Muted Subtitles, Helper Text (12px - 13px)
  static TextStyle bodySecondary({bool isDark = false, Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.0,
        height: 1.4,
        color: color ?? (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
      );

  // Caption & Badge Text (11px - 12px)
  static TextStyle captionBadge({bool isDark = false, Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 11.0,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.2,
        color: color ?? (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
      );
}
