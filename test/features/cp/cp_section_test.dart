import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/cp/charts/difficulty_bar_chart.dart';
import 'package:portfolio/features/cp/cp_section.dart';
import 'package:portfolio/features/cp/cp_stats.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';

import '../../support/fakes.dart';

void main() {
  void disableMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  void useViewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrap(Widget child) => MaterialApp(
    theme: PortfolioTheme.dark(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  group('CpStats.merge', () {
    test('falls back when nothing loaded', () {
      final stats = CpStats.merge();
      expect(stats, same(CpStats.fallback));
      expect(stats.cfSolved, 620);
      expect(stats.lcSolved, 338);
      expect(stats.totalSolved, 958);
      expect(stats.cfRank, 'Pupil');
      expect(stats.cfPeakRating, 1254);
    });

    test('uses each platform independently', () {
      final cf = parsePlatformActivity(
        ActivityPlatform.codeforces,
        codeforcesPayload(),
      );
      final merged = CpStats.merge(codeforces: cf);

      expect(merged.cfSolved, 640);
      expect(merged.lcSolved, 338); // fallback kept
      expect(merged.totalSolved, 640 + 338);
      expect(merged.cfRank, 'Pupil');
      expect(merged.cfPeakRating, 1310);
      expect(merged.difficulty.first.codeforces, 392);
      expect(merged.difficulty.first.leetcode, 100); // fallback
      expect(merged.progress.last.problems, 640);
      expect(merged.live, isFalse);

      final lc = parsePlatformActivity(
        ActivityPlatform.leetcode,
        leetcodePayload(),
      );
      final both = CpStats.merge(codeforces: cf, leetcode: lc);
      expect(both.live, isTrue);
      expect(both.difficulty[1].leetcode, 213);
    });
  });

  testWidgets('renders heading, live stat values, both charts, and links', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 1200));

    await tester.pumpWidget(
      wrap(CpSection(repository: fakeRepository(responses: allActivity()))),
    );
    await tester.pumpAndSettle();

    expect(find.text('COMPETITIVE PROGRAMMING'), findsOneWidget);
    expect(
      find.text('Problem Solving & Algorithms', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text(
        'Consistency, analytical depth, and long-term problem-solving discipline.',
      ),
      findsOneWidget,
    );

    // Stat cards: 640 + 345 solved (fakes), peak rating 1310 from the fake.
    expect(find.text('640'), findsOneWidget);
    expect(find.text('345'), findsOneWidget);
    expect(find.text('985'), findsOneWidget);
    expect(find.text('Pupil'), findsOneWidget);
    expect(find.text('1310 peak'), findsOneWidget);
    expect(find.text('Codeforces'), findsWidgets); // stat label + legend
    expect(find.text('Problems by Difficulty'), findsOneWidget);
    expect(find.text('Codeforces vs LeetCode'), findsOneWidget);
    expect(find.text('Progress Over Time'), findsOneWidget);
    expect(find.text('Cumulative Codeforces problems solved'), findsOneWidget);
    expect(find.text('Codeforces Profile'), findsOneWidget);
    expect(find.text('LeetCode Profile'), findsOneWidget);

    // Figure semantics labels mirror the source aria-labels.
    expect(
      find.bySemanticsLabel(RegExp('Bar chart of problems solved by difficulty')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('Line chart of cumulative Codeforces')),
      findsOneWidget,
    );
  });

  testWidgets('falls back to CP_FALLBACK values when the APIs fail', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 1200));

    await tester.pumpWidget(
      wrap(CpSection(repository: offlineRepository())),
    );
    await tester.pumpAndSettle();

    expect(find.text('620'), findsOneWidget);
    expect(find.text('338'), findsOneWidget);
    expect(find.text('958'), findsOneWidget);
    expect(find.text('1254 peak'), findsOneWidget);
    expect(find.text('Pupil'), findsOneWidget);
  });

  testWidgets('charts stack vertically below lg', (tester) async {
    disableMotion(tester);
    useViewport(tester, const Size(800, 1800));

    await tester.pumpWidget(
      wrap(CpSection(repository: fakeRepository(responses: allActivity()))),
    );
    await tester.pumpAndSettle();

    final bar = tester.getRect(find.text('Problems by Difficulty'));
    final line = tester.getRect(find.text('Progress Over Time'));
    expect(line.top, greaterThan(bar.bottom));
  });

  testWidgets('hovering the bar chart shows the Recharts-style tooltip', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 1200));

    await tester.pumpWidget(
      wrap(CpSection(repository: fakeRepository(responses: allActivity()))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Easy'), findsNothing);

    // Hover the middle of the first category band of the bar chart.
    final chart = find.descendant(
      of: find.byType(DifficultyBarChart),
      matching: find.byType(CustomPaint),
    );
    final rect = tester.getRect(chart.first);
    final plotLeft = rect.left + 5 + 60;
    final plotWidth = rect.width - 5 - 5 - 60;
    final bandCenter = plotLeft + (plotWidth / 3) * 0.5;
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: rect.center);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(Offset(bandCenter, rect.top + 150));
    await tester.pump();

    expect(find.text('Easy'), findsOneWidget);
    expect(find.text(': 392 problems'), findsOneWidget);
    expect(find.text(': 100 problems'), findsOneWidget);

    await gesture.moveTo(Offset(rect.left - 20, rect.top - 20));
    await tester.pump();
    expect(find.text('Easy'), findsNothing);
  });
}
