import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// §1.2  SystematicClarityTheme — Additive ThemeExtension
//
// Implements the "Systematic Clarity" design system tokens from
// stitch_finwhiz_ui_ux_concept:
//   • Primary electric blue #004ede
//   • Hanken Grotesk for display/headline, Inter for body/labels
//   • Soft neutral surface palette with pill-shaped components
//
// Added alongside legacy AppTheme tokens — no legacy removal.
// ═══════════════════════════════════════════════════════════════════════════════

class SystematicClarityTheme
    extends ThemeExtension<SystematicClarityTheme> {
  const SystematicClarityTheme({
    required this.primary,
    required this.onPrimary,
    required this.background,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.surfaceContainer,
    required this.surfaceContainerLow,
    required this.surfaceContainerLowest,
    required this.outlineVariant,
    required this.error,
    required this.success,
    required this.warning,
    required this.headlineXL,
    required this.headlineLG,
    required this.bodyMD,
    required this.bodySM,
    required this.labelMD,
    required this.labelSM,
  });

  // ── Color tokens ────────────────────────────────────────────────────────────
  final Color primary;               // #004ede  electric blue
  final Color onPrimary;             // white on primary
  final Color background;            // page background
  final Color onSurface;             // primary text on surface
  final Color onSurfaceVariant;      // secondary text / icon
  final Color surfaceContainer;      // card / bottom sheet
  final Color surfaceContainerLow;   // slightly elevated surface
  final Color surfaceContainerLowest; // input field fill
  final Color outlineVariant;        // dividers / inactive borders
  final Color error;                 // #ba1a1a   error red (per spec)
  final Color success;               // green for verified states
  final Color warning;               // amber warnings

  // ── Typography tokens ───────────────────────────────────────────────────────
  final TextStyle headlineXL;   // Hanken Grotesk 28 w700
  final TextStyle headlineLG;   // Hanken Grotesk 22 w700
  final TextStyle bodyMD;       // Inter 15 w400
  final TextStyle bodySM;       // Inter 13 w400
  final TextStyle labelMD;      // Inter 15 w600
  final TextStyle labelSM;      // Inter 12 w600

  // ── Factory: Light ──────────────────────────────────────────────────────────
  static SystematicClarityTheme light() => SystematicClarityTheme(
    primary:                  const Color(0xFF004EDE),  // #004ede per DESIGN.md
    onPrimary:                const Color(0xFFFFFFFF),
    background:               const Color(0xFFF7F9FB),  // #f7f9fb surface
    onSurface:                const Color(0xFF191C1E),  // #191c1e on-surface
    onSurfaceVariant:         const Color(0xFF434655),  // #434655 on-surface-variant
    surfaceContainer:         const Color(0xFFECEEF0),  // #eceef0 surface-container
    surfaceContainerLow:      const Color(0xFFF2F4F6),  // #f2f4f6 surface-container-low
    surfaceContainerLowest:   const Color(0xFFFFFFFF),  // #ffffff surface-container-lowest
    outlineVariant:           const Color(0xFFC3C5D8),  // #c3c5d8 outline-variant
    error:                    const Color(0xFFBA1A1A),  // #ba1a1a per DESIGN.md
    success:                  const Color(0xFF1B8A4E),
    warning:                  const Color(0xFFB45309),
    // Typography — exact DESIGN.md specs
    headlineXL: GoogleFonts.hankenGrotesk(fontSize: 36, fontWeight: FontWeight.w800, color: const Color(0xFF191C1E), letterSpacing: -0.02 * 36, height: 44 / 36),
    headlineLG: GoogleFonts.hankenGrotesk(fontSize: 28, fontWeight: FontWeight.w700, color: const Color(0xFF191C1E), letterSpacing: -0.01 * 28, height: 36 / 28),
    bodyMD:     GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: const Color(0xFF191C1E), height: 24 / 16),
    bodySM:     GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: const Color(0xFF434655), height: 20 / 14),
    labelMD:    GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF191C1E), height: 24 / 16),
    labelSM:    GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF434655), height: 20 / 14),
  );

  // ── Factory: Dark ───────────────────────────────────────────────────────────
  static SystematicClarityTheme dark() => SystematicClarityTheme(
    primary:                  const Color(0xFF5B9BFF),
    onPrimary:                const Color(0xFF00225A),
    background:               const Color(0xFF0D1117),
    onSurface:                const Color(0xFFE8EAED),
    onSurfaceVariant:         const Color(0xFF9AA0AD),
    surfaceContainer:         const Color(0xFF1E2330),
    surfaceContainerLow:      const Color(0xFF181D28),
    surfaceContainerLowest:   const Color(0xFF141820),
    outlineVariant:           const Color(0xFF2D3342),
    error:                    const Color(0xFFFF897D),
    success:                  const Color(0xFF57C189),
    warning:                  const Color(0xFFFBBF24),
    headlineXL: GoogleFonts.hankenGrotesk(fontSize: 28, fontWeight: FontWeight.w700, color: const Color(0xFFE8EAED)),
    headlineLG: GoogleFonts.hankenGrotesk(fontSize: 22, fontWeight: FontWeight.w700, color: const Color(0xFFE8EAED)),
    bodyMD:     GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w400, color: const Color(0xFFE8EAED)),
    bodySM:     GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: const Color(0xFF9AA0AD)),
    labelMD:    GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFFE8EAED)),
    labelSM:    GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF9AA0AD)),
  );

  // ── ThemeExtension overrides ─────────────────────────────────────────────────
  @override
  SystematicClarityTheme copyWith({
    Color? primary, Color? onPrimary, Color? background,
    Color? onSurface, Color? onSurfaceVariant,
    Color? surfaceContainer, Color? surfaceContainerLow, Color? surfaceContainerLowest,
    Color? outlineVariant, Color? error, Color? success, Color? warning,
    TextStyle? headlineXL, TextStyle? headlineLG,
    TextStyle? bodyMD, TextStyle? bodySM, TextStyle? labelMD, TextStyle? labelSM,
  }) {
    return SystematicClarityTheme(
      primary:                  primary                ?? this.primary,
      onPrimary:                onPrimary              ?? this.onPrimary,
      background:               background             ?? this.background,
      onSurface:                onSurface              ?? this.onSurface,
      onSurfaceVariant:         onSurfaceVariant       ?? this.onSurfaceVariant,
      surfaceContainer:         surfaceContainer       ?? this.surfaceContainer,
      surfaceContainerLow:      surfaceContainerLow    ?? this.surfaceContainerLow,
      surfaceContainerLowest:   surfaceContainerLowest ?? this.surfaceContainerLowest,
      outlineVariant:           outlineVariant         ?? this.outlineVariant,
      error:                    error                  ?? this.error,
      success:                  success                ?? this.success,
      warning:                  warning                ?? this.warning,
      headlineXL: headlineXL ?? this.headlineXL,
      headlineLG: headlineLG ?? this.headlineLG,
      bodyMD:     bodyMD     ?? this.bodyMD,
      bodySM:     bodySM     ?? this.bodySM,
      labelMD:    labelMD    ?? this.labelMD,
      labelSM:    labelSM    ?? this.labelSM,
    );
  }

  @override
  SystematicClarityTheme lerp(SystematicClarityTheme? other, double t) {
    if (other == null) return this;
    return SystematicClarityTheme(
      primary:                  Color.lerp(primary, other.primary, t)!,
      onPrimary:                Color.lerp(onPrimary, other.onPrimary, t)!,
      background:               Color.lerp(background, other.background, t)!,
      onSurface:                Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant:         Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
      surfaceContainer:         Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerLow:      Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      surfaceContainerLowest:   Color.lerp(surfaceContainerLowest, other.surfaceContainerLowest, t)!,
      outlineVariant:           Color.lerp(outlineVariant, other.outlineVariant, t)!,
      error:                    Color.lerp(error, other.error, t)!,
      success:                  Color.lerp(success, other.success, t)!,
      warning:                  Color.lerp(warning, other.warning, t)!,
      headlineXL: TextStyle.lerp(headlineXL, other.headlineXL, t)!,
      headlineLG: TextStyle.lerp(headlineLG, other.headlineLG, t)!,
      bodyMD:     TextStyle.lerp(bodyMD,     other.bodyMD,     t)!,
      bodySM:     TextStyle.lerp(bodySM,     other.bodySM,     t)!,
      labelMD:    TextStyle.lerp(labelMD,    other.labelMD,    t)!,
      labelSM:    TextStyle.lerp(labelSM,    other.labelSM,    t)!,
    );
  }
}

