import 'package:material_ui/material_ui.dart';
import 'portfolio_tokens.dart';

/// Desktop density rule ported from `app/globals.css`:
///
/// ```css
/// @media (min-width: 1024px) {
///     html { font-size: 80%; }
/// }
/// ```
///
/// The site renders every rem-derived value (type, spacing, heights, radii)
/// at 80% on `lg` viewports while mobile keeps the 16px root. Fixed CSS-pixel
/// values (`ring-[3px]`, `blur(12px)`, `sideOffset={8}`) are unaffected.
abstract final class PortfolioDensity {
  static const double desktopScale = 0.8;

  /// 0.8 on ≥1024px viewports (`lg`), 1.0 otherwise.
  static double of(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= PortfolioTokens.bpLarge
      ? desktopScale
      : 1.0;
}

extension PortfolioDensityContext on BuildContext {
  double get density => PortfolioDensity.of(this);

  /// Converts a rem-based design value (16px root) to logical pixels at the
  /// current viewport density.
  double rem(double value) => value * density;
}
