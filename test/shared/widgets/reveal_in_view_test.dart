import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/shared/widgets/reveal_in_view.dart';

void main() {
  double revealOpacity(WidgetTester tester, String text) {
    final matches = tester.widgetList<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
    );
    // When the reveal completes the widget returns the child directly.
    return matches.isEmpty ? 1.0 : matches.first.opacity;
  }

  Widget build() => MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: const [
            SizedBox(height: 1200),
            RevealInView(
              child: SizedBox(height: 100, child: Text('Target')),
            ),
            SizedBox(height: 1200),
          ],
        ),
      ),
    ),
  );

  testWidgets('reveals once scrolled into view', (tester) async {
    await tester.pumpWidget(build());
    await tester.pump(const Duration(milliseconds: 50));
    expect(revealOpacity(tester, 'Target'), 0);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -1000),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 700));
    expect(revealOpacity(tester, 'Target'), 1);
  });

  testWidgets('still triggers after the scroll position is recreated', (
    tester,
  ) async {
    // ScrollableState recreates its ScrollPosition when its dependencies
    // change (MediaQuery changes do this, e.g. Android's zero-width launch
    // frame resolving to the real surface size). The reveal must re-subscribe.
    await tester.pumpWidget(build());
    await tester.pump(const Duration(milliseconds: 50));

    tester.view.devicePixelRatio += 0.5;
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pump();

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -1000),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 700));
    expect(revealOpacity(tester, 'Target'), 1);
  });
}
