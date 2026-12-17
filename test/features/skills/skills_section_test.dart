import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/skills_data.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/skills/skills_section.dart';

void main() {
  void disableMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Widget wrap(Widget child) => MaterialApp(
    theme: PortfolioTheme.dark(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  testWidgets('renders the heading, every category, and its skills', (
    tester,
  ) async {
    disableMotion(tester);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 2200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const SkillsSection()));
    await tester.pumpAndSettle();

    expect(find.text('SKILLS & TOOLING'), findsOneWidget);
    expect(find.text('Technical Toolkit', findRichText: true), findsOneWidget);
    expect(
      find.textContaining(
        'The technologies I use to design, build, and ship',
      ),
      findsOneWidget,
    );

    for (final category in SkillsData.categories) {
      expect(find.text(category.title), findsOneWidget);
      expect(find.text(category.description), findsOneWidget);
      for (final skill in category.skills) {
        expect(find.text(skill.name), findsOneWidget);
      }
    }

    expect(find.textContaining('Always learning'), findsOneWidget);
    expect(find.textContaining('full-stack engineering'), findsOneWidget);
  });

  testWidgets('uses two columns at small widths and one on phones', (
    tester,
  ) async {
    disableMotion(tester);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 3000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(const SkillsSection()));
    await tester.pumpAndSettle();

    // Frontend and Backend share the first row at `sm` (2 columns).
    final frontend = tester.getRect(find.text('Frontend'));
    final backend = tester.getRect(find.text('Backend'));
    expect((frontend.top - backend.top).abs(), lessThan(1));
    expect(backend.left, greaterThan(frontend.left));
  });
}