class AppTheme {
  static const Color primaryColor = Color(0xFF2962FF); // Deep blue
  static const Color primaryDarkColor = Color(0xFF60A5FA); // Lighter blue for better contrast in dark mode
  static const Color backgroundColor = Color(0xFFF8F9FA); // Off-white
  static const Color backgroundDarkColor = Color(0xFF000000); // Pitch black
  static const Color surfaceColor = Colors.white;
  static const Color surfaceDarkColor = Color(0xFF121212); // Slightly lighter black for cards
  static const Color textPrimaryColor = Color(0xFF111827);
  static const Color textPrimaryDarkColor = Color(0xFFF9FAFB);
  static const Color textSecondaryColor = Color(0xFF6B7280);
  static const Color textSecondaryDarkColor = Color(0xFF9CA3AF);
  static const Color successColor = Color(0xFF10B981);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color warningColor = Color(0xFFF59E0B);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        background: backgroundColor,
        surface: surfaceColor,
        onPrimary: Colors.white,
        onBackground: textPrimaryColor,
        onSurface: textPrimaryColor,
      ),
      scaffoldBackgroundColor: backgroundColor,
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: GoogleFonts.inter(color: textPrimaryColor, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.inter(color: textPrimaryColor, fontWeight: FontWeight.bold),
        titleMedium: GoogleFonts.inter(color: textPrimaryColor, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: textPrimaryColor),
        bodyMedium: GoogleFonts.inter(color: textSecondaryColor),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimaryColor),
        titleTextStyle: TextStyle(color: textPrimaryColor, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }
          return Colors.white;
        }),
        trackColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor.withOpacity(0.5);
          }
          return Colors.grey.shade300;
        }),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.withValues(alpha: 0.05)),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        hintStyle: TextStyle(color: textSecondaryColor.withValues(alpha: 0.5)),
      ),
      // §1.2  Register Systematic Clarity design tokens as a ThemeExtension.
      extensions: <ThemeExtension<dynamic>>[
        SystematicClarityTheme.light(),
      ],
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: primaryDarkColor,
        background: backgroundDarkColor,
        surface: surfaceDarkColor,
        onPrimary: Colors.white,
        onBackground: textPrimaryDarkColor,
        onSurface: textPrimaryDarkColor,
      ),
      scaffoldBackgroundColor: backgroundDarkColor,
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: GoogleFonts.inter(color: textPrimaryDarkColor, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.inter(color: textPrimaryDarkColor, fontWeight: FontWeight.bold),
        titleMedium: GoogleFonts.inter(color: textPrimaryDarkColor, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: textPrimaryDarkColor),
        bodyMedium: GoogleFonts.inter(color: textSecondaryDarkColor),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundDarkColor,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimaryDarkColor),
        titleTextStyle: TextStyle(color: textPrimaryDarkColor, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDarkColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryDarkColor;
          }
          return Colors.grey.shade400;
        }),
        trackColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryDarkColor.withOpacity(0.5);
          }
          return Colors.grey.shade800;
        }),
      ),
      cardTheme: CardThemeData(
        color: surfaceDarkColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDarkColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryDarkColor, width: 2),
        ),
        hintStyle: TextStyle(color: textSecondaryDarkColor.withValues(alpha: 0.5)),
      ),
      // §1.2  Register Systematic Clarity design tokens as a ThemeExtension.
      extensions: <ThemeExtension<dynamic>>[
        SystematicClarityTheme.dark(),
      ],
    );
  }
}
