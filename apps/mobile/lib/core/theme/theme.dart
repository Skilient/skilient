import 'package:flutter/material.dart';
import 'package:skilient/core/theme/tokens.g.dart';

const _ui = 'SpaceGrotesk';

/// The web's type scale (apps/web/app/globals.css). Space Grotesk is for the interface, Spectral for the moments that
/// carry belief (the welcome pages, a tier, the Record), JetBrains Mono for proof (dates, ids, counts).
class SkText {
  SkText(SkTokens t)
    : display = TextStyle(fontFamily: 'Spectral', fontSize: 40, height: 1.08, letterSpacing: -0.8, fontWeight: FontWeight.w500, color: t.textPrimary),
      belief = TextStyle(fontFamily: 'Spectral', fontSize: 26, height: 1.2, letterSpacing: -0.3, fontWeight: FontWeight.w500, color: t.textPrimary),
      h1 = TextStyle(fontFamily: _ui, fontSize: 30, height: 1.12, letterSpacing: -0.75, fontWeight: FontWeight.w600, color: t.textPrimary),
      h2 = TextStyle(fontFamily: _ui, fontSize: 24, height: 1.15, letterSpacing: -0.5, fontWeight: FontWeight.w600, color: t.textPrimary),
      h3 = TextStyle(fontFamily: _ui, fontSize: 20, height: 1.25, letterSpacing: -0.2, fontWeight: FontWeight.w600, color: t.textPrimary),
      h4 = TextStyle(fontFamily: _ui, fontSize: 17, height: 1.3, fontWeight: FontWeight.w600, color: t.textPrimary),
      body = TextStyle(fontFamily: _ui, fontSize: 16, height: 1.5, color: t.textPrimary),
      bodySm = TextStyle(fontFamily: _ui, fontSize: 14, height: 1.5, color: t.textSecondary),
      label = TextStyle(fontFamily: _ui, fontSize: 13, height: 1.4, fontWeight: FontWeight.w600, color: t.textPrimary),
      caption = TextStyle(fontFamily: _ui, fontSize: 13, height: 1.45, fontWeight: FontWeight.w500, color: t.textSecondary),
      mono = TextStyle(fontFamily: 'JetBrainsMono', fontSize: 12, height: 1.5, letterSpacing: 0.2, color: t.textSecondary, fontFeatures: const [FontFeature.tabularFigures()]);

  final TextStyle display, belief, h1, h2, h3, h4, body, bodySm, label, caption, mono;
}

class SkTheme extends ThemeExtension<SkTheme> {
  SkTheme(this.tokens) : text = SkText(tokens);

  final SkTokens tokens;
  final SkText text;

  @override
  SkTheme copyWith() => this;

  @override
  SkTheme lerp(SkTheme? other, double t) => t < 0.5 || other == null ? this : other;
}

/// `context.sk` for colours, `context.skText` for type.
extension SkThemeContext on BuildContext {
  SkTheme get _theme => Theme.of(this).extension<SkTheme>()!;
  SkTokens get sk => _theme.tokens;
  SkText get skText => _theme.text;

  /// True when the person asked the phone for less motion: show the end state at once.
  bool get reducedMotion => MediaQuery.disableAnimationsOf(this);
}

