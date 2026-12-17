import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/main.dart';
import 'package:portfolio/shared/widgets/theme_reveal_layer.dart';

import '../../support/fakes.dart';

void main() {
  testWidgets('theme toggle wipes the old frame away bottom-up', (
    tester,
  ) async {
    await tester.pumpWidget(
      PortfolioApp(activityRepository: offlineRepository()),
    );
    // The hero's typing loop never settles; clear the entrance instead.
    await tester.pump(const Duration(milliseconds: 1200));

    final layerSize = tester.getSize(find.byType(ThemeRevealLayer));
    final state = tester.state<ThemeRevealLayerState>(
      find.byType(ThemeRevealLayer),
    );
    expect(state.isRevealing, isFalse);

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    expect(state.isRevealing, isTrue);
    final earlyRect = tester.getRect(find.byKey(themeRevealOldFrameKey));
    // Frozen old frame is pinned to the top edge; the new theme is revealed
    // from the bottom, so the band shrinks upward.
    expect(earlyRect.top, 0);
    expect(earlyRect.height, greaterThan(layerSize.height * 0.5));

    await tester.pump(const Duration(milliseconds: 120));
    final midRect = tester.getRect(find.byKey(themeRevealOldFrameKey));
    expect(midRect.top, 0);
    expect(midRect.height, lessThan(earlyRect.height));

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.byKey(themeRevealOldFrameKey), findsNothing);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );

    // Dispose the tree so the hero typing timer is cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('reduced motion flips the theme without the reveal', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );

    await tester.pumpWidget(
      PortfolioApp(activityRepository: offlineRepository()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pump();

    expect(find.byKey(themeRevealOldFrameKey), findsNothing);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );
  });
}
