import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/cp/charts/recharts_math.dart';

void main() {
  test('niceTicks matches the Recharts 5-tick defaults', () {
    expect(niceTicks(0, 421), [0.0, 150.0, 300.0, 450.0, 600.0]);
    expect(niceTicks(0, 705), [0.0, 200.0, 400.0, 600.0, 800.0]);
    // Recharts single-value case centres around 0 → [0,1,2,3,4].
    expect(niceTicks(0, 0), [0.0, 1.0, 2.0, 3.0, 4.0]);
    // 10/4 = 2.5 → digitCount 1 → 0.1 scale → ceil(2.5)=3 → step 3 → 0..12.
    expect(niceTicks(0, 10), [0.0, 3.0, 6.0, 9.0, 12.0]);
    expect(niceTicks(0, 3), [0.0, 0.75, 1.5, 2.25, 3.0]);
    expect(niceTicks(0, 100), [0.0, 25.0, 50.0, 75.0, 100.0]);
  });

  test('monotonePath handles 0, 1, 2, and n points', () {
    expect(monotonePath(const []).getBounds().isEmpty, isTrue);
    expect(monotonePath(const [Offset(1, 2)]).getBounds(), const Rect.fromLTRB(1, 2, 1, 2));

    final two = monotonePath(const [Offset(0, 0), Offset(10, 5)]);
    expect(two.getBounds(), const Rect.fromLTRB(0, 0, 10, 5));

    final three = monotonePath(const [
      Offset(0, 0),
      Offset(10, 10),
      Offset(20, 0),
    ]);
    expect(three.getBounds().left, 0);
    expect(three.getBounds().right, 20);
    expect(three.computeMetrics().first.length, greaterThan(20));
  });
}
