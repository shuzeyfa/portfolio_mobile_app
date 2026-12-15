import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/shared/widgets/dashed_border.dart';
import 'package:portfolio/shared/widgets/dashed_card.dart';
import 'package:portfolio/shared/widgets/section_heading.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: PortfolioTheme.light(),
      darkTheme: PortfolioTheme.dark(),
      themeMode: ThemeMode.dark,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('SectionHeading', () {
    testWidgets('renders eyebrow, accent title parts, and description', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SectionHeading(
            eyebrow: 'Selected Work',
            titlePrefix: 'Featured ',
            titleAccent: 'Projects',
            description: 'Real-world applications.',
          ),
        ),
      );

      expect(find.text('SELECTED WORK'), findsOneWidget);
      expect(
        find.text('Featured Projects', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Real-world applications.'), findsOneWidget);

      final title = tester.widget<Text>(
        find.descendant(
          of: find.byType(SectionHeading),
          matching: find.byWidgetPredicate(
            (widget) => widget is Text && widget.textSpan != null,
          ),
        ),
      );
      final root = title.textSpan! as TextSpan;
      final spans = root.children!.whereType<TextSpan>().toList();
      expect(spans.map((s) => s.text).join(), 'Featured Projects');
      expect(
        spans.singleWhere((s) => s.text == 'Projects').style?.color,
        PortfolioColors.dark.accentBlue,
      );
    });

    testWidgets('supports accent-first titles', (tester) async {
      await tester.pumpWidget(
        wrap(
          const SectionHeading(
            titleAccent: 'Problem Solving',
            titleSuffix: ' & Algorithms',
          ),
        ),
      );

      expect(
        find.text('Problem Solving & Algorithms', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('SELECTED WORK'), findsNothing);
    });
  });

  group('DashedCard', () {
    testWidgets('paints a dashed border with card background', (tester) async {
      await tester.pumpWidget(
        wrap(
          const DashedCard(
            padding: EdgeInsets.all(PortfolioTokens.space4),
            child: Text('Inside'),
          ),
        ),
      );

      expect(find.text('Inside'), findsOneWidget);
      expect(find.byType(DashedBorder), findsOneWidget);
      expect(find.byType(DashedCard), findsOneWidget);

      final border = tester.widget<DashedBorder>(find.byType(DashedBorder));
      expect(border.color, PortfolioColors.dark.border);
      expect(border.radius, PortfolioTokens.radius);
      expect(border.dashLength, PortfolioTokens.dashLength);
    });

    testWidgets('switches to borderHover while pressed when tappable', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          DashedCard(
            onTap: () => taps += 1,
            child: const SizedBox(
              width: 120,
              height: 80,
              child: Center(child: Text('Tap me')),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tap me')),
      );
      await tester.pump();

      var border = tester.widget<DashedBorder>(find.byType(DashedBorder));
      expect(border.color, PortfolioColors.dark.borderHover);

      await gesture.up();
      await tester.pumpAndSettle();

      border = tester.widget<DashedBorder>(find.byType(DashedBorder));
      expect(border.color, PortfolioColors.dark.border);
      expect(taps, 1);
    });
  });
}
