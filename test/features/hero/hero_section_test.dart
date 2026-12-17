import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/hero/hero_section.dart';
import 'package:portfolio/features/hero/widgets/role_typing.dart';

import '../../support/fakes.dart';

void main() {
  void disableMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Widget wrap(Widget child) => MaterialApp(
    theme: PortfolioTheme.dark(),
    // The hero sizes itself against the viewport and lives in an unbounded
    // sliver in the app; a scroll view reproduces those constraints.
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  void useTallViewport(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('hero shows the intro content and stat strip', (tester) async {
    useTallViewport(tester);
    disableMotion(tester);
    await tester.pumpWidget(
      wrap(HeroSection(repository: offlineRepository())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open to opportunities'), findsOneWidget);
    expect(find.text("Hi, I'm Huzeyfa Suleyman"), findsOneWidget);
    expect(
      find.textContaining('A full-stack developer from Ethiopia'),
      findsOneWidget,
    );
    expect(find.text("Let's connect"), findsOneWidget);
    expect(find.text('View Resume'), findsOneWidget);
    expect(find.text('Projects Shipped'), findsOneWidget);
    expect(find.text('Problems Solved'), findsOneWidget);
    expect(find.text('Peak CF Rating'), findsOneWidget);
    expect(find.text('Certifications'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('958'), findsOneWidget);
    expect(find.text('1254'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    // Reduced motion keeps the first role static.
    expect(find.text('Full-stack Developer'), findsOneWidget);
  });

  testWidgets('connect CTA scrolls to contact', (tester) async {
    useTallViewport(tester);
    disableMotion(tester);
    var pressed = 0;
    await tester.pumpWidget(
      wrap(
        HeroSection(
          repository: offlineRepository(),
          onContactPressed: () => pressed++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Let's connect"));
    expect(pressed, 1);
  });

  testWidgets('role line types the first role one character at a time', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const RoleTyping()));
    await tester.pump();

    expect(find.textContaining('Full-stack'), findsNothing);

    // 70ms per character: one char plus the first tick.
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('F'), findsOneWidget);

    // Long enough to type the whole first role.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 70));
    }
    expect(find.text('Full-stack Developer'), findsOneWidget);

    // Dispose the tree so the typing timer is cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
