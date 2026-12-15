import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Shared non-semantic brand, chart, and atmospheric color constants ported
/// verbatim from `app/globals.css`, `competitveprogramming.tsx`,
/// `analytics-dashboard.tsx`, and `radiant-lines.tsx`.
abstract final class PortfolioPalette {
  static const Color fromBlue = Color(0xFF2563EB); // --color-FromBlue
  static const Color viaBlue = Color(0xFF3B82F6); // --color-ViaBlue
  static const Color toBlue = Color(0xFF60A5FA); // --color-ToBlue

  static const Color blue200 = Color(0xFFBEDBFF);
  static const Color blue300 = Color(0xFF90C5FF);
  static const Color blue400 = Color(0xFF54A2FF);
  static const Color blue500 = Color(0xFF3080FF);
  static const Color blue600 = Color(0xFF155DFC);
  static const Color blue700 = Color(0xFF1447E6);
  static const Color blue900 = Color(0xFF1C398E);

  static const Color emerald400 = Color(0xFF00D294);
  static const Color emerald500 = Color(0xFF00BB7F);
  static const Color emerald600 = Color(0xFF009767);

  static const Color cyan500 = Color(0xFF06B6D4);

  static const Color red400 = Color(0xFFFF6568);
  static const Color red600 = Color(0xFFE40014);

  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray900 = Color(0xFF101828);

  /// Competitive Programming chart series colors.
  static const Color codeforcesBar = fromBlue; // #2563EB
  static const Color leetCodeBar = toBlue; // #60A5FA

  /// Analytics area chart series colors.
  static const Color visitorsSeries = viaBlue; // #3B82F6
  static const Color pageViewsSeries = cyan500; // #06B6D4

  /// Ambient center haze behind `RadiantLines`.
  static const Color ambientGlowCenter = Color.fromRGBO(96, 165, 250, 0.07);
  static const Color ambientGlowMid = Color.fromRGBO(99, 102, 241, 0.035);

  /// `DEFAULT_COLORS` from `components/ui/radiant-lines.tsx`.
  static const List<Color> radiantLinesColors = [
    Color.fromRGBO(59, 130, 246, 0.75),
    Color.fromRGBO(45, 212, 191, 0.70),
    Color.fromRGBO(129, 140, 248, 0.70),
    Color.fromRGBO(168, 85, 247, 0.65),
    Color.fromRGBO(251, 146, 60, 0.50),
    Color.fromRGBO(251, 191, 36, 0.45),
    Color.fromRGBO(226, 232, 240, 0.75),
    Color.fromRGBO(148, 163, 184, 0.60),
  ];
}

/// Theme-aware semantic design tokens matching `:root` and `.dark` in
/// `app/globals.css`. Access via `Theme.of(context).extension<PortfolioColors>()`
/// or `context.portfolioColors`.
@immutable
class PortfolioColors extends ThemeExtension<PortfolioColors> {
  const PortfolioColors({
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.destructive,
    required this.border,
    required this.borderHover,
    required this.input,
    required this.ring,
    required this.accentBlue,
    required this.accentBlueHover,
    required this.emerald,
    required this.trendNegative,
    required this.chart1,
    required this.chart2,
    required this.chart3,
    required this.chart4,
    required this.chart5,
    required this.sidebar,
    required this.sidebarForeground,
    required this.sidebarPrimary,
    required this.sidebarPrimaryForeground,
    required this.sidebarAccent,
    required this.sidebarAccentForeground,
    required this.sidebarBorder,
    required this.sidebarRing,
    required this.heatmapLevels,
  });

  final Color background;
  final Color foreground;
  final Color card;
  final Color cardForeground;
  final Color popover;
  final Color popoverForeground;
  final Color primary;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color muted;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color destructive;
  final Color border;

  /// `hover:border-foreground/40` — shared dashed-card hover border tone.
  final Color borderHover;
  final Color input;
  final Color ring;

  /// Primary interactive blue (`text-blue-600 dark:text-blue-400`).
  final Color accentBlue;

  /// Corner-bracket hover blue (`border-blue-500 dark:border-blue-400`).
  final Color accentBlueHover;

  /// Status & positive trend accent (`emerald-600 dark:emerald-400`).
  final Color emerald;

