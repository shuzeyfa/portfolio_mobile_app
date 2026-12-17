/// Recharts / d3 math needed to reproduce the CP charts without a chart
/// package. Ported from `recharts-scale` (`getNiceTickValues`) and
/// `d3-shape`'s `curveMonotoneX`.
library;

import 'dart:math' as math;
import 'dart:ui';

double _digitCount(double value) {
  if (value == 0) return 1;
  return (math.log(value.abs()) / math.ln10).floorToDouble() + 1;
}

double _formatStep(double roughStep, bool allowDecimals, int correction) {
  if (roughStep <= 0) return 0;
  final digits = _digitCount(roughStep);
  final digitValue = math.pow(10, digits).toDouble();
  final ratio = roughStep / digitValue;
  final scale = digits != 1 ? 0.05 : 0.1;
  final amended =
      (math.max(0, (ratio / scale).ceil()).toDouble() + correction) * scale;
  final step = amended * digitValue;
  return allowDecimals ? step : step.ceilToDouble();
}

({double step, double tickMin, double tickMax}) _calculateStep(
  double min,
  double max,
  int tickCount,
  bool allowDecimals,
  int correction,
) {
  final span = max - min;
  if (!span.isFinite || tickCount <= 1) {
    return (step: 0, tickMin: 0, tickMax: 0);
  }
  final step = _formatStep(span / (tickCount - 1), allowDecimals, correction);
  double middle;
  if (min <= 0 && max >= 0) {
    middle = 0;
  } else {
    middle = (min + max) / 2;
    middle = middle - middle.remainder(step);
  }
  var belowCount = ((middle - min) / step).ceil();
  var upCount = ((max - middle) / step).ceil();
  final scaleCount = belowCount + upCount + 1;

  if (scaleCount > tickCount) {
    return _calculateStep(min, max, tickCount, allowDecimals, correction + 1);
  }
  if (scaleCount < tickCount) {
    if (max > 0) {
      upCount += tickCount - scaleCount;
    } else {
      belowCount += tickCount - scaleCount;
    }
  }
  return (
    step: step,
    tickMin: middle - belowCount * step,
    tickMax: middle + upCount * step,
  );
}

/// `recharts-scale` `getNiceTickValues` — the default YAxis tick algorithm.
List<double> niceTicks(
  double min,
  double max, {
  int tickCount = 5,
  bool allowDecimals = true,
}) {
  final count = math.max(tickCount, 2);
  if (min.isInfinite || max.isInfinite || min.isNaN || max.isNaN) {
    return [min, max];
  }
  var lo = min;
  var hi = max;
  var reversed = false;
  if (lo > hi) {
    final tmp = lo;
    lo = hi;
    hi = tmp;
    reversed = true;
  }

  if (lo == hi) {
    final middle = lo == 0 ? ((count - 1) / 2).floorToDouble() : lo;
    final middleIndex = ((count - 1) / 2).floor();
    final values = <double>[
      for (var n = 0; n < count; n++) middle + (n - middleIndex),
    ];
    return reversed ? values.reversed.toList() : values;
  }

  final result = _calculateStep(lo, hi, count, allowDecimals, 0);
  final values = <double>[];
  var value = result.tickMin;
  final limit = result.tickMax + 0.1 * result.step;
  var guard = 0;
  while (value < limit && guard < 1000) {
    values.add(_clean(value));
    value += result.step;
    guard++;
  }
  return reversed ? values.reversed.toList() : values;
}

double _clean(double value) {
  final rounded = (value * 1e6).roundToDouble() / 1e6;
  return rounded == -0.0 ? 0 : rounded;
}

double _sign(double x) => x < 0 ? -1 : 1;

double _slope3(Offset p0, Offset p1, Offset p2) {
  final h0 = p1.dx - p0.dx;
  final h1 = p2.dx - p1.dx;
  // d3 guards zero-width spans with `-0`; our x values strictly increase, so
  // the plain slopes are the same thing.
  final s0 = h0 != 0 ? (p1.dy - p0.dy) / h0 : 0.0;
  final s1 = h1 != 0 ? (p2.dy - p1.dy) / h1 : 0.0;
  if (h0 + h1 == 0) return 0;
  final p = (s0 * h1 + s1 * h0) / (h0 + h1);
  final result =
      (_sign(s0) + _sign(s1)) *
      math.min(math.min(s0.abs(), s1.abs()), 0.5 * p.abs());
  return result.isNaN ? 0 : result;
}

double _slope2(Offset p0, Offset p1, double t) {
  final h = p1.dx - p0.dx;
  if (h == 0) return t;
  return (3 * (p1.dy - p0.dy) / h - t) / 2;
}

/// `d3-shape` `curveMonotoneX` as a Flutter [Path] — the Recharts `type="monotone"`
/// line. Cubic Hermite segments between consecutive points.
Path monotonePath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  if (points.length == 1) return path;
  if (points.length == 2) {
    path.lineTo(points[1].dx, points[1].dy);
    return path;
  }

  final n = points.length;
  final slopes = List<double>.filled(n, 0);
  for (var i = 1; i < n - 1; i++) {
    slopes[i] = _slope3(points[i - 1], points[i], points[i + 1]);
  }
  slopes[0] = _slope2(points[0], points[1], slopes[1]);
  slopes[n - 1] = _slope2(points[n - 2], points[n - 1], slopes[n - 2]);

  for (var i = 0; i < n - 1; i++) {
    final p0 = points[i];
    final p1 = points[i + 1];
    final dx = (p1.dx - p0.dx) / 3;
    path.cubicTo(
      p0.dx + dx,
      p0.dy + dx * slopes[i],
      p1.dx - dx,
      p1.dy - dx * slopes[i + 1],
      p1.dx,
      p1.dy,
    );
  }
  return path;
}
