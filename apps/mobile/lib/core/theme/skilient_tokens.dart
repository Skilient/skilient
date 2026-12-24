import 'package:flutter/material.dart';

/// Skilient Obsidian & Cool Alabaster Liquid Glass design tokens.
/// Mirrors `apps/web/app/styles/tokens.css` (live app palette, WCAG 2.2 AA).

abstract final class SkilientRadii {
  static const double card = 24.0;
  static const double tile = 20.0;
  static const double well = 14.0;
  static const double tag = 6.0;
  static const double pill = 999.0;

  static final BorderRadius cardBorder = BorderRadius.circular(card);
  static final BorderRadius tileBorder = BorderRadius.circular(tile);
  static final BorderRadius wellBorder = BorderRadius.circular(well);
  static final BorderRadius tagBorder = BorderRadius.circular(tag);
  static final BorderRadius pillBorder = BorderRadius.circular(pill);
}

abstract final class SkilientMotion {
  static const Duration instant = Duration.zero;
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration press = Duration(milliseconds: 140);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration stamp = Duration(milliseconds: 500);

  static const Curve standard = Cubic(0.4, 0.0, 0.2, 1.0);
  static const Curve decelerate = Cubic(0.0, 0.0, 0.2, 1.0);
  static const Curve accelerate = Cubic(0.4, 0.0, 1.0, 1.0);
  static const Curve sharp = Cubic(0.4, 0.0, 0.6, 1.0);
}

/// Student tier levels in ascending order.
enum SkilientTier {
  raw('raw', 'Raw'),
  spark('spark', 'Spark'),
  flare('flare', 'Flare'),
  shine('shine', 'Shine'),
  radiant('radiant', 'Radiant'),
  luminary('luminary', 'Luminary');

  const SkilientTier(this.key, this.label);

  final String key;
  final String label;

  static SkilientTier? tryParse(String? rawValue) {
    if (rawValue == null || rawValue.isEmpty) return null;
    final normalized = rawValue.trim().toLowerCase();
    for (final t in values) {
      if (t.key == normalized) return t;
    }
    return null;
  }
}

@immutable
class SkilientColors extends ThemeExtension<SkilientColors> {
  const SkilientColors({
    required this.brightness,
    required this.surface,
    required this.surfaceHi,
    required this.surfaceLo,
    required this.surfaceSunk,
    required this.paper,
    required this.hairline,
    required this.hairlineStrong,
    required this.ink,
    required this.inkHover,
    required this.onInk,
    required this.muted,
    required this.faint,
    required this.signal,
    required this.signalHover,
    required this.signalPressed,
    required this.signalWash,
    required this.signalInk,
    required this.accentFill,
    required this.accentHover,
    required this.synergy,
    required this.verifiedInk,
    required this.onVerified,
    required this.errorInk,
    required this.successInk,
    required this.warningInk,
    required this.infoInk,
    required this.tierRaw,
    required this.tierSpark,
    required this.tierFlare,
    required this.tierShine,
    required this.tierRadiant,
    required this.tierLuminary,
    required this.tierRawText,
    required this.tierSparkText,
    required this.tierFlareText,
    required this.tierShineText,
    required this.tierRadiantText,
    required this.tierLuminaryText,
    required this.glassBg,
    required this.glassBgElevated,
    required this.glassBgSubtle,
    required this.glassBorder,
    required this.glassBorderHover,
    required this.glassSpecularTop,
    required this.glassShadow,
    required this.selectedBg,
    required this.selectedSolid,
    required this.selectedBorder,
    required this.unselectedBg,
    required this.unselectedBorder,
    required this.scrim,
  });

  final Brightness brightness;
  final Color surface;
  final Color surfaceHi;
  final Color surfaceLo;
  final Color surfaceSunk;
  final Color paper;
  final Color hairline;
  final Color hairlineStrong;
  final Color ink;
  final Color inkHover;
  final Color onInk;
  final Color muted;
  final Color faint;