  /// Negative trend accent (`red-600 dark:red-400`).
  final Color trendNegative;

  final Color chart1;
  final Color chart2;
  final Color chart3;
  final Color chart4;
  final Color chart5;

  final Color sidebar;
  final Color sidebarForeground;
  final Color sidebarPrimary;
  final Color sidebarPrimaryForeground;
  final Color sidebarAccent;
  final Color sidebarAccentForeground;
  final Color sidebarBorder;
  final Color sidebarRing;

  /// 5-step activity intensity ramp (0..4) matching `components/sections/heatmap.tsx`.
  final List<Color> heatmapLevels;

  /// Default dark theme tokens (sRGB equivalents of `.dark` oklch values in `globals.css`).
  static const PortfolioColors dark = PortfolioColors(
    background: Color(0xFF0A0A0A),
    foreground: Color(0xFFFAFAFA),
    card: Color(0xFF171717),
    cardForeground: Color(0xFFFAFAFA),
    popover: Color(0xFF171717),
    popoverForeground: Color(0xFFFAFAFA),
    primary: Color(0xFFE5E5E5),
    primaryForeground: Color(0xFF171717),
    secondary: Color(0xFF262626),
    secondaryForeground: Color(0xFFFAFAFA),
    muted: Color(0xFF262626),
    mutedForeground: Color(0xFFA1A1A1),
    accent: Color(0xFF262626),
    accentForeground: Color(0xFFFAFAFA),
    destructive: Color(0xFFFF6467),
    border: Color(0x2EFFFFFF), // #FFFFFF2E (~18% white)
    borderHover: Color(0x66FAFAFA), // foreground @ 40%
    input: Color(0x26FFFFFF), // #FFFFFF26 (~15% white)
    ring: Color(0xFF737373),
    accentBlue: PortfolioPalette.blue400,
    accentBlueHover: PortfolioPalette.blue400,
    emerald: PortfolioPalette.emerald400,
    trendNegative: PortfolioPalette.red400,
    chart1: Color(0xFF1447E6),
    chart2: Color(0xFF00BC7D),
    chart3: Color(0xFFFE9A00),
    chart4: Color(0xFFAD46FF),
    chart5: Color(0xFFFF2056),
    sidebar: Color(0xFF171717),
    sidebarForeground: Color(0xFFFAFAFA),
    sidebarPrimary: Color(0xFF1447E6),
    sidebarPrimaryForeground: Color(0xFFFAFAFA),
    sidebarAccent: Color(0xFF262626),
    sidebarAccentForeground: Color(0xFFFAFAFA),
    sidebarBorder: Color(0x1AFFFFFF), // #FFFFFF1A (~10% white)
    sidebarRing: Color(0xFF737373),
    heatmapLevels: [
      Color(0xFF262626), // muted
      PortfolioPalette.blue900,
      PortfolioPalette.blue700,
      PortfolioPalette.blue600,
      PortfolioPalette.blue400,
    ],
  );

