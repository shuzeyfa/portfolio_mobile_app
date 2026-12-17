import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/hero/activity/activity_tabs.dart';
import 'package:portfolio/features/hero/activity/contribution_heatmap.dart';
import 'package:portfolio/features/hero/hero_section.dart';

import '../../../support/fakes.dart';

void main() {
  void disableMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  void useTallViewport(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrap(Widget child) => MaterialApp(
    theme: PortfolioTheme.dark(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  testWidgets('activity tabs switch panels and show live counts', (
    tester,
  ) async {
    useTallViewport(tester);
    disableMotion(tester);

    await tester.pumpWidget(
      wrap(ActivityTabs(repository: fakeRepository(responses: allActivity()))),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('1,234 contributions · 7-day streak'),
      findsOneWidget,
    );
    expect(find.byType(ContributionHeatmap), findsOneWidget);

    await tester.tap(find.text('Codeforces'));
    await tester.pumpAndSettle();
    expect(find.text('640 solved · 3-day streak · rating 1300'), findsOneWidget);

    await tester.tap(find.text('LeetCode'));
    await tester.pumpAndSettle();
    expect(
      find.text('345 solved · 5-day streak · rank 123,456'),
      findsOneWidget,
    );
  });

  testWidgets('activity tabs show an unavailable state on failure', (
    tester,
  ) async {
    useTallViewport(tester);
    disableMotion(tester);

    await tester.pumpWidget(
      wrap(ActivityTabs(repository: offlineRepository())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Live graph unavailable right now'), findsOneWidget);
    expect(find.textContaining("Couldn't load"), findsOneWidget);
  });

  testWidgets('heatmap exposes its legend and total via semantics', (
    tester,
  ) async {
    disableMotion(tester);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      wrap(
        ContributionHeatmap(
          days: parseDays(sampleDays(days: 14)),
          unit: 'contribution',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Less'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('contributions in the last year')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('hero stats pick up live solved and peak-rating values', (
    tester,
  ) async {
    useTallViewport(tester);
    disableMotion(tester);

    await tester.pumpWidget(
      wrap(
        HeroSection(
          repository: fakeRepository(responses: allActivity()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 640 Codeforces + 345 LeetCode solved; peak rating 1310.
    expect(find.text('985'), findsOneWidget);
    expect(find.text('1310'), findsOneWidget);
  });
}
