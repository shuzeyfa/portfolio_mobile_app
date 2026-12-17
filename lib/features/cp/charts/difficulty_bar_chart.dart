import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/features/cp/charts/chart_common.dart';
import 'package:portfolio/features/cp/charts/recharts_math.dart';
import 'package:portfolio/features/cp/cp_stats.dart';

/// Port of the Recharts `<BarChart data={cp.difficulty} barGap={8}>` in
/// `components/sections/competitveprogramming.tsx` — a custom painter so the
/// grid, ticks, bars, legend, cursor and tooltip match the site without adding
/// a chart package.
class DifficultyBarChart extends StatefulWidget {
  const DifficultyBarChart({super.key, required this.rows});

  final List<CpDifficultyRow> rows;

  @override
  State<DifficultyBarChart> createState() => _DifficultyBarChartState();
}

class _DifficultyBarChartState extends State<DifficultyBarChart> {
  int? _activeIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final safeRows = widget.rows;
    final maxValue = safeRows.fold<double>(
      0,
      (max, row) => [max, row.codeforces, row.leetcode]
          .reduce((a, b) => a > b ? a : b)
          .toDouble(),
    );
    final ticks = niceTicks(0, maxValue);
    final yMax = ticks.isEmpty ? 0.0 : ticks.last;

    int cf(int i) => safeRows.length > i ? safeRows[i].codeforces : 0;
    int lc(int i) => safeRows.length > i ? safeRows[i].leetcode : 0;
    final semanticsLabel =
        'Bar chart of problems solved by difficulty. '
        'Codeforces: ${cf(0)} easy, ${cf(1)} medium, ${cf(2)} hard. '
        'LeetCode: ${lc(0)} easy, ${lc(1)} medium, ${lc(2)} hard.';

    return Semantics(
      image: true,
      label: semanticsLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: ChartMetrics.height,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, ChartMetrics.height);
                return MouseRegion(
                  onHover: (event) => _onHover(event.localPosition, size),
                  onExit: (_) => _clear(),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) =>
                        _onHover(details.localPosition, size, tap: true),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CustomPaint(
                          size: size,
                          painter: _BarChartPainter(
                            rows: safeRows,
                            ticks: ticks,
                            yMax: yMax,
                            colors: colors,
                            activeIndex: _activeIndex,
                          ),
                        ),
                        if (_activeIndex != null)
                          Positioned.fill(
                            child: CustomSingleChildLayout(
                              delegate: ChartTooltipLayoutDelegate(
                                coordinate: _tooltipAnchor(size, _activeIndex!),
                                chartSize: size,
                              ),
                              child: ChartTooltipBox(
                                label: safeRows[_activeIndex!].name,
                                items: [
                                  (
                                    text: '${safeRows[_activeIndex!].codeforces} problems',
                                    color: PortfolioPalette.codeforcesBar,
                                  ),
                                  (
                                    text: '${safeRows[_activeIndex!].leetcode} problems',
                                    color: PortfolioPalette.leetCodeBar,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          const ChartLegendRow(
            items: [
              (label: 'Codeforces', color: PortfolioPalette.codeforcesBar),
              (label: 'LeetCode', color: PortfolioPalette.leetCodeBar),
            ],
          ),
        ],
      ),
    );
  }

  void _onHover(Offset local, Size size, {bool tap = false}) {
    final plot = _BarPlot.of(size, widget.rows, _ticksForPlot());
    final index = plot.categoryIndexAt(local);
    if (index == null) {
      if (tap) _clear();
      return;
    }
    _lastPointer = local;
    // Recharts' activeCoordinate = { x: band center, y: cursor y }.
    if (index != _activeIndex) {
      setState(() => _activeIndex = index);
    } else {
      // Y follows the cursor even within the same band.
      setState(() {});
    }
  }

  void _clear() {
    if (_activeIndex != null) setState(() => _activeIndex = null);
  }

  List<double> _ticksForPlot() {
    final maxValue = widget.rows.fold<double>(
      0,
      (max, row) => [max, row.codeforces, row.leetcode]
          .reduce((a, b) => a > b ? a : b)
          .toDouble(),
    );
    return niceTicks(0, maxValue);
  }

  /// Recharts uses the cursor's y for bar charts.
  Offset _tooltipAnchor(Size size, int index) {
    final plot = _BarPlot.of(size, widget.rows, _ticksForPlot());
    final last = _lastPointer ?? Offset(plot.bandCenter(index), 0);
    return Offset(plot.bandCenter(index), last.dy);
  }

  Offset? _lastPointer;
}

/// Plot rectangle and category bands for the bar chart.
class _BarPlot {
  const _BarPlot({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.count,
  });

  final double left;
  final double top;
  final double width;
  final double height;
  final int count;

  static _BarPlot of(Size size, List<CpDifficultyRow> rows, List<double> ticks) {
    final left = ChartMetrics.marginLeft + ChartMetrics.yAxisWidth;
    final right = ChartMetrics.marginRight;
    // Recharts: xAxis height 30 sits above marginBottom 5.
    final bottom = ChartMetrics.marginBottom + ChartMetrics.xAxisHeight;
    return _BarPlot(
      left: left,
      top: ChartMetrics.marginTop,
      width: size.width - left - right,
      height: size.height - ChartMetrics.marginTop - bottom,
      count: rows.length,
    );
  }