  /// Brand crimson signal.
  final Color signal;
  final Color signalHover;
  final Color signalPressed;
  final Color signalWash;
  final Color signalInk;

  /// Solid electric blue for primary actions and selected controls (no gradients).
  final Color accentFill;
  final Color accentHover;
  final Color synergy;

  /// Verified teal — reserved strictly for verified proof & cryptographic verification.
  final Color verifiedInk;
  final Color onVerified;

  final Color errorInk;
  final Color successInk;
  final Color warningInk;
  final Color infoInk;

  final Color tierRaw;
  final Color tierSpark;
  final Color tierFlare;
  final Color tierShine;
  final Color tierRadiant;
  final Color tierLuminary;

  final Color tierRawText;
  final Color tierSparkText;
  final Color tierFlareText;
  final Color tierShineText;
  final Color tierRadiantText;
  final Color tierLuminaryText;

  final Color glassBg;
  final Color glassBgElevated;
  final Color glassBgSubtle;
  final Color glassBorder;
  final Color glassBorderHover;
  final Color glassSpecularTop;
  final Color glassShadow;

  final Color selectedBg;
  final Color selectedSolid;
  final Color selectedBorder;
  final Color unselectedBg;
  final Color unselectedBorder;
  final Color scrim;

  bool get isDark => brightness == Brightness.dark;

  Color tierColor(SkilientTier tier) {
    switch (tier) {
      case SkilientTier.raw:
        return tierRaw;
      case SkilientTier.spark:
        return tierSpark;
      case SkilientTier.flare:
        return tierFlare;
      case SkilientTier.shine:
        return tierShine;
      case SkilientTier.radiant:
        return tierRadiant;
      case SkilientTier.luminary:
        return tierLuminary;
    }
  }

  Color tierTextColor(SkilientTier tier) {
    switch (tier) {
      case SkilientTier.raw:
        return tierRawText;
      case SkilientTier.spark:
        return tierSparkText;
      case SkilientTier.flare:
        return tierFlareText;
      case SkilientTier.shine:
        return tierShineText;
      case SkilientTier.radiant:
        return tierRadiantText;
      case SkilientTier.luminary:
        return tierLuminaryText;
    }
  }

  /// Light Cool Alabaster Liquid Glass palette.
  static const SkilientColors light = SkilientColors(
    brightness: Brightness.light,
    surface: Color(0xFFF3F5FA),
    surfaceHi: Color(0xFFFFFFFF),
    surfaceLo: Color(0xFFE6EAF3),
    surfaceSunk: Color(0xFFE2E7F2),
    paper: Color(0xFFFFFFFF),
    hairline: Color(0xFFCFD7E6),
    hairlineStrong: Color(0xFF8796B2),
    ink: Color(0xFF0D1018),
    inkHover: Color(0xFF242B3D),
    onInk: Color(0xFFF3F5FA),
    muted: Color(0xFF475066),
    faint: Color(0xFF64708A),
    signal: Color(0xFFD91B42),
    signalHover: Color(0xFFB91436),
    signalPressed: Color(0xFF9F1239),
    signalWash: Color(0xFFFDE7EE),
    signalInk: Color(0xFFBE123C),
    accentFill: Color(0xFF1D4ED8),
    accentHover: Color(0xFF1E40AF),
    synergy: Color(0xFF2563EB),
    verifiedInk: Color(0xFF0B5F77),
    onVerified: Color(0xFFFFFFFF),
    errorInk: Color(0xFFB91C1C),
    successInk: Color(0xFF136532),
    warningInk: Color(0xFF8A4D00),
    infoInk: Color(0xFF1D4ED8),
    tierRaw: Color(0xFF94A3B8),
    tierSpark: Color(0xFF60A5FA),
    tierFlare: Color(0xFFFF5C7C),
    tierShine: Color(0xFFFACC15),
    tierRadiant: Color(0xFFF472B6),
    tierLuminary: Color(0xFFC084FC),
    tierRawText: Color(0xFF475569),
    tierSparkText: Color(0xFF1D4ED8),
    tierFlareText: Color(0xFFBE123C),
    tierShineText: Color(0xFF92400E),
    tierRadiantText: Color(0xFF9D174D),
    tierLuminaryText: Color(0xFF6D28D9),
    glassBg: Color.fromRGBO(255, 255, 255, 0.72),
    glassBgElevated: Color.fromRGBO(255, 255, 255, 0.88),
    glassBgSubtle: Color.fromRGBO(243, 245, 250, 0.56),
    glassBorder: Color.fromRGBO(13, 16, 24, 0.10),
    glassBorderHover: Color.fromRGBO(13, 16, 24, 0.22),
    glassSpecularTop: Color.fromRGBO(255, 255, 255, 0.90),
    glassShadow: Color.fromRGBO(15, 23, 42, 0.10),
    selectedBg: Color.fromRGBO(29, 78, 216, 0.12),
    selectedSolid: Color(0xFF1D4ED8),
    selectedBorder: Color.fromRGBO(29, 78, 216, 0.42),
    unselectedBg: Color.fromRGBO(255, 255, 255, 0.50),
    unselectedBorder: Color.fromRGBO(13, 16, 24, 0.10),
    scrim: Color.fromRGBO(13, 16, 24, 0.34),
  );

