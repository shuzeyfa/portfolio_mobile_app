import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';

void main() {
  group('PortfolioTheme', () {
    test('dark theme exposes exact globals.css tokens', () {
      final theme = PortfolioTheme.dark();
      final colors = theme.extension<PortfolioColors>();

      expect(theme.brightness, Brightness.dark);
      expect(colors, isNotNull);
      expect(colors!.background, const Color(0xFF0A0A0A));
      expect(colors.foreground, const Color(0xFFFAFAFA));
      expect(colors.card, const Color(0xFF171717));
      expect(colors.border, const Color(0x2EFFFFFF));
      expect(colors.destructive, const Color(0xFFFF6467));
      expect(colors.chart1, const Color(0xFF1447E6));
      expect(colors.chart2, const Color(0xFF00BC7D));
      expect(colors.chart3, const Color(0xFFFE9A00));
      expect(colors.chart4, const Color(0xFFAD46FF));
      expect(colors.chart5, const Color(0xFFFF2056));
      expect(colors.accentBlue, PortfolioPalette.blue400);
      expect(colors.emerald, PortfolioPalette.emerald400);
      expect(colors.heatmapLevels, hasLength(5));
    });

    test('light theme exposes exact globals.css tokens', () {
      final theme = PortfolioTheme.light();
      final colors = theme.extension<PortfolioColors>();

      expect(theme.brightness, Brightness.light);
      expect(colors, isNotNull);
      expect(colors!.background, const Color(0xFFFFFFFF));
      expect(colors.foreground, const Color(0xFF0A0A0A));
      expect(colors.card, const Color(0xFFFFFFFF));
      expect(colors.border, const Color(0xFFCECECE));
      expect(colors.destructive, const Color(0xFFE7000B));
      expect(colors.chart1, const Color(0xFFF54900));
      expect(colors.chart2, const Color(0xFF009689));
      expect(colors.chart3, const Color(0xFF104E64));
      expect(colors.chart4, const Color(0xFFFFB900));
      expect(colors.chart5, const Color(0xFFFE9A00));
      expect(colors.accentBlue, PortfolioPalette.blue600);
      expect(colors.emerald, PortfolioPalette.emerald600);
      expect(colors.heatmapLevels, hasLength(5));
    });

    test('single radius knob drives card, dialog, input, and snackbar shapes', () {
      for (final theme in [PortfolioTheme.dark(), PortfolioTheme.light()]) {
        final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
        final dialogShape = theme.dialogTheme.shape! as RoundedRectangleBorder;
        final inputBorder =
            theme.inputDecorationTheme.border! as OutlineInputBorder;
        final snackBarShape =
            theme.snackBarTheme.shape! as RoundedRectangleBorder;

        expect(cardShape.borderRadius, PortfolioTokens.borderRadius);
        expect(dialogShape.borderRadius, PortfolioTokens.borderRadius);
        expect(inputBorder.borderRadius, PortfolioTokens.borderRadius);
        expect(snackBarShape.borderRadius, PortfolioTokens.borderRadius);
      }
    });

    test('PortfolioColors.lerp interpolates cleanly including heatmap ramp', () {
      const start = PortfolioColors.dark;
      const end = PortfolioColors.light;

      final atStart = start.lerp(end, 0);
      final atEnd = start.lerp(end, 1);
      final midpoint = start.lerp(end, 0.5);

      expect(atStart.background, start.background);
      expect(atEnd.background, end.background);
      expect(midpoint.background, isNot(start.background));
      expect(midpoint.background, isNot(end.background));
      expect(midpoint.heatmapLevels, hasLength(5));
    });

    test('PortfolioColors.copyWith overrides only requested fields', () {
      final updated = PortfolioColors.dark.copyWith(
        accentBlue: PortfolioPalette.cyan500,
      );

      expect(updated.accentBlue, PortfolioPalette.cyan500);
      expect(updated.background, PortfolioColors.dark.background);
      expect(updated, isNot(PortfolioColors.dark));
    });

    test('PortfolioColors equality follows field values', () {
      final copy = PortfolioColors.dark.copyWith();
      final changed = PortfolioColors.dark.copyWith(
        chart5: const Color(0xFF000000),
      );

      expect(copy, PortfolioColors.dark);
      expect(copy.hashCode, PortfolioColors.dark.hashCode);
      expect(changed, isNot(PortfolioColors.dark));
    });
  });

  group('PortfolioTypography & PortfolioMotion', () {
    test('Geist variable font assets are bundled', () async {
      TestWidgetsFlutterBinding.ensureInitialized();

      final sans = await rootBundle.load('assets/fonts/Geist-Variable.ttf');
      final mono = await rootBundle.load('assets/fonts/GeistMono-Variable.ttf');

      expect(sans.lengthInBytes, greaterThan(0));
      expect(mono.lengthInBytes, greaterThan(0));
    });

    test('typography helpers use Geist / Geist Mono and tabular figures', () {
      final eyebrow = PortfolioTypography.eyebrow(PortfolioColors.dark);
      final stat = PortfolioTypography.statValue(PortfolioColors.dark);

      expect(eyebrow.fontFamily, PortfolioTypography.monoFamily);
      expect(eyebrow.color, PortfolioColors.dark.accentBlue);
      expect(stat.fontFamily, PortfolioTypography.sansFamily);
      expect(stat.fontFeatures, PortfolioTypography.tabularFigures);
    });

    test('motion constants expose non-zero durations and positive springs', () {
      expect(PortfolioMotion.heroRiseDuration, const Duration(milliseconds: 600));
      expect(PortfolioMotion.heroRiseOffset, 16);
      expect(PortfolioMotion.heroRiseBlur, 6);
      expect(PortfolioMotion.fadeUpOffset, 24);
      expect(PortfolioMotion.fadeUpBlur, 6);
      expect(PortfolioMotion.cursorBlinkPeriod, const Duration(seconds: 1));
      expect(PortfolioMotion.cursorBlinkFlashesPerPeriod, 2);
      expect(PortfolioMotion.springPanel.stiffness, 420);
      expect(PortfolioMotion.springPress.damping, 30);
    });
  });
}
