import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Systematic Clarity Typography Tokens → Flutter TextStyle
abstract class AppTextStyles {
  // ── display-lg: 48/700 ───────────────────────────────────────────────────
  static TextStyle displayLg({Color color = AppColors.onBackground}) =>
      GoogleFonts.inter(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 56 / 48,
        letterSpacing: -0.96, // -0.02em
        color: color,
      );

  // ── headline-lg: 32/600 ──────────────────────────────────────────────────
  static TextStyle headlineLg({Color color = AppColors.onBackground}) =>
      GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 40 / 32,
        letterSpacing: -0.32, // -0.01em
        color: color,
      );

  // ── headline-lg-mobile: 28/600 ───────────────────────────────────────────
  static TextStyle headlineLgMobile({Color color = AppColors.onBackground}) =>
      GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 36 / 28,
        color: color,
      );

  // ── headline-md: 24/600 ──────────────────────────────────────────────────
  static TextStyle headlineMd({Color color = AppColors.onBackground}) =>
      GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 32 / 24,
        color: color,
      );

  // ── title-lg: 20/500 ─────────────────────────────────────────────────────
  static TextStyle titleLg({Color color = AppColors.onBackground}) =>
      GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        height: 28 / 20,
        color: color,
      );

  // ── body-lg: 16/400 ──────────────────────────────────────────────────────
  static TextStyle bodyLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: color,
      );

  // ── body-lg semi-bold variant ─────────────────────────────────────────────
  static TextStyle bodyLgSemiBold({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 24 / 16,
        color: color,
      );

  // ── body-md: 14/400 ──────────────────────────────────────────────────────
  static TextStyle bodyMd({Color color = AppColors.onSurfaceVariant}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: color,
      );

  // ── body-md semi-bold: 14/600 ────────────────────────────────────────────
  static TextStyle bodyMdSemiBold({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: color,
      );

  // ── label-md: 12/600 — used for caps labels, badges ──────────────────────
  static TextStyle labelMd({Color color = AppColors.onSurfaceVariant}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.6, // 0.05em
        color: color,
      );

  // ── numeric data: 16/600 with slight spacing ──────────────────────────────
  static TextStyle numericData({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.32, // 0.02em
        color: color,
      );

  // ── balance display: 32/700 ───────────────────────────────────────────────
  static TextStyle balanceDisplay({Color color = AppColors.primaryContainer}) =>
      GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 40 / 32,
        letterSpacing: -0.64,
        color: color,
      );
}
