import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Intentional 3-tier Material Design 3 corner-radius hierarchy for Wishy.
abstract final class WishyShapes {
  /// Tier 1: Floating chrome, switches, chips, coin badges, meters.
  static const double pill = 999.0;

  /// Tier 2A: Featured containers (budget hero card) & tactile FAB.
  static const double hero = 14.0;

  /// Tier 2B: All main-screen content cards, wish rows, timeline events.
  static const double card = 10.0;

  /// Tier 3: Concentric nested icon tiles & compact tonal buttons.
  static const double tile = 8.0;

  /// Modal sheets.
  static const double sheet = 20.0;
}

/// Wishy tactile & tonal theme extension carrying overhead-light depth tokens.
@immutable
class WishyTokens extends ThemeExtension<WishyTokens> {
  const WishyTokens({
    required this.canvasBg,
    required this.cardBg,
    required this.cardBorder,
    required this.cardLip,
    required this.cardHighlightLip,
    required this.cardDropShadow,
    required this.heroTop,
    required this.heroBottom,
    required this.heroLip,
    required this.heroGlow,
    required this.mintContainer,
    required this.onMintContainer,
    required this.mintLip,
    required this.peachContainer,
    required this.onPeachContainer,
    required this.violetContainer,
    required this.onVioletContainer,
    required this.chipBg,
    required this.chipLip,
    required this.dockShellTop,
    required this.dockShellBottom,
    required this.dockShellLip,
    required this.dockBorder,
    required this.trackBg,
    required this.trackInnerShadow,
    required this.trackDivider,
    required this.switchTop,
    required this.switchMid,
    required this.switchBottom,
    required this.switchLip,
    required this.switchGlow,
    required this.fabTop,
    required this.fabBottom,
    required this.fabLip,
    required this.fabGlow,
    required this.fabInk,
    required this.topSpecular,
    required this.isDark,
  });

  final Color canvasBg;
  final Color cardBg;
  final Color cardBorder;
  final Color cardLip;
  final Color cardHighlightLip;
  final Color cardDropShadow;
  final Color heroTop;
  final Color heroBottom;
  final Color heroLip;
  final Color heroGlow;
  final Color mintContainer;
  final Color onMintContainer;
  final Color mintLip;
  final Color peachContainer;
  final Color onPeachContainer;
  final Color violetContainer;
  final Color onVioletContainer;
  final Color chipBg;
  final Color chipLip;
  final Color dockShellTop;
  final Color dockShellBottom;
  final Color dockShellLip;
  final Color dockBorder;
  final Color trackBg;
  final Color trackInnerShadow;
  final Color trackDivider;
  final Color switchTop;
  final Color switchMid;
  final Color switchBottom;
  final Color switchLip;
  final Color switchGlow;
  final Color fabTop;
  final Color fabBottom;
  final Color fabLip;
  final Color fabGlow;
  final Color fabInk;
  final Color topSpecular;
  final bool isDark;

  static const light = WishyTokens(
    canvasBg: Color(0xFFF8F6F1),
    cardBg: Color(0xFFFFFFFF),
    cardBorder: Color(0xFFE7E3F0),
    cardLip: Color(0xFFDDD7EA),
    cardHighlightLip: Color(0xFFBDB3F2),
    cardDropShadow: Color(0x1426233A),
    heroTop: Color(0xFF7464E8),
    heroBottom: Color(0xFF6151D4),
    heroLip: Color(0xFF4738B2),
    heroGlow: Color(0x475544C8),
    mintContainer: Color(0xFFCDEEDC),
    onMintContainer: Color(0xFF134A33),
    mintLip: Color(0xFFA2D8BC),
    peachContainer: Color(0xFFFFF0E6),
    onPeachContainer: Color(0xFF6E3314),
    violetContainer: Color(0xFFEEEAFF),
    onVioletContainer: Color(0xFF2D1F8A),
    chipBg: Color(0xFFF3F0F9),
    chipLip: Color(0xFFDBD5EA),
    dockShellTop: Color(0xFFFFFFFF),
    dockShellBottom: Color(0xFFF2EEFA),
    dockShellLip: Color(0xFFD1C9E6),
    dockBorder: Color(0x296555D8),
    trackBg: Color(0xFFE4DEF2),
    trackInnerShadow: Color(0x2B26233A),
    trackDivider: Color(0x1C6555D8),
    switchTop: Color(0xFF7B6BF0),
    switchMid: Color(0xFF6352DA),
    switchBottom: Color(0xFF5443C4),
    switchLip: Color(0xFF3C2D9C),
    switchGlow: Color(0x6B5B4AD4),
    fabTop: Color(0xFFFFB07E),
    fabBottom: Color(0xFFFF8E50),
    fabLip: Color(0xFFCC6128),
    fabGlow: Color(0x66FF8B4D),
    fabInk: Color(0xFF4A200A),
    topSpecular: Color(0xF5FFFFFF),
    isDark: false,
  );

