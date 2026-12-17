import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';

/// Shared SVG-style constants for the two Recharts ports. Recharts props in
/// `competitveprogramming.tsx` are raw CSS pixels (not rem), so these stay
/// unscaled at every viewport density.
abstract final class ChartMetrics {
  static const double height = 300;
  static const double marginTop = 5;
  static const double marginRight = 5;
  static const double marginLeft = 5;
  static const double marginBottom = 5;
  static const double yAxisWidth = 60;
  static const double xAxisHeight = 30;
  static const double legendHeight = 18;

  static const double tickFontSize = 12;
  static const double tickGap = 5;

  /// Recharts `offset` default for the tooltip.
  static const double tooltipOffset = 10;

  static const double barSize = 32;
  static const double barGap = 8;
  static const double barRadius = 4;

  static const double gridDash = 3;
  static const double gridGap = 3;
}

/// Tick label style (`axisTick` in the source: 12px muted-foreground).
TextStyle chartTickStyle(PortfolioColors colors) => TextStyle(
  fontFamily: PortfolioTypography.sansFamily,
  fontFamilyFallback: PortfolioTypography.sansFallback,
  fontSize: ChartMetrics.tickFontSize,
  color: colors.mutedForeground,
);

/// Draws a text label on a canvas at the given anchor.
void paintChartText(
  Canvas canvas,
  String text, {
  required TextStyle style,
  required Offset anchor,
  required Alignment alignment,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout();

  final dx = anchor.dx - painter.width * (alignment.x + 1) / 2;
  final dy = anchor.dy - painter.height * (alignment.y + 1) / 2;
  painter.paint(canvas, Offset(dx, dy));
}

/// The dashed cartesian grid (`<CartesianGrid strokeDasharray="3 3"
/// stroke="var(--border)" />`).
void paintDashedGridLine(
  Canvas canvas,
  Offset from,
  Offset to,
  Color color, {
  double width = 1,
}) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = width
    ..style = PaintingStyle.stroke;
  final distance = (to - from).distance;
  if (distance <= 0) return;
  final direction = (to - from) / distance;
  var travelled = 0.0;
  while (travelled < distance) {
    final end = (travelled + ChartMetrics.gridDash).clamp(0.0, distance);
    canvas.drawLine(
      from + direction * travelled,
      from + direction * end,
      paint,
    );
    travelled = end + ChartMetrics.gridGap;
  }
}

/// Recharts tooltip positioning: offset 10px from the anchor, flipping to the
/// other side when it would overflow the 300px chart box, and never leaving
/// the box.
Offset tooltipOffset({
  required Offset coordinate,
  required Size tooltipSize,
  required Size chartSize,
}) {
  double axis(double coord, double tipDim, double boxDim) {
    final positive = coord + ChartMetrics.tooltipOffset;
    final negative = coord - tipDim - ChartMetrics.tooltipOffset;
    if (positive + tipDim > boxDim) return negative.clamp(0.0, boxDim);
    return positive.clamp(0.0, boxDim);
  }

  return Offset(
    axis(coordinate.dx, tooltipSize.width, chartSize.width),
    axis(coordinate.dy, tooltipSize.height, chartSize.height),
  );
}

/// Positions a tooltip child according to the Recharts rules.
class ChartTooltipLayoutDelegate extends SingleChildLayoutDelegate {
  const ChartTooltipLayoutDelegate({
    required this.coordinate,
    required this.chartSize,
  });

  final Offset coordinate;
  final Size chartSize;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      tooltipOffset(coordinate: coordinate, tooltipSize: childSize, chartSize: chartSize);

  @override
  bool shouldRelayout(ChartTooltipLayoutDelegate oldDelegate) =>
      coordinate != oldDelegate.coordinate || chartSize != oldDelegate.chartSize;
}

/// Tooltip surface matching the Recharts `contentStyle` override:
/// `bg-popover`, 1px border, radius token, 10px padding, 13px * rem text.
class ChartTooltipBox extends StatelessWidget {
  const ChartTooltipBox({
    super.key,
    required this.label,
    required this.items,
  });

  final String label;
  final List<({String text, Color color})> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final fontSize = rem(13);

    return IgnorePointer(
      child: Container(
        padding: EdgeInsets.all(rem(10)),
        decoration: BoxDecoration(
          color: colors.popover,
          borderRadius: BorderRadius.circular(rem(4)),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: PortfolioTypography.sansFamily,
                fontFamilyFallback: PortfolioTypography.sansFallback,
                fontSize: fontSize,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: colors.foreground,
              ),
            ),
            for (final item in items)
              Padding(
                padding: EdgeInsets.symmetric(vertical: rem(4)),
                child: Text(
                  ': ${item.text}',
                  style: TextStyle(
                    fontFamily: PortfolioTypography.sansFamily,
                    fontFamilyFallback: PortfolioTypography.sansFallback,
                    fontSize: fontSize,
                    height: 1.2,
                    color: item.color,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


/// Recharts default legend: 14×10.5 swatch (the `M0,4h32v24h-32z` icon),
/// 4px gap, 12px text colored like the series, 10px between items.
class ChartLegendRow extends StatelessWidget {
  const ChartLegendRow({super.key, required this.items});

  final List<({String label, Color color})> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ChartMetrics.legendHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 10.5,
                  decoration: BoxDecoration(color: items[i].color),
                ),
                const SizedBox(width: 4),
                Text(
                  items[i].label,
                  style: TextStyle(
                    fontFamily: PortfolioTypography.sansFamily,
                    fontFamilyFallback: PortfolioTypography.sansFallback,
                    fontSize: 12,
                    height: 14 / 12,
                    color: items[i].color,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
