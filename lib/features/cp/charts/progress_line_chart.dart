import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/features/cp/charts/chart_common.dart';
import 'package:portfolio/features/cp/charts/recharts_math.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';

/// Port of the Recharts `<LineChart data={cp.progress}>` — monotone curve,
/// 2.5px stroke, r=4 dots, vertical cursor, active r=6 dot with white ring.
class ProgressLineChart extends StatefulWidget {
  const ProgressLineChart({super.key, required this.progress});

  final List<YearProgress> progress;

  @override
  State<ProgressLineChart> createState() => _ProgressLineChartState();
}

class _ProgressLineChartState extends State<ProgressLineChart> {
  int? _activeIndex;
  Offset? _pointer;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rows = widget.progress;
    final maxValue = rows.fold<double>(
      0,
      (max, row) => row.problems > max ? row.problems.toDouble() : max,
    );
    final ticks = niceTicks(0, maxValue);
    final yMax = ticks.isEmpty ? 0.0 : ticks.last;

    final semanticsLabel =
        'Line chart of cumulative Codeforces problems solved: '
        '${rows.map((p) => '${p.problems} in ${p.year}').join(', ')}.';

    return Semantics(
      image: true,
      label: semanticsLabel,
      child: SizedBox(
        height: ChartMetrics.height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, ChartMetrics.height);
            return MouseRegion(
              onHover: (event) => _onHover(event.localPosition, size, rows),
              onExit: (_) => _clear(),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) =>
                    _onHover(details.localPosition, size, rows, tap: true),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      size: size,
                      painter: _LineChartPainter(
                        points: _dataPoints(size, rows, ticks, yMax),
                        ticks: ticks,
                        yMax: yMax,
                        colors: colors,
                        activeIndex: _activeIndex,
                        rows: rows,
                      ),
                    ),
                    if (_activeIndex != null && _activeIndex! < rows.length)
                      Positioned.fill(
                        child: CustomSingleChildLayout(
                          delegate: ChartTooltipLayoutDelegate(
                            // Recharts: activeCoordinate = { x: datum x,
                            // y: cursor y }.
                            coordinate: Offset(
                              _dataPoints(size, rows, ticks, yMax)[_activeIndex!].dx,
                              _pointer?.dy ?? 0,
                            ),
                            chartSize: size,
                          ),
                          child: ChartTooltipBox(
                            label: rows[_activeIndex!].year,
                            items: [
                              (
                                text: '${rows[_activeIndex!].problems} problems',
                                color: PortfolioPalette.codeforcesBar,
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
    );
  }

  void _onHover(
    Offset local,
    Size size,
    List<YearProgress> rows, {
    bool tap = false,
  }) {
    final plot = LinePlot.of(size, rows.length);
    if (local.dx < plot.left ||
        local.dx > plot.left + plot.width ||
        local.dy < plot.top ||
        local.dy > plot.top + plot.height) {
      if (tap) _clear();
      return;
    }
    final index = plot.nearestIndex(local.dx);
    _pointer = local;
    if (index != _activeIndex) {
      setState(() => _activeIndex = index);
    } else {
      setState(() {});
    }
  }

  void _clear() {
    if (_activeIndex != null || _pointer != null) {
      setState(() {
        _activeIndex = null;
        _pointer = null;
      });
    }
  }

  static List<Offset> _dataPoints(
    Size size,
    List<YearProgress> rows,
    List<double> ticks,
    double yMax,
  ) {
    final plot = LinePlot.of(size, rows.length);
    return [
      for (var i = 0; i < rows.length; i++)
        Offset(
          plot.categoryX(i),
          plot.top +
              plot.height -
              (yMax == 0 ? 0 : rows[i].problems / yMax) * plot.height,
        ),
    ];
  }
}

/// Plot geometry for the line chart. Recharts distributes category ticks over
/// `[left, right]` inclusive (scalePoint-like), not band centres.
class LinePlot {
  const LinePlot({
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

  static LinePlot of(Size size, int count) {
    final left = ChartMetrics.marginLeft + ChartMetrics.yAxisWidth;
    final right = ChartMetrics.marginRight;
    final bottom = ChartMetrics.marginBottom + ChartMetrics.xAxisHeight;
    return LinePlot(
      left: left,
      top: ChartMetrics.marginTop,
      width: size.width - left - right,
      height: size.height - ChartMetrics.marginTop - bottom,
      count: count,
    );
  }

  double categoryX(int index) {
    if (count <= 1) return left;
    return left + (width * index) / (count - 1);
  }

  int nearestIndex(double dx) {
    if (count <= 1) return 0;
    final t = ((dx - left) / width).clamp(0.0, 1.0);
    return (t * (count - 1)).round();
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.ticks,
    required this.yMax,
    required this.colors,
    required this.activeIndex,
    required this.rows,
  });

  final List<Offset> points;
  final List<double> ticks;
  final double yMax;
  final PortfolioColors colors;
  final int? activeIndex;
  final List<YearProgress> rows;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final plot = LinePlot.of(size, rows.length);
    if (plot.width <= 0 || plot.height <= 0) return;

    double yFor(double value) =>
        plot.top + plot.height - (yMax == 0 ? 0 : value / yMax) * plot.height;

    // Horizontal grid at y ticks.
    for (final tick in ticks) {
      final y = yFor(tick);
      paintDashedGridLine(
        canvas,
        Offset(plot.left, y),
        Offset(plot.left + plot.width, y),
        colors.border,
      );
    }
    // Vertical grid at each category point.
    for (var i = 0; i < rows.length; i++) {
      final x = plot.categoryX(i);
      paintDashedGridLine(
        canvas,
        Offset(x, plot.top),
        Offset(x, plot.top + plot.height),
        colors.border,
      );
    }

    // Active cursor line (`cursor={{ stroke: "var(--border)" }}`).
    if (activeIndex != null && activeIndex! < rows.length) {
      final x = plot.categoryX(activeIndex!);
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, plot.top + plot.height),
        Paint()
          ..color = colors.border
          ..strokeWidth = 1,
      );
    }

    // Line: 2.5px stroke, monotone curve.
    final linePaint = Paint()
      ..color = PortfolioPalette.codeforcesBar
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(monotonePath(points), linePaint);

    // Dots: r=4 fill, 2.5px same-color stroke (Recharts default with stroke).
    for (var i = 0; i < points.length; i++) {
      final isActive = activeIndex == i;
      final radius = isActive ? 6.0 : 4.0;
      if (isActive) {
        // Active dot: r=6, white 2px ring.
        canvas.drawCircle(points[i], radius, Paint()..color = Colors.white);
        canvas.drawCircle(
          points[i],
          radius - 2,
          Paint()..color = PortfolioPalette.codeforcesBar,
        );
      } else {
        canvas.drawCircle(
          points[i],
          radius,
          Paint()..color = PortfolioPalette.codeforcesBar,
        );
      }
    }

    // Tick labels.
    final tickStyle = chartTickStyle(colors);
    const tickHeight = 14.0;
    final xAxisBottom = plot.top + plot.height + ChartMetrics.tickGap;
    for (var i = 0; i < rows.length; i++) {
      paintChartText(
        canvas,
        rows[i].year,
        style: tickStyle,
        anchor: Offset(plot.categoryX(i), xAxisBottom + tickHeight / 2),
        alignment: Alignment.center,
      );
    }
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
  bool shouldRepaint(_LineChartPainter old) =>
      old.activeIndex != activeIndex ||
      old.points != points ||
      old.ticks != ticks ||
      old.rows != rows ||
      old.colors != colors;
}
