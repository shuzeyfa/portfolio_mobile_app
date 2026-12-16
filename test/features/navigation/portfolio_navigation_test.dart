import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/nav_links.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/features/home/portfolio_home_page.dart';
import 'package:portfolio/features/navigation/portfolio_navigation.dart';
import 'package:portfolio/main.dart';
import 'package:portfolio/shared/widgets/corner_brackets.dart';

void main() {
  testWidgets('home mounts navigation over section placeholders', (tester) async {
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
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    expect(find.text('Projects'), findsWidgets);
    expect(find.text('Experience'), findsWidgets);
    expect(find.byIcon(Icons.menu), findsNothing);

    // Scroll past the compact threshold (offset > 24).
    final scrollable = find.byType(Scrollable);
    await tester.drag(scrollable, const Offset(0, -120));
    await tester.pumpAndSettle();

    expect(find.byType(CornerBrackets), findsOneWidget);
  });

  testWidgets('narrow layout shows mobile pill and opens the sheet', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(
      const Size(PortfolioTokens.bpMedium - 1, 800),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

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
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Contact').first);
    await tester.pumpAndSettle();

    final contact = tester.getRect(find.text('#contact'));
    expect(contact.top, lessThan(800));
    expect(contact.top, greaterThan(-50));
  });
}