  /// Dark Obsidian Liquid Glass palette.
  static const SkilientColors dark = SkilientColors(
    brightness: Brightness.dark,
    surface: Color(0xFF09090D),
    surfaceHi: Color(0xFF13151F),
    surfaceLo: Color(0xFF050508),
    surfaceSunk: Color(0xFF10121C),
    paper: Color(0xFF12141E),
    hairline: Color(0xFF1E2333),
    hairlineStrong: Color(0xFF4A536E),
    ink: Color(0xFFF3F5FA),
    inkHover: Color(0xFFDCE3F2),
    onInk: Color(0xFF09090D),
    muted: Color(0xFF9EA6BD),
    faint: Color(0xFF6C748C),
    signal: Color(0xFFE11D48),
    signalHover: Color(0xFFC81642),
    signalPressed: Color(0xFF9F1239),
    signalWash: Color(0xFF2E1020),
    signalInk: Color(0xFFFF5C7C),
    accentFill: Color(0xFF2563EB),
    accentHover: Color(0xFF1D4ED8),
    synergy: Color(0xFF3B82F6),
    verifiedInk: Color(0xFF22D3EE),
    onVerified: Color(0xFF09090D),
    errorInk: Color(0xFFFF6B81),
    successInk: Color(0xFF34D399),
    warningInk: Color(0xFFFBBF24),
    infoInk: Color(0xFF38BDF8),
    tierRaw: Color(0xFF94A3B8),
    tierSpark: Color(0xFF60A5FA),
    tierFlare: Color(0xFFFF5C7C),
    tierShine: Color(0xFFFACC15),
    tierRadiant: Color(0xFFF472B6),
    tierLuminary: Color(0xFFC084FC),
    tierRawText: Color(0xFFA8B3CF),
    tierSparkText: Color(0xFF60A5FA),
    tierFlareText: Color(0xFFFF5C7C),
    tierShineText: Color(0xFFFBBF24),
    tierRadiantText: Color(0xFFF472B6),
    tierLuminaryText: Color(0xFFC084FC),
    glassBg: Color.fromRGBO(18, 20, 30, 0.70),
    glassBgElevated: Color.fromRGBO(25, 28, 42, 0.84),
    glassBgSubtle: Color.fromRGBO(15, 17, 26, 0.52),
    glassBorder: Color.fromRGBO(255, 255, 255, 0.11),
    glassBorderHover: Color.fromRGBO(255, 255, 255, 0.24),
    glassSpecularTop: Color.fromRGBO(255, 255, 255, 0.16),
    glassShadow: Color.fromRGBO(0, 0, 0, 0.55),
    selectedBg: Color.fromRGBO(37, 99, 235, 0.22),
    selectedSolid: Color(0xFF2563EB),
    selectedBorder: Color.fromRGBO(96, 165, 250, 0.55),
    unselectedBg: Color.fromRGBO(18, 20, 30, 0.45),
    unselectedBorder: Color.fromRGBO(255, 255, 255, 0.10),
    scrim: Color.fromRGBO(0, 0, 0, 0.60),
  );

