import 'package:material_ui/material_ui.dart';

/// Geometry, spacing, container width, and breakpoint tokens mirroring
/// `app/globals.css` and section layouts.
abstract final class PortfolioTokens {
  /// Single knob for every corner tier in the UI (`--radius: 0.25rem` in
  /// `app/globals.css`, 4px at a 16px root). Adjust roundness here rather
  /// than per component.
  static const double radius = 4.0;

  /// Glyph-scale corner solely for 12px heatmap cells (`rounded-[3px]`).
  static const double heatmapCellRadius = 3.0;

  static const BorderRadius borderRadius = BorderRadius.all(
    Radius.circular(radius),
  );
  static const BorderRadius heatmapCellBorderRadius = BorderRadius.all(
    Radius.circular(heatmapCellRadius),
  );

  /// Dashed border defaults shared across cards and architectural surfaces.
  ///
  /// Tailwind's `border-dashed` is CSS `dashed`: the browser draws roughly 3px
  /// dashes with ~2px gaps at 1px border-width (a 5px period). Measured off the
  /// deployed site's computed border — finer than the earlier 4/4 guess.
  static const double borderWidth = 1.0;
  static const double dashLength = 3.0;
  static const double dashGap = 2.0;

  /// Corner-bracket accent motif size (`h-2.5 w-2.5` = 10px, clock = 6px).
  static const double cornerTickSize = 10.0;
  static const double cornerTickSizeCompact = 6.0;

  /// Spacing scale (4px base matching Tailwind `--spacing: 0.25rem`).
  static const double space1 = 4.0;
  static const double space2 = 8.0;
  static const double space3 = 12.0;
  static const double space4 = 16.0;
  static const double space5 = 20.0;
  static const double space6 = 24.0;
  static const double space8 = 32.0;
  static const double space10 = 40.0;
  static const double space12 = 48.0;
  static const double space14 = 56.0;
  static const double space16 = 64.0;
  static const double space20 = 80.0;
  static const double space24 = 96.0;

  /// Container max-widths matching Tailwind `max-w-*` sections.
  static const double maxWidth2xl = 672.0; // Hero stats
  static const double maxWidth3xl = 768.0; // Hero intro & activity
  static const double maxWidth4xl = 896.0; // Experience, compact nav, analytics
  static const double maxWidth5xl = 1024.0; // Skills & Contact
  static const double maxWidth6xl = 1152.0; // Projects, CP, top nav at rest

  /// Responsive layout breakpoints.
  static const double bpSmall = 640.0; // sm
  static const double bpMedium = 768.0; // md
  static const double bpLarge = 1024.0; // lg

  /// Desktop header height & scroll-spy offset (`HEADER_OFFSET = 72`).
  static const double navHeightRest = 64.0;
  static const double navHeightScrolled = 56.0;
  static const double navScrollOffset = 72.0;

  /// Width of one cell in a fixed-column grid, clamped at zero so a transient
  /// 0-width viewport (Android reports `Width is zero` during launch before the
  /// surface is measured) can never produce negative box constraints.
  static double gridCellWidth({
    required double maxWidth,
    required double gap,
    required int columns,
  }) {
    if (columns <= 0 || !maxWidth.isFinite || maxWidth <= 0) return 0;
    final available = maxWidth - gap * (columns - 1);
    if (available <= 0) return 0;
    return available / columns;
  }
}