  static const dark = WishyTokens(
    canvasBg: Color(0xFF151320),
    cardBg: Color(0xFF221F33),
    cardBorder: Color(0xFF322E47),
    cardLip: Color(0xFF110F1C),
    cardHighlightLip: Color(0xFF4B3EA8),
    cardDropShadow: Color(0x57000000),
    heroTop: Color(0xFF7B6BF0),
    heroBottom: Color(0xFF5E4ED0),
    heroLip: Color(0xFF382A94),
    heroGlow: Color(0x70000000),
    mintContainer: Color(0xFF1C4A36),
    onMintContainer: Color(0xFFCDEEDC),
    mintLip: Color(0xFF103224),
    peachContainer: Color(0xFF563222),
    onPeachContainer: Color(0xFFFFE3D1),
    violetContainer: Color(0xFF392E7A),
    onVioletContainer: Color(0xFFEAE5FF),
    chipBg: Color(0xFF2A263E),
    chipLip: Color(0xFF110F1C),
    dockShellTop: Color(0xFF2E2A45),
    dockShellBottom: Color(0xFF221F35),
    dockShellLip: Color(0xFF110F1D),
    dockBorder: Color(0x33A99DFF),
    trackBg: Color(0xFF141222),
    trackInnerShadow: Color(0x99000000),
    trackDivider: Color(0x1FA99DFF),
    switchTop: Color(0xFF8A7BF7),
    switchMid: Color(0xFF6E5CE4),
    switchBottom: Color(0xFF5B49CC),
    switchLip: Color(0xFF3C2D9C),
    switchGlow: Color(0x7A6E5CE4),
    fabTop: Color(0xFFFFB486),
    fabBottom: Color(0xFFFF9257),
    fabLip: Color(0xFFB55422),
    fabGlow: Color(0x52FF9B62),
    fabInk: Color(0xFF4A200A),
    topSpecular: Color(0x1EFFFFFF),
    isDark: true,
  );

  @override
  WishyTokens copyWith() => this;

  @override
  WishyTokens lerp(covariant ThemeExtension<WishyTokens>? other, double t) {
    if (other is! WishyTokens) return this;
    return t < 0.5 ? this : other;
  }
}

extension WishyThemeContext on BuildContext {
  WishyTokens get wishy => Theme.of(this).extension<WishyTokens>() ?? WishyTokens.light;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
}

abstract final class WishyTheme {
  static ThemeData light({bool isArabic = false}) =>
      _build(Brightness.light, WishyTokens.light, isArabic: isArabic);
  static ThemeData dark({bool isArabic = false}) =>
      _build(Brightness.dark, WishyTokens.dark, isArabic: isArabic);

  static ThemeData _build(
    Brightness brightness,
    WishyTokens tokens, {
    required bool isArabic,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: isDark ? const Color(0xFFA99DFF) : const Color(0xFF6555D8),
      onPrimary: isDark ? const Color(0xFF1E1359) : const Color(0xFFFFFFFF),
      primaryContainer: tokens.violetContainer,
      onPrimaryContainer: tokens.onVioletContainer,
      secondary: isDark ? const Color(0xFFFFB284) : const Color(0xFFFF9B62),
      onSecondary: const Color(0xFF4A200A),
      secondaryContainer: tokens.peachContainer,
      onSecondaryContainer: tokens.onPeachContainer,
      tertiary: isDark ? const Color(0xFF6DD9A8) : const Color(0xFF2C9E6F),
      onTertiary: const Color(0xFF0A2E1E),
      tertiaryContainer: tokens.mintContainer,
      onTertiaryContainer: tokens.onMintContainer,
      error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      onError: isDark ? const Color(0xFF690005) : const Color(0xFFFFFFFF),
      surface: tokens.canvasBg,
      onSurface: isDark ? const Color(0xFFF4F1FA) : const Color(0xFF26233A),
      onSurfaceVariant: isDark ? const Color(0xFFABA6BF) : const Color(0xFF6D6980),
      outline: isDark ? const Color(0xFF4B4664) : const Color(0xFFCBC5DA),
      outlineVariant: tokens.cardBorder,
      surfaceContainerLowest: tokens.cardBg,
      surfaceContainerLow: isDark ? const Color(0xFF1D1B2B) : const Color(0xFFF3F0F9),
      surfaceContainer: isDark ? const Color(0xFF252236) : const Color(0xFFECE8F5),
      surfaceContainerHigh: isDark ? const Color(0xFF2F2B44) : const Color(0xFFE5DFF3),
    );

    final baseText = (isArabic
            ? GoogleFonts.cairoTextTheme(
                ThemeData(brightness: brightness).textTheme,
              )
            : GoogleFonts.plusJakartaSansTextTheme(
                ThemeData(brightness: brightness).textTheme,
              ))
        .apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    TextStyle displayFont({
      required double fontSize,
      required FontWeight fontWeight,
      required double letterSpacing,
    }) {
      if (isArabic) {
        return GoogleFonts.cairo(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: colorScheme.onSurface,
        );
      }
      return GoogleFonts.bricolageGrotesque(
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        color: colorScheme.onSurface,
      );
    }

    TextStyle bodyFont({
      required double fontSize,
      required FontWeight fontWeight,
      double? letterSpacing,
      required Color color,
    }) {
      if (isArabic) {
        return GoogleFonts.cairo(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
        );
      }
      return GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        color: color,
      );
    }

    final textTheme = baseText.copyWith(
      displaySmall: displayFont(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.9,
      ),
      headlineMedium: displayFont(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      ),
      headlineSmall: displayFont(
        fontSize: 21,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      titleLarge: displayFont(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleMedium: displayFont(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleSmall: bodyFont(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
      bodyMedium: bodyFont(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      bodySmall: bodyFont(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurfaceVariant,
      ),
      labelLarge: bodyFont(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
      labelMedium: bodyFont(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurfaceVariant,
      ),
      labelSmall: bodyFont(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: colorScheme.onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.canvasBg,
      textTheme: textTheme,
      extensions: [tokens],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WishyShapes.card),
          borderSide: BorderSide(color: tokens.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WishyShapes.card),
          borderSide: BorderSide(color: tokens.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WishyShapes.card),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          minimumSize: const Size(48, 48),
          textStyle: isArabic
              ? GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700)
              : GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          minimumSize: const Size(48, 48),
          side: BorderSide(color: tokens.cardBorder),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WishyShapes.card),
        ),
      ),
    );
  }
}
