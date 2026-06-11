import 'package:flutter/material.dart';

/// Systematic Clarity Design System — Color Tokens
/// Stitch Asset ID: 660bc492b6604f81b4cfcd7b41f94f1d
abstract class AppColors {
  // ── Primary ──────────────────────────────────────────────────────────────
  static const primary            = Color(0xFF004AC6);
  static const primaryContainer   = Color(0xFF2563EB); // Blue-600 (action blue)
  static const onPrimary          = Colors.white;
  static const onPrimaryContainer = Color(0xFFEEEFFF);
  static const primaryFixed       = Color(0xFFDBE1FF);
  static const primaryFixedDim    = Color(0xFFB4C5FF);

  // ── Secondary (Teal) ─────────────────────────────────────────────────────
  static const secondary            = Color(0xFF006B5F);
  static const secondaryContainer   = Color(0xFF6DF5E1);
  static const onSecondary          = Colors.white;
  static const onSecondaryContainer = Color(0xFF006F64);

  // ── Tertiary (Amber/Orange) ───────────────────────────────────────────────
  static const tertiary            = Color(0xFF943700);
  static const tertiaryContainer   = Color(0xFFBC4800);
  static const onTertiary          = Colors.white;
  static const onTertiaryContainer = Color(0xFFFFEDE6);

  // ── Surface ───────────────────────────────────────────────────────────────
  static const surface                = Color(0xFFFAF8FF);
  static const surfaceDim             = Color(0xFFD9D9E5);
  static const surfaceBright          = Color(0xFFFAF8FF);
  static const surfaceContainerLowest = Colors.white;
  static const surfaceContainerLow    = Color(0xFFF3F3FE);
  static const surfaceContainer       = Color(0xFFEDEDF9);
  static const surfaceContainerHigh   = Color(0xFFE7E7F3);
  static const surfaceContainerHighest= Color(0xFFE1E2ED);
  static const surfaceVariant         = Color(0xFFE1E2ED);

  // ── On-Surface ────────────────────────────────────────────────────────────
  static const onSurface        = Color(0xFF191B23);
  static const onSurfaceVariant = Color(0xFF434655);
  static const inverseSurface   = Color(0xFF2E3039);
  static const inverseOnSurface = Color(0xFFF0F0FB);

  // ── Background ────────────────────────────────────────────────────────────
  static const background   = Color(0xFFFAF8FF);
  static const onBackground = Color(0xFF191B23);

  // ── Outline ───────────────────────────────────────────────────────────────
  static const outline        = Color(0xFF737686);
  static const outlineVariant = Color(0xFFC3C6D7);

  // ── Error ─────────────────────────────────────────────────────────────────
  static const error          = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onError        = Colors.white;

  // ── Semantic: Financial ───────────────────────────────────────────────────
  static const incomeGreen  = Color(0xFF16A34A); // positive amounts
  static const expenseRed   = Color(0xFFDC2626); // negative amounts
  static const warningAmber = Color(0xFFF97316); // budget warning (70–89%)
  static const successTeal  = Color(0xFF0D9488); // on-track badge

  // ── Misc ──────────────────────────────────────────────────────────────────
  static const divider       = Color(0xFFE2E8F0); // Slate-200
  static const textSecondary = Color(0xFF64748B); // Slate-500
  static const cardBorder    = Color(0xFFE2E8F0);
}
