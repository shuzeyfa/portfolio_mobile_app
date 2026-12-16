import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/nav_links.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/features/home/portfolio_home_page.dart';
import 'package:portfolio/features/navigation/portfolio_navigation.dart';
import 'package:portfolio/main.dart';
import 'package:portfolio/shared/widgets/corner_brackets.dart';

void main() {
  testWidgets('home mounts navigation over section placeholders', (
    tester,
  ) async {
    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    expect(find.byType(PortfolioHomePage), findsOneWidget);
    expect(find.byType(PortfolioNavigation), findsOneWidget);
    expect(find.text('huzeyfa.dev', findRichText: true), findsWidgets);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('#hero'), findsOneWidget);
  });

  testWidgets('wide layout shows desktop links and compact chrome on scroll', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    expect(find.text('Projects'), findsWidgets);
    expect(find.text('Experience'), findsWidgets);
    expect(find.byIcon(Icons.menu), findsNothing);
    expect(find.bySemanticsLabel('Open analytics dashboard'), findsOneWidget);
    expect(find.bySemanticsLabel('GitHub'), findsOneWidget);
    expect(find.bySemanticsLabel('LinkedIn'), findsOneWidget);
    expect(find.bySemanticsLabel('Switch to light mode'), findsOneWidget);

    // Scroll past the compact threshold (offset > 24).
    final scrollable = find.byType(Scrollable);
    await tester.drag(scrollable, const Offset(0, -120));
    await tester.pumpAndSettle();

    expect(find.byType(CornerBrackets), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('md breakpoint switches from mobile pill to desktop links', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(PortfolioTokens.bpMedium, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    // `hidden md:flex` links + `md:hidden` pill, matching the website.
    expect(find.byIcon(Icons.menu), findsNothing);
    expect(find.text('Contact'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('narrow layout shows mobile pill and opens the sheet', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(PortfolioTokens.bpMedium - 1, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.close), findsOneWidget);
    // Sheet lists every primary link.
    for (final link in NavLinks.primary) {
      expect(find.text(link.name), findsWidgets);
    }
  });

  testWidgets('tapping a desktop link scrolls to that section', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Contact').first);
    await tester.pumpAndSettle();

    final contact = tester.getRect(find.text('#contact'));
    expect(contact.top, lessThan(800));
    expect(contact.top, greaterThan(-50));
  });
}
