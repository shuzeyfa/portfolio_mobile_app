import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/main.dart';

import '../../support/fakes.dart';
import '../../support/fonts.dart';

void main() {
  void disableMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  testWidgets('survives Android zero-width launch then lays out at phone size', (
    tester,
  ) async {
    await tester.runAsync(loadPortfolioFonts);
    disableMotion(tester);
    tester.view.devicePixelRatio = 2.0;
    // Android reports "Width is zero" for the first frame before the surface
    // is measured — grid width math must not produce negative constraints.
    tester.view.physicalSize = const Size(0, 0);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      PortfolioApp(activityRepository: offlineRepository()),
    );
    await tester.pump(const Duration(milliseconds: 50));

    tester.view.physicalSize = const Size(720, 1600);
    await tester.pumpAndSettle();

    expect(find.text("Hi, I'm Huzeyfa Suleyman"), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Dispose the tree (cancels the hero typing timer) and flush the
    // font-change frame callback queued by loadPortfolioFonts.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('activity tab bar fits a 360dp phone without overflow', (
    tester,
  ) async {
    await tester.runAsync(loadPortfolioFonts);
    disableMotion(tester);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(720, 1600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      PortfolioApp(activityRepository: fakeRepository(responses: allActivity())),
    );
    await tester.pumpAndSettle();

    expect(find.text('GitHub'), findsWidgets);
    expect(find.text('Codeforces'), findsWidgets);
    expect(find.text('LeetCode'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
