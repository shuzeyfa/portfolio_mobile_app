import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/hero/widgets/live_clock.dart';

void main() {
  test('formats Addis Ababa time as 12-hour HH:MM:SS', () {
    expect(LiveClock.formatTime(DateTime(2026, 1, 1, 0, 5, 9)), '12:05:09 AM');
    expect(LiveClock.formatTime(DateTime(2026, 1, 1, 9, 30, 0)), '09:30:00 AM');
    expect(LiveClock.formatTime(DateTime(2026, 1, 1, 12, 0, 0)), '12:00:00 PM');
    expect(LiveClock.formatTime(DateTime(2026, 1, 1, 13, 4, 5)), '01:04:05 PM');
  });

  testWidgets('clock shows the location, timezone and ticking readout', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PortfolioTheme.dark(),
        home: const Scaffold(body: Center(child: LiveClock())),
      ),
    );
    await tester.pump();

    expect(find.text('ADDIS ABABA'), findsOneWidget);
    expect(find.text('UTC+3'), findsOneWidget);
    expect(find.bySemanticsLabel('Addis Ababa local time'), findsOneWidget);

    // Advance a second; the readout rolls without throwing.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ADDIS ABABA'), findsOneWidget);

    // Dispose so the periodic clock timer is cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