ThemeData skTheme(Brightness brightness) {
  final t = brightness == Brightness.light ? SkTokens.lightTheme : SkTokens.darkTheme;
  final sk = SkTheme(t);
  final scheme = ColorScheme.fromSeed(seedColor: t.accentFill, brightness: brightness).copyWith(
    primary: t.accentFill,
    onPrimary: t.textOnPrimary,
    surface: t.bgPage,
    onSurface: t.textPrimary,
    onSurfaceVariant: t.textSecondary,
    outline: t.borderStrong,
    outlineVariant: t.borderDefault,
    error: t.error,
    surfaceContainerLowest: t.bgPage,
    surfaceContainerLow: t.bgElevated,
    surfaceContainer: t.bgElevated,
    surfaceContainerHigh: t.bgElevated,
    surfaceContainerHighest: t.bgSubtle,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.bgPage,
    fontFamily: _ui,
    splashFactory: InkSparkle.splashFactory,
    extensions: [sk],
    textTheme: TextTheme(bodyMedium: sk.text.body, bodyLarge: sk.text.body, bodySmall: sk.text.bodySm, titleLarge: sk.text.h3, labelLarge: sk.text.label),
    appBarTheme: AppBarTheme(backgroundColor: t.bgPage, foregroundColor: t.textPrimary, surfaceTintColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0, titleTextStyle: sk.text.h3),
    iconTheme: IconThemeData(size: 24, color: t.textPrimary),
    // The accent as text: `accentFill` is a ground for white, and too dark to read on the dark theme's surfaces.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: t.infoInk, minimumSize: const Size(48, 48), textStyle: sk.text.label.copyWith(fontSize: 15)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: t.infoInk, linearTrackColor: t.bgSubtle),
    tabBarTheme: TabBarThemeData(
      labelColor: t.textPrimary,
      unselectedLabelColor: t.textSecondary,
      labelStyle: sk.text.label.copyWith(fontSize: 15),
      unselectedLabelStyle: sk.text.label.copyWith(fontSize: 15),
      indicatorColor: t.infoInk,
      dividerColor: t.borderDefault,
    ),
    listTileTheme: ListTileThemeData(iconColor: t.textSecondary, textColor: t.textPrimary, titleTextStyle: sk.text.body, subtitleTextStyle: sk.text.bodySm),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? t.selectedText : (s.contains(WidgetState.disabled) ? t.textDisabled : t.textSecondary)),
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (!s.contains(WidgetState.selected)) return t.bgSubtle;
        return s.contains(WidgetState.disabled) ? t.textDisabled : t.selectedSolid;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.transparent : (s.contains(WidgetState.disabled) ? t.borderDefault : t.textSecondary)),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? t.selectedSolid : Colors.transparent),
      checkColor: WidgetStatePropertyAll(t.selectedText),
      side: BorderSide(color: t.textSecondary, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SkRadii.sm)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: t.bgElevated,
      surfaceTintColor: Colors.transparent,
      textStyle: sk.text.body,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SkRadii.md), side: BorderSide(color: t.cardBorder)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: t.ink, borderRadius: BorderRadius.circular(SkRadii.sm)),
      textStyle: sk.text.caption.copyWith(color: t.onInk),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: _PageMotion()}),
    dividerTheme: DividerThemeData(color: t.borderDefault, thickness: 1, space: 1),
    textSelectionTheme: TextSelectionThemeData(cursorColor: t.accentFill, selectionColor: t.selectedBg, selectionHandleColor: t.accentFill),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.bgElevated,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(SkRadii.xl))),
      showDragHandle: true,
    ),
    dialogTheme: DialogThemeData(backgroundColor: t.bgElevated, surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SkRadii.xl))),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: t.ink,
      contentTextStyle: sk.text.bodySm.copyWith(color: t.onInk),
      actionTextColor: t.onInk,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SkRadii.md)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.bgElevated,
      surfaceTintColor: Colors.transparent,
      indicatorColor: t.selectedBg,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => sk.text.caption.copyWith(fontSize: 12, color: s.contains(WidgetState.selected) ? t.textPrimary : t.textSecondary)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 24, color: s.contains(WidgetState.selected) ? t.infoInk : t.textSecondary)),
    ),
  );
}

/// Android's own page motion, or none for someone who asked the phone for less.
class _PageMotion extends PageTransitionsBuilder {
  const _PageMotion();

  static const _system = PredictiveBackPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _system.transitionDuration;
  @override
  Duration get reverseTransitionDuration => _system.reverseTransitionDuration;
  @override
  DelegatedTransitionBuilder? get delegatedTransition => _system.delegatedTransition;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      context.reducedMotion ? child : _system.buildTransitions(route, context, animation, secondaryAnimation, child);
}