  /// Light theme tokens (sRGB equivalents of `:root` oklch values in `globals.css`).
  static const PortfolioColors light = PortfolioColors(
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF0A0A0A),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF0A0A0A),
    popover: Color(0xFFFFFFFF),
    popoverForeground: Color(0xFF0A0A0A),
    primary: Color(0xFF171717),
    primaryForeground: Color(0xFFFAFAFA),
    secondary: Color(0xFFF5F5F5),
    secondaryForeground: Color(0xFF171717),
    muted: Color(0xFFF5F5F5),
    mutedForeground: Color(0xFF737373),
    accent: Color(0xFFF5F5F5),
    accentForeground: Color(0xFF171717),
    destructive: Color(0xFFE7000B),
    border: Color(0xFFCECECE),
    borderHover: Color(0x660A0A0A), // foreground @ 40%
    input: Color(0xFFE5E5E5),
    ring: Color(0xFFA1A1A1),
    accentBlue: PortfolioPalette.blue600,
    accentBlueHover: PortfolioPalette.blue500,
    emerald: PortfolioPalette.emerald600,
    trendNegative: PortfolioPalette.red600,
    chart1: Color(0xFFF54900),
    chart2: Color(0xFF009689),
    chart3: Color(0xFF104E64),
    chart4: Color(0xFFFFB900),
    chart5: Color(0xFFFE9A00),
    sidebar: Color(0xFFFAFAFA),
    sidebarForeground: Color(0xFF0A0A0A),
    sidebarPrimary: Color(0xFF171717),
    sidebarPrimaryForeground: Color(0xFFFAFAFA),
    sidebarAccent: Color(0xFFF5F5F5),
    sidebarAccentForeground: Color(0xFF171717),
    sidebarBorder: Color(0xFFE5E5E5),
    sidebarRing: Color(0xFFA1A1A1),
    heatmapLevels: [
      Color(0xFFF5F5F5), // muted
      PortfolioPalette.blue200,
      PortfolioPalette.blue300,
      PortfolioPalette.blue400,
      PortfolioPalette.blue600,
    ],
  );

  @override
  PortfolioColors copyWith({
    Color? background,
    Color? foreground,
    Color? card,
    Color? cardForeground,
    Color? popover,
    Color? popoverForeground,
    Color? primary,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? muted,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? destructive,
    Color? border,
    Color? borderHover,
    Color? input,
    Color? ring,
    Color? accentBlue,
    Color? accentBlueHover,
    Color? emerald,
    Color? trendNegative,
    Color? chart1,
    Color? chart2,
    Color? chart3,
    Color? chart4,
    Color? chart5,
    Color? sidebar,
    Color? sidebarForeground,
    Color? sidebarPrimary,
    Color? sidebarPrimaryForeground,
    Color? sidebarAccent,
    Color? sidebarAccentForeground,
    Color? sidebarBorder,
    Color? sidebarRing,
    List<Color>? heatmapLevels,
  }) {
    return PortfolioColors(
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      card: card ?? this.card,
      cardForeground: cardForeground ?? this.cardForeground,
      popover: popover ?? this.popover,
      popoverForeground: popoverForeground ?? this.popoverForeground,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      destructive: destructive ?? this.destructive,
      border: border ?? this.border,
      borderHover: borderHover ?? this.borderHover,
      input: input ?? this.input,
      ring: ring ?? this.ring,
      accentBlue: accentBlue ?? this.accentBlue,
      accentBlueHover: accentBlueHover ?? this.accentBlueHover,
      emerald: emerald ?? this.emerald,
      trendNegative: trendNegative ?? this.trendNegative,
      chart1: chart1 ?? this.chart1,
      chart2: chart2 ?? this.chart2,
      chart3: chart3 ?? this.chart3,
      chart4: chart4 ?? this.chart4,
      chart5: chart5 ?? this.chart5,
      sidebar: sidebar ?? this.sidebar,
      sidebarForeground: sidebarForeground ?? this.sidebarForeground,
      sidebarPrimary: sidebarPrimary ?? this.sidebarPrimary,
      sidebarPrimaryForeground:
          sidebarPrimaryForeground ?? this.sidebarPrimaryForeground,
      sidebarAccent: sidebarAccent ?? this.sidebarAccent,
      sidebarAccentForeground:
          sidebarAccentForeground ?? this.sidebarAccentForeground,
      sidebarBorder: sidebarBorder ?? this.sidebarBorder,
      sidebarRing: sidebarRing ?? this.sidebarRing,
      heatmapLevels: heatmapLevels ?? this.heatmapLevels,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PortfolioColors &&
        background == other.background &&
        foreground == other.foreground &&
        card == other.card &&
        cardForeground == other.cardForeground &&
        popover == other.popover &&
        popoverForeground == other.popoverForeground &&
        primary == other.primary &&
        primaryForeground == other.primaryForeground &&
        secondary == other.secondary &&
        secondaryForeground == other.secondaryForeground &&
        muted == other.muted &&
        mutedForeground == other.mutedForeground &&
        accent == other.accent &&
        accentForeground == other.accentForeground &&
        destructive == other.destructive &&
        border == other.border &&
        borderHover == other.borderHover &&
        input == other.input &&
        ring == other.ring &&
        accentBlue == other.accentBlue &&
        accentBlueHover == other.accentBlueHover &&
        emerald == other.emerald &&
        trendNegative == other.trendNegative &&
        chart1 == other.chart1 &&
        chart2 == other.chart2 &&
        chart3 == other.chart3 &&
        chart4 == other.chart4 &&
        chart5 == other.chart5 &&
        sidebar == other.sidebar &&
        sidebarForeground == other.sidebarForeground &&
        sidebarPrimary == other.sidebarPrimary &&
        sidebarPrimaryForeground == other.sidebarPrimaryForeground &&
        sidebarAccent == other.sidebarAccent &&
        sidebarAccentForeground == other.sidebarAccentForeground &&
        sidebarBorder == other.sidebarBorder &&
        sidebarRing == other.sidebarRing &&
        listEquals(heatmapLevels, other.heatmapLevels);
  }

  @override
  int get hashCode => Object.hash(
    Object.hash(
      background,
      foreground,
      card,
      cardForeground,
      popover,
      popoverForeground,
      primary,
      primaryForeground,
      secondary,
      secondaryForeground,
      muted,
      mutedForeground,
      accent,
      accentForeground,
      destructive,
      border,
      borderHover,
      input,
      ring,
      accentBlue,
    ),
    Object.hash(
      accentBlueHover,
      emerald,
      trendNegative,
      chart1,
      chart2,
      chart3,
      chart4,
      chart5,
      sidebar,
      sidebarForeground,
      sidebarPrimary,
      sidebarPrimaryForeground,
      sidebarAccent,
      sidebarAccentForeground,
      sidebarBorder,
      sidebarRing,
      Object.hashAll(heatmapLevels),
    ),
  );

  @override
  PortfolioColors lerp(covariant ThemeExtension<PortfolioColors>? other, double t) {
    if (other is! PortfolioColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return PortfolioColors(
      background: mix(background, other.background),
      foreground: mix(foreground, other.foreground),
      card: mix(card, other.card),
      cardForeground: mix(cardForeground, other.cardForeground),
      popover: mix(popover, other.popover),
      popoverForeground: mix(popoverForeground, other.popoverForeground),
      primary: mix(primary, other.primary),
      primaryForeground: mix(primaryForeground, other.primaryForeground),
      secondary: mix(secondary, other.secondary),
      secondaryForeground: mix(secondaryForeground, other.secondaryForeground),
      muted: mix(muted, other.muted),
      mutedForeground: mix(mutedForeground, other.mutedForeground),
      accent: mix(accent, other.accent),
      accentForeground: mix(accentForeground, other.accentForeground),
      destructive: mix(destructive, other.destructive),
      border: mix(border, other.border),
      borderHover: mix(borderHover, other.borderHover),
      input: mix(input, other.input),
      ring: mix(ring, other.ring),
      accentBlue: mix(accentBlue, other.accentBlue),
      accentBlueHover: mix(accentBlueHover, other.accentBlueHover),
      emerald: mix(emerald, other.emerald),
      trendNegative: mix(trendNegative, other.trendNegative),
      chart1: mix(chart1, other.chart1),
      chart2: mix(chart2, other.chart2),
      chart3: mix(chart3, other.chart3),
      chart4: mix(chart4, other.chart4),
      chart5: mix(chart5, other.chart5),
      sidebar: mix(sidebar, other.sidebar),
      sidebarForeground: mix(sidebarForeground, other.sidebarForeground),
      sidebarPrimary: mix(sidebarPrimary, other.sidebarPrimary),
      sidebarPrimaryForeground:
          mix(sidebarPrimaryForeground, other.sidebarPrimaryForeground),
      sidebarAccent: mix(sidebarAccent, other.sidebarAccent),
      sidebarAccentForeground:
          mix(sidebarAccentForeground, other.sidebarAccentForeground),
      sidebarBorder: mix(sidebarBorder, other.sidebarBorder),
      sidebarRing: mix(sidebarRing, other.sidebarRing),
      heatmapLevels: List<Color>.generate(
        heatmapLevels.length,
        (i) => mix(heatmapLevels[i], other.heatmapLevels[i]),
      ),
    );
  }
}

extension PortfolioColorsContext on BuildContext {
  PortfolioColors get portfolioColors =>
      Theme.of(this).extension<PortfolioColors>() ?? PortfolioColors.dark;
}