  @override
  SkilientColors copyWith({
    Brightness? brightness,
    Color? surface,
    Color? surfaceHi,
    Color? surfaceLo,
    Color? surfaceSunk,
    Color? paper,
    Color? hairline,
    Color? hairlineStrong,
    Color? ink,
    Color? inkHover,
    Color? onInk,
    Color? muted,
    Color? faint,
    Color? signal,
    Color? signalHover,
    Color? signalPressed,
    Color? signalWash,
    Color? signalInk,
    Color? accentFill,
    Color? accentHover,
    Color? synergy,
    Color? verifiedInk,
    Color? onVerified,
    Color? errorInk,
    Color? successInk,
    Color? warningInk,
    Color? infoInk,
    Color? tierRaw,
    Color? tierSpark,
    Color? tierFlare,
    Color? tierShine,
    Color? tierRadiant,
    Color? tierLuminary,
    Color? tierRawText,
    Color? tierSparkText,
    Color? tierFlareText,
    Color? tierShineText,
    Color? tierRadiantText,
    Color? tierLuminaryText,
    Color? glassBg,
    Color? glassBgElevated,
    Color? glassBgSubtle,
    Color? glassBorder,
    Color? glassBorderHover,
    Color? glassSpecularTop,
    Color? glassShadow,
    Color? selectedBg,
    Color? selectedSolid,
    Color? selectedBorder,
    Color? unselectedBg,
    Color? unselectedBorder,
    Color? scrim,
  }) {
    return SkilientColors(
      brightness: brightness ?? this.brightness,
      surface: surface ?? this.surface,
      surfaceHi: surfaceHi ?? this.surfaceHi,
      surfaceLo: surfaceLo ?? this.surfaceLo,
      surfaceSunk: surfaceSunk ?? this.surfaceSunk,
      paper: paper ?? this.paper,
      hairline: hairline ?? this.hairline,
      hairlineStrong: hairlineStrong ?? this.hairlineStrong,
      ink: ink ?? this.ink,
      inkHover: inkHover ?? this.inkHover,
      onInk: onInk ?? this.onInk,
      muted: muted ?? this.muted,
      faint: faint ?? this.faint,
      signal: signal ?? this.signal,
      signalHover: signalHover ?? this.signalHover,
      signalPressed: signalPressed ?? this.signalPressed,
      signalWash: signalWash ?? this.signalWash,
      signalInk: signalInk ?? this.signalInk,
      accentFill: accentFill ?? this.accentFill,
      accentHover: accentHover ?? this.accentHover,
      synergy: synergy ?? this.synergy,
      verifiedInk: verifiedInk ?? this.verifiedInk,
      onVerified: onVerified ?? this.onVerified,
      errorInk: errorInk ?? this.errorInk,
      successInk: successInk ?? this.successInk,
      warningInk: warningInk ?? this.warningInk,
      infoInk: infoInk ?? this.infoInk,
      tierRaw: tierRaw ?? this.tierRaw,
      tierSpark: tierSpark ?? this.tierSpark,
      tierFlare: tierFlare ?? this.tierFlare,
      tierShine: tierShine ?? this.tierShine,
      tierRadiant: tierRadiant ?? this.tierRadiant,
      tierLuminary: tierLuminary ?? this.tierLuminary,
      tierRawText: tierRawText ?? this.tierRawText,
      tierSparkText: tierSparkText ?? this.tierSparkText,
      tierFlareText: tierFlareText ?? this.tierFlareText,
      tierShineText: tierShineText ?? this.tierShineText,
      tierRadiantText: tierRadiantText ?? this.tierRadiantText,
      tierLuminaryText: tierLuminaryText ?? this.tierLuminaryText,
      glassBg: glassBg ?? this.glassBg,
      glassBgElevated: glassBgElevated ?? this.glassBgElevated,
      glassBgSubtle: glassBgSubtle ?? this.glassBgSubtle,
      glassBorder: glassBorder ?? this.glassBorder,
      glassBorderHover: glassBorderHover ?? this.glassBorderHover,
      glassSpecularTop: glassSpecularTop ?? this.glassSpecularTop,
      glassShadow: glassShadow ?? this.glassShadow,
      selectedBg: selectedBg ?? this.selectedBg,
      selectedSolid: selectedSolid ?? this.selectedSolid,
      selectedBorder: selectedBorder ?? this.selectedBorder,
      unselectedBg: unselectedBg ?? this.unselectedBg,
      unselectedBorder: unselectedBorder ?? this.unselectedBorder,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  SkilientColors lerp(ThemeExtension<SkilientColors>? other, double t) {
    if (other is! SkilientColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return SkilientColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      surface: l(surface, other.surface),
      surfaceHi: l(surfaceHi, other.surfaceHi),
      surfaceLo: l(surfaceLo, other.surfaceLo),
      surfaceSunk: l(surfaceSunk, other.surfaceSunk),
      paper: l(paper, other.paper),
      hairline: l(hairline, other.hairline),
      hairlineStrong: l(hairlineStrong, other.hairlineStrong),
      ink: l(ink, other.ink),
      inkHover: l(inkHover, other.inkHover),
      onInk: l(onInk, other.onInk),
      muted: l(muted, other.muted),
      faint: l(faint, other.faint),
      signal: l(signal, other.signal),
      signalHover: l(signalHover, other.signalHover),
      signalPressed: l(signalPressed, other.signalPressed),
      signalWash: l(signalWash, other.signalWash),
      signalInk: l(signalInk, other.signalInk),
      accentFill: l(accentFill, other.accentFill),
      accentHover: l(accentHover, other.accentHover),
      synergy: l(synergy, other.synergy),
      verifiedInk: l(verifiedInk, other.verifiedInk),
      onVerified: l(onVerified, other.onVerified),
      errorInk: l(errorInk, other.errorInk),
      successInk: l(successInk, other.successInk),
      warningInk: l(warningInk, other.warningInk),
      infoInk: l(infoInk, other.infoInk),
      tierRaw: l(tierRaw, other.tierRaw),
      tierSpark: l(tierSpark, other.tierSpark),
      tierFlare: l(tierFlare, other.tierFlare),
      tierShine: l(tierShine, other.tierShine),
      tierRadiant: l(tierRadiant, other.tierRadiant),
      tierLuminary: l(tierLuminary, other.tierLuminary),
      tierRawText: l(tierRawText, other.tierRawText),
      tierSparkText: l(tierSparkText, other.tierSparkText),
      tierFlareText: l(tierFlareText, other.tierFlareText),
      tierShineText: l(tierShineText, other.tierShineText),
      tierRadiantText: l(tierRadiantText, other.tierRadiantText),
      tierLuminaryText: l(tierLuminaryText, other.tierLuminaryText),
      glassBg: l(glassBg, other.glassBg),
      glassBgElevated: l(glassBgElevated, other.glassBgElevated),
      glassBgSubtle: l(glassBgSubtle, other.glassBgSubtle),
      glassBorder: l(glassBorder, other.glassBorder),
      glassBorderHover: l(glassBorderHover, other.glassBorderHover),
      glassSpecularTop: l(glassSpecularTop, other.glassSpecularTop),
      glassShadow: l(glassShadow, other.glassShadow),
      selectedBg: l(selectedBg, other.selectedBg),
      selectedSolid: l(selectedSolid, other.selectedSolid),
      selectedBorder: l(selectedBorder, other.selectedBorder),
      unselectedBg: l(unselectedBg, other.unselectedBg),
      unselectedBorder: l(unselectedBorder, other.unselectedBorder),
      scrim: l(scrim, other.scrim),
    );
  }
}
