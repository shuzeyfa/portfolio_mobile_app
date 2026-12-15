import 'package:material_ui/material_ui.dart';
import 'portfolio_colors.dart';

/// Typography families, weights, tracking, and `TextTheme` builder matching
/// `Geist`, `Geist Mono`, and editorial serif usage in `app/layout.tsx`,
/// `app/globals.css`, and section components.
///
/// Geist and Geist Mono are bundled as variable TTFs in `assets/fonts/` and
/// registered in `pubspec.yaml` (same families as `next/font/google` on the
/// website). Fallbacks only apply if a platform cannot resolve the family.
abstract final class PortfolioTypography {
  static const String sansFamily = 'Geist';
  static const String monoFamily = 'Geist Mono';
  static const String serifFamily = 'Georgia';

  static const List<String> sansFallback = [
    'Inter',
    'Roboto',
    'Arial',
    'sans-serif',
  ];
  static const List<String> monoFallback = [
    'JetBrains Mono',
    'SFMono-Regular',
    'Menlo',
    'Monaco',
    'Consolas',
    'monospace',
  ];
  static const List<String> serifFallback = ['Cambria', 'Times New Roman', 'serif'];

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle mono({
    required Color color,
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w400,
    double? letterSpacing,
    double? height,
    bool tabular = false,
  }) {
    return TextStyle(
      fontFamily: monoFamily,
      fontFamilyFallback: monoFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
      color: color,
      fontFeatures: tabular ? tabularFigures : null,
    );
  }

  static TextStyle eyebrow(PortfolioColors colors) => mono(
    color: colors.accentBlue,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.2, // tracking-widest (0.1em @ 12px)
  );

  static TextStyle dividerLabel(PortfolioColors colors) => mono(
    color: colors.mutedForeground,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 2.2, // tracking-[0.2em] @ 11px
  );

  static TextStyle tag(PortfolioColors colors, {double fontSize = 12}) => mono(
    color: colors.mutedForeground,
    fontSize: fontSize,
    fontWeight: FontWeight.w400,
  );

  static TextStyle statValue(PortfolioColors colors, {double fontSize = 24}) =>
      TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: colors.foreground,
        fontFeatures: tabularFigures,
      );

  static TextStyle serifItalic(PortfolioColors colors, {double fontSize = 16}) =>
      TextStyle(
        fontFamily: serifFamily,
        fontFamilyFallback: serifFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        color: colors.mutedForeground,
      );

  static TextTheme buildTextTheme(PortfolioColors colors) {
    final fg = colors.foreground;
    final muted = colors.mutedForeground;
    return TextTheme(
      // Hero H1 (text-5xl / text-6xl)
      displayLarge: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 60,
        height: 1.0,
        fontWeight: FontWeight.w500,
        letterSpacing: -3.0, // tracking-tighter (-0.05em)
        color: fg,
      ),
      displayMedium: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 48,
        height: 1.0,
        fontWeight: FontWeight.w500,
        letterSpacing: -2.4,
        color: fg,
      ),
      // Section H2 (text-3xl / text-4xl)
      headlineLarge: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 36,
        height: 40 / 36,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.9, // tracking-tight (-0.025em)
        color: fg,
      ),
      headlineMedium: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 30,
        height: 36 / 30,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.75,
        color: fg,
      ),
      // Featured project title (text-2xl)
      headlineSmall: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.6,
        color: fg,
      ),
      // Card / Form heading (text-xl / text-lg)
      titleLarge: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        color: fg,
      ),
      titleMedium: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
        color: fg,
      ),
      titleSmall: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: fg,
      ),
      // Body copy (text-lg / text-base / text-sm)
      bodyLarge: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 16,
        height: 1.625, // leading-relaxed
        fontWeight: FontWeight.w400,
        color: muted,
      ),
      bodyMedium: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 14,
        height: 1.625,
        fontWeight: FontWeight.w400,
        color: muted,
      ),
      bodySmall: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 12,
        height: 1.375, // leading-snug
        fontWeight: FontWeight.w400,
        color: muted,
      ),
      // Labels / buttons / chips
      labelLarge: TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: sansFallback,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: fg,
      ),
      labelMedium: TextStyle(
        fontFamily: monoFamily,
        fontFamilyFallback: monoFallback,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        color: fg,
      ),
      labelSmall: TextStyle(
        fontFamily: monoFamily,
        fontFamilyFallback: monoFallback,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w400,
        color: muted,
      ),
    );
  }
}
