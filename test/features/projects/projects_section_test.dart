import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/projects_data.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/projects/projects_section.dart';

void main() {
  void disableMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Widget wrap(Widget child) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: PortfolioTheme.dark(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  void useViewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  test('project data matches the site ordering and split', () {
    expect(ProjectsData.all, hasLength(8));
    expect(ProjectsData.featured, hasLength(5));
    expect(ProjectsData.others, hasLength(3));
    expect(ProjectsData.all.first.title, 'PharmaLink — Medicine Finder for Ethiopia');
    expect(ProjectsData.featured.last.title, 'NoteBook — AI-Powered Note Taking');
    // NoteBook's repos are private: no Code link.
    expect(ProjectsData.featured.last.github, isNull);
    expect(ProjectsData.featured.last.githubBackend, isNull);
    // BlogCraft carries six tags → four shown + "+2".
    expect(ProjectsData.others.first.tags, hasLength(6));
  });

  testWidgets('renders heading, all projects, and the GitHub button', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 5000));

    await tester.pumpWidget(wrap(const ProjectsSection()));
    await tester.pumpAndSettle();

    expect(find.text('SELECTED WORK'), findsOneWidget);
    expect(find.text('Featured Projects', findRichText: true), findsOneWidget);
    expect(
      find.text("Real-world applications I've designed, built, and shipped."),
      findsOneWidget,
    );
    expect(find.text('MORE PROJECTS'), findsOneWidget);

    for (final project in ProjectsData.all) {
      expect(find.text(project.title), findsOneWidget);
    }

    // Featured cards have a Live Demo button; all five.
    expect(find.text('Live Demo'), findsNWidgets(5));
    // ShopAlly is the only featured card with a public repo ("Code").
    expect(find.text('Code'), findsNWidgets(1 + 3)); // 1 featured + 3 secondary
    // Secondary cards show at most four tags, with a "+N" overflow marker.
    expect(find.text('+2'), findsOneWidget);

    expect(find.text('View all projects on GitHub'), findsOneWidget);
  });

  testWidgets('featured cards alternate the image column at md and above', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 5000));

    await tester.pumpWidget(wrap(const ProjectsSection()));
    await tester.pumpAndSettle();

    Finder imageFor(String title) => find.byWidgetPredicate(
      (widget) => widget is Image && widget.semanticLabel == 'Screenshot of $title',
    );

    final firstImage = tester.getRect(
      imageFor('PharmaLink — Medicine Finder for Ethiopia'),
    );
    final firstTitle = tester.getRect(
      find.text('PharmaLink — Medicine Finder for Ethiopia'),
    );
    expect(firstImage.right, lessThanOrEqualTo(firstTitle.left + 1));

    final secondImage = tester.getRect(
      imageFor('ShopAlly AI — E-commerce Shopping Assistant'),
    );
    final secondTitle = tester.getRect(
      find.text('ShopAlly AI — E-commerce Shopping Assistant'),
    );
    expect(secondImage.left, greaterThanOrEqualTo(secondTitle.right - 1));
  });

  testWidgets('secondary grid uses one column on phones', (tester) async {
    disableMotion(tester);
    useViewport(tester, const Size(390, 6000));

    await tester.pumpWidget(wrap(const ProjectsSection()));
    await tester.pumpAndSettle();

    final first = tester.getRect(
      find.text('BlogCraft — Social Blogging Platform'),
    );
    final second = tester.getRect(find.text('Islamic Nasheed Player'));
    expect(second.top, greaterThan(first.bottom));
  });
}
