import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'skilient_tokens.dart';
import 'skilient_typography.dart';

export 'skilient_icons.dart';
export 'skilient_tokens.dart';
export 'skilient_typography.dart';

abstract final class SkilientTheme {
  static ThemeData light() => _build(SkilientColors.light);
  static ThemeData dark() => _build(SkilientColors.dark);

  static ThemeData _build(SkilientColors colors) {
    final isDark = colors.isDark;
    final textTheme = SkilientTypography.buildTextTheme(colors.ink, colors.muted);
    final colorScheme = ColorScheme(
      brightness: colors.brightness,
      primary: colors.accentFill,
      onPrimary: Colors.white,
      primaryContainer: colors.selectedBg,
      onPrimaryContainer: colors.ink,
      secondary: colors.signal,
      onSecondary: Colors.white,
      secondaryContainer: colors.signalWash,
      onSecondaryContainer: colors.signalInk,
      tertiary: colors.verifiedInk,
      onTertiary: colors.onVerified,
      error: colors.errorInk,
      onError: Colors.white,
      surface: colors.surface,
      onSurface: colors.ink,
      surfaceContainerLowest: colors.surfaceLo,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surfaceHi,
      surfaceContainerHigh: colors.surfaceSunk,
      surfaceContainerHighest: colors.paper,
      onSurfaceVariant: colors.muted,
      outline: colors.hairline,
      outlineVariant: colors.glassBorder,
      shadow: colors.glassShadow,
      scrim: colors.scrim,
      inverseSurface: colors.ink,
      onInverseSurface: colors.onInk,
      inversePrimary: colors.synergy,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.surface,
      textTheme: textTheme,
      dividerColor: colors.hairline,
      splashFactory: InkSparkle.splashFactory,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: colors.glassBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: SkilientRadii.cardBorder,
          side: BorderSide(color: colors.glassBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceSunk,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.faint),
        labelStyle: textTheme.bodyMedium?.copyWith(color: colors.muted),
        border: OutlineInputBorder(
          borderRadius: SkilientRadii.wellBorder,
          borderSide: BorderSide(color: colors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SkilientRadii.wellBorder,
          borderSide: BorderSide(color: colors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SkilientRadii.wellBorder,
          borderSide: BorderSide(color: colors.synergy, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: SkilientRadii.wellBorder,
          borderSide: BorderSide(color: colors.errorInk),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: SkilientRadii.wellBorder,
          borderSide: BorderSide(color: colors.errorInk, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.accentFill,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.ink,
          side: BorderSide(color: colors.hairlineStrong),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.accentFill,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.unselectedBg,
        selectedColor: colors.selectedSolid,
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: Colors.white),
        side: BorderSide(color: colors.unselectedBorder),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceHi,
        modalBackgroundColor: colors.surfaceHi,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SkilientRadii.card),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceHi,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SkilientRadii.cardBorder,
          side: BorderSide(color: colors.glassBorder),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: colors.onInk),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: SkilientRadii.wellBorder),
      ),
      dividerTheme: DividerThemeData(
        color: colors.hairline,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

extension SkilientThemeContext on BuildContext {
  SkilientColors get skl =>
      Theme.of(this).extension<SkilientColors>() ?? SkilientColors.light;

  TextTheme get sklText => Theme.of(this).textTheme;
}
