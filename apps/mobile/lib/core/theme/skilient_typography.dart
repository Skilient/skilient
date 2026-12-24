import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Skilient typography:
/// - Space Grotesk for UI & headings
/// - Spectral for belief moments only (welcome, tier-up, Record, certificates)
/// - JetBrains Mono for codes, IDs, counts, cryptographic proof
/// - Barlow for Verified CV previews
abstract final class SkilientTypography {
  /// Disable runtime font downloads during widget tests to avoid network calls.
  static bool useSystemFallback = false;

  static TextStyle ui({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
    if (useSystemFallback) return base;
    return GoogleFonts.spaceGrotesk(textStyle: base);
  }

  /// Belief moments only: welcome screen, tier-up celebration, The Record, certificates.
  static TextStyle belief({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w500,
    double? height,
    double? letterSpacing,
    Color? color,
    FontStyle? fontStyle,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.25,
      letterSpacing: letterSpacing,
      color: color,
      fontStyle: fontStyle,
    );
    if (useSystemFallback) return base;
    return GoogleFonts.spectral(textStyle: base);
  }

  /// Proof, verification codes, IDs, counts, and timestamps.
  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.35,
      letterSpacing: letterSpacing ?? 0.2,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    if (useSystemFallback) return base;
    return GoogleFonts.jetBrainsMono(textStyle: base);
  }

  /// Verified CV document preview typography.
  static TextStyle cv({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    Color? color,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.4,
      color: color,
    );
    if (useSystemFallback) return base;
    return GoogleFonts.barlow(textStyle: base);
  }

  static TextTheme buildTextTheme(Color ink, Color muted) {
    return TextTheme(
      displayLarge: ui(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.6,
        color: ink,
      ),
      displayMedium: ui(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.4,
        color: ink,
      ),
      headlineMedium: ui(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.3,
        color: ink,
      ),
      headlineSmall: ui(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: -0.2,
        color: ink,
      ),
      titleLarge: ui(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: ink,
      ),
      titleMedium: ui(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: ink,
      ),
      titleSmall: ui(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: ink,
      ),
      bodyLarge: ui(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: ink,
      ),
      bodyMedium: ui(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: ink,
      ),
      bodySmall: ui(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: muted,
      ),
      labelLarge: ui(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.1,
        color: ink,
      ),
      labelMedium: ui(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.2,
        color: muted,
      ),
      labelSmall: ui(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.2,
        letterSpacing: 0.3,
        color: muted,
      ),
    );
  }
}
