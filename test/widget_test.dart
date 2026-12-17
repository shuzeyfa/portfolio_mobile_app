import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/features/home/portfolio_home_page.dart';
import 'package:portfolio/features/navigation/portfolio_navigation.dart';
import 'package:portfolio/main.dart';

import 'support/fakes.dart';

void main() {
  void disableMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  testWidgets('home uses the dark theme with navigation chrome', (
    WidgetTester tester,
  ) async {
    disableMotion(tester);
    await tester.pumpWidget(
      PortfolioApp(activityRepository: offlineRepository()),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold));
    final theme = Theme.of(context);

    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, PortfolioColors.dark.background);
    expect(theme.extension<PortfolioColors>(), PortfolioColors.dark);
    expect(find.byType(PortfolioHomePage), findsOneWidget);
    expect(find.byType(PortfolioNavigation), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('top bar toggles between dark and light themes', (
    WidgetTester tester,
  ) async {
    disableMotion(tester);
    await tester.pumpWidget(
      PortfolioApp(activityRepository: offlineRepository()),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );
  });
}
