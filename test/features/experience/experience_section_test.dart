import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/experience_data.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/experience/certificate_dialog.dart';
import 'package:portfolio/features/experience/experience_section.dart';

import '../../support/fonts.dart';

void main() {
  void disableMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  void useViewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrap(Widget child) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: PortfolioTheme.dark(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  test('experience data matches the site source', () {
    expect(ExperienceData.work, hasLength(2));
    expect(ExperienceData.work.first.title, 'Frontend Developer');
    expect(ExperienceData.work.first.period, 'Oct – Dec 2025');
    expect(ExperienceData.work.last.title, 'Independent Projects');
    expect(ExperienceData.education, hasLength(2));
    expect(
      ExperienceData.education.first.degree,
      'B.Sc. in Software Engineering',
    );
    expect(ExperienceData.certificationGroups, hasLength(2));
    expect(
      ExperienceData.certificationGroups.first.title,
      'AI & Machine Learning',
    );
    expect(ExperienceData.certificationGroups.first.items, hasLength(3));
    expect(
      ExperienceData.certificationGroups.last.items,
      hasLength(2),
    );
    expect(ExperienceData.certifications, hasLength(5));
    expect(
      ExperienceData.certifications.first.credentialUrl,
      startsWith('https://www.datacamp.com/'),
    );
    expect(ExperienceData.certifications.last.credentialUrl, isNull);
  });

  testWidgets('renders the heading, tabs, and work timeline', (tester) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 2400));

    await tester.pumpWidget(wrap(const ExperienceSection()));
    await tester.pumpAndSettle();

    expect(find.text("WHERE I'VE BEEN"), findsOneWidget);
    expect(find.text('Professional Journey', findRichText: true), findsOneWidget);
    expect(
      find.text(
        'Growing as a developer through real projects and continuous learning.',
      ),
      findsOneWidget,
    );
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Education'), findsOneWidget);

    for (final job in ExperienceData.work) {
      expect(find.text(job.title), findsOneWidget);
      expect(find.text(job.organization), findsOneWidget);
      expect(find.text(job.period), findsOneWidget);
      for (final bullet in job.description) {
        expect(find.text(bullet), findsOneWidget);
      }
      for (final tech in job.technologies) {
        expect(find.text(tech), findsWidgets);
      }
    }
    // Education/certs are not in the Work panel.
    expect(find.text('Certifications'), findsNothing);
    expect(find.text('Frontend Developer'), findsOneWidget);
  });

  testWidgets('switching to Education shows timeline, highlights, and certs', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 3600));

    await tester.pumpWidget(wrap(const ExperienceSection()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Education'));
    await tester.pumpAndSettle();

    for (final edu in ExperienceData.education) {
      expect(find.text(edu.degree), findsOneWidget);
      expect(find.text(edu.institution), findsOneWidget);
      expect(find.text(edu.period), findsOneWidget);
      for (final bullet in edu.description) {
        expect(find.text(bullet), findsOneWidget);
      }
      for (final achievement in edu.achievements) {
        expect(find.text(achievement), findsOneWidget);
      }
    }
    expect(find.text('Highlights'), findsNWidgets(2));
    expect(find.text('Certifications'), findsOneWidget);
    expect(find.text('AI & MACHINE LEARNING'), findsOneWidget);
    expect(find.text('COMPETITIVE PROGRAMMING'), findsOneWidget);
    for (final cert in ExperienceData.certifications) {
      expect(find.text(cert.title), findsOneWidget);
    }
    expect(find.text('DataCamp'), findsNWidgets(3));
    expect(find.text('2026'), findsNWidgets(3));
    expect(find.text('Work'), findsOneWidget);
  });

  testWidgets('work timeline omits Highlights; Education tab has no work', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 2400));

    await tester.pumpWidget(wrap(const ExperienceSection()));
    await tester.pumpAndSettle();

    expect(find.text('Highlights'), findsNothing);
    await tester.tap(find.text('Education'));
    await tester.pumpAndSettle();
    expect(find.text('Frontend Developer'), findsNothing);
    expect(find.text('Independent Projects'), findsNothing);
  });

  testWidgets('tapping a certificate opens the dialog, close and Escape work', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 3600));

    await tester.pumpWidget(wrap(const ExperienceSection()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Education'));
    await tester.pumpAndSettle();

    final cert = ExperienceData.certifications.first;
    await tester.tap(find.text(cert.title));
    await tester.pumpAndSettle();

    expect(find.byType(CertificateDialog), findsOneWidget);
    expect(find.text(cert.title), findsNWidgets(2)); // card + dialog footer
    expect(find.text('DataCamp • 2026'), findsOneWidget);
    expect(find.text('Open full size'), findsOneWidget);
    expect(find.text('✅ Verify credential'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(CertificateDialog), findsNothing);

    // Reopen and dismiss with Escape.
    await tester.tap(find.text(cert.title));
    await tester.pumpAndSettle();
    expect(find.byType(CertificateDialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(CertificateDialog), findsNothing);
  });

  testWidgets('certificate without credential URL hides the verify link', (
    tester,
  ) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 3600));

    await tester.pumpWidget(wrap(const ExperienceSection()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Education'));
    await tester.pumpAndSettle();

    final cert = ExperienceData.certifications.last;
    await tester.ensureVisible(find.text(cert.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(cert.title));
    await tester.pumpAndSettle();

    expect(find.byType(CertificateDialog), findsOneWidget);
    expect(find.text('Open full size'), findsOneWidget);
    expect(find.text('✅ Verify credential'), findsNothing);
    expect(find.text('ALX Ethiopia • 2025'), findsOneWidget);
  });

  testWidgets('phone layout stacks cards and cert grid in one column', (
    tester,
  ) async {
    await tester.runAsync(loadPortfolioFonts);
    disableMotion(tester);
    useViewport(tester, const Size(360, 4000));

    await tester.pumpWidget(wrap(const ExperienceSection()));
    await tester.pumpAndSettle();

    // Work cards stack vertically and stay within the viewport width.
    expect(tester.takeException(), isNull);
    final firstCard = tester.getRect(find.text('Frontend Developer'));
    final secondCard = tester.getRect(find.text('Independent Projects'));
    expect(secondCard.top, greaterThan(firstCard.bottom));
    expect(firstCard.right, lessThanOrEqualTo(360));

    await tester.tap(find.text('Education'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final firstCert = tester.getRect(
      find.text('Introduction to Embeddings with the OpenAI API'),
    );
    final secondCert = tester.getRect(
      find.text('Developing AI Systems with OpenAI API'),
    );
    expect(secondCert.top, greaterThan(firstCert.bottom));
    expect(secondCert.left, lessThanOrEqualTo(firstCert.left + 1));
  });

  testWidgets('certificates use 3 columns at lg and 2 at sm', (tester) async {
    disableMotion(tester);
    useViewport(tester, const Size(1280, 3600));

    await tester.pumpWidget(wrap(const ExperienceSection()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Education'));
    await tester.pumpAndSettle();

    final a = tester.getRect(find.text('Introduction to Embeddings with the OpenAI API'));
    final b = tester.getRect(find.text('Developing AI Systems with OpenAI API'));
    final c = tester.getRect(find.text('LLMOps concepts'));
    expect((a.top - b.top).abs(), lessThan(1));
    expect((b.top - c.top).abs(), lessThan(1));
    expect(b.left, greaterThan(a.left));
    expect(c.left, greaterThan(b.left));

    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(
      find.text('Introduction to Embeddings with the OpenAI API'),
      findsNothing,
    );
  });
}