  double get bandSize => count == 0 ? 0 : width / count;

  double bandCenter(int index) => left + bandSize * (index + 0.5);

  int? categoryIndexAt(Offset local) {
    if (local.dx < left || local.dx > left + width) return null;
    if (local.dy < top || local.dy > top + height) return null;
    final index = ((local.dx - left) / bandSize).floor();
    if (index < 0 || index >= count) return null;
    return index;
  }

  /// Bar offsets within a band, replicating Recharts `getBarPosition` for
  /// `barSize=32`, `barGap=8`: total = 32*2 + 8 = 72, offset = (bandSize-72)/2.
  ({double cfOffset, double lcOffset}) barOffsets(int index) {
    final band = bandSize;
    final gap = ChartMetrics.barGap;
    final bar = ChartMetrics.barSize;
    final sum = bar * 2 + gap;
    final offset = ((band - sum) / 2).floorToDouble();
    final start = left + index * band + offset;
    return (cfOffset: start, lcOffset: start + bar + gap);
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.rows,
    required this.ticks,
    required this.yMax,
    required this.colors,
    required this.activeIndex,
  });

  final List<CpDifficultyRow> rows;
  final List<double> ticks;
  final double yMax;
  final PortfolioColors colors;
  final int? activeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = _BarPlot.of(size, rows, ticks);
    if (plot.width <= 0 || plot.height <= 0) return;

    double yFor(double value) =>
        plot.top + plot.height - (yMax == 0 ? 0 : value / yMax) * plot.height;

    // Hover cursor band (`cursor={{ fill: "var(--muted)", opacity: 0.4 }}`).
    if (activeIndex != null) {
      canvas.drawRect(
        Rect.fromLTWH(
          plot.left + plot.bandSize * activeIndex!,
          plot.top + 1,
          plot.bandSize,
          plot.height,
        ),
        Paint()..color = colors.muted.withValues(alpha: 0.4),
      );
    }

    // Horizontal grid at y ticks + top/bottom edges.
    final border = colors.border;
    for (final tick in ticks) {
      final y = yFor(tick);
      paintDashedGridLine(canvas, Offset(plot.left, y), Offset(plot.left + plot.width, y), border);
    }
    // Vertical grid at band centers plus both plot edges (Recharts adds the
    // min/max boundaries).
    for (var i = 0; i < rows.length; i++) {
      final x = plot.bandCenter(i);
      paintDashedGridLine(canvas, Offset(x, plot.top), Offset(x, plot.top + plot.height), border);
    }
    for (final x in [plot.left, plot.left + plot.width]) {
      paintDashedGridLine(canvas, Offset(x, plot.top), Offset(x, plot.top + plot.height), border);
    }

    // Axis lines: Recharts draws the bottom x-axis line; YAxis here has no line
    // because the stroke prop only colors ticks. The bottom line is the grid
    // line at y=0 in the reference.
    // Bars.
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      final offsets = plot.barOffsets(i);

      for (final entry in [
        (value: row.codeforces, left: offsets.cfOffset, color: PortfolioPalette.codeforcesBar),
        (value: row.leetcode, left: offsets.lcOffset, color: PortfolioPalette.leetCodeBar),
      ]) {
        final top = yFor(entry.value.toDouble());
        final bottom = yFor(0);
        final rect = Rect.fromLTRB(
          entry.left,
          top,
          entry.left + ChartMetrics.barSize,
          bottom,
        );
        if (rect.height <= 0) continue;
        // Recharts only rounds the top corners (`radius={[4,4,0,0]}`). A tiny
        // bar (like the 10px LeetCode Hard) gets its corner radius clamped to
        // the bar height, as SVG does.
        final r = rect.height.clamp(0.0, ChartMetrics.barRadius);
        final topLeft = Radius.circular(r);
        final topRight = Radius.circular(r);
        final path = Path()
          ..addRRect(
            RRect.fromRectAndCorners(
              rect,
              topLeft: topLeft,
              topRight: topRight,
            ),
          );
        canvas.drawPath(path, Paint()..color = entry.color);
      }
    }

    // X tick labels (band centers, 5px below axis line; 16px line height).
    final tickStyle = chartTickStyle(colors);
    final tickHeight = 14.0;
    final xAxisBottom = plot.top + plot.height + ChartMetrics.tickGap;
    for (var i = 0; i < rows.length; i++) {
      paintChartText(
        canvas,
        rows[i].name,
        style: tickStyle,
        anchor: Offset(plot.bandCenter(i), xAxisBottom + tickHeight / 2),
        alignment: Alignment.center,
      );
    }

    // Y tick labels: right-aligned 5px left of the axis.
    for (final tick in ticks) {
      final y = yFor(tick);
      paintChartText(
        canvas,
        tick.toInt().toString(),
        style: tickStyle,
        anchor: Offset(plot.left - ChartMetrics.tickGap, y),
        alignment: Alignment.centerRight,
      );
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter old) =>
      old.activeIndex != activeIndex ||
      old.rows != rows ||
      old.ticks != ticks ||
      old.colors != colors;
}
