import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';

/// Shared section header: mono eyebrow, title with an accent word, description.
///
/// Matches `components/section-heading.tsx` layout and typography. The entrance
/// fade-up is applied by callers via `RevealInView`, since it depends on the
/// surrounding scroll context.
///
/// rem-derived values (type sizes, description size, spacing) go through
/// `context.rem(...)` so the desktop 0.8 density matches the site.
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    this.eyebrow,
    this.titlePrefix = '',
    required this.titleAccent,
    this.titleSuffix = '',
    this.description,
    this.bottomSpacing = PortfolioTokens.space12,
  });

  /// Small uppercase mono label (`tracking-widest`, accent blue).
  final String? eyebrow;

  /// Plain text before the accent span.
  final String titlePrefix;

  /// Accent-colored word/phrase (`text-blue-600 dark:text-blue-400`).
  final String titleAccent;

  /// Plain text after the accent span.
  final String titleSuffix;

  /// Supporting copy under the title.
  final String? description;

  /// Outer bottom gap (`mb-12` on the web), in rem-derived units.
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final textTheme = Theme.of(context).textTheme;
    final wide =
        MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall;

    final titleStyle = (wide
            ? textTheme.headlineLarge
            : textTheme.headlineMedium)
        ?.copyWith(color: colors.foreground, fontSize: rem(wide ? 36 : 30));

    final descriptionStyle = (wide
            ? textTheme.bodyLarge?.copyWith(fontSize: rem(18))
            : textTheme.bodyLarge?.copyWith(fontSize: rem(16)))
        ?.copyWith(color: colors.mutedForeground);

    return Padding(
      padding: EdgeInsets.only(bottom: rem(bottomSpacing)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: rem(PortfolioTokens.maxWidth2xl)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (eyebrow != null) ...[
              Text(
                eyebrow!.toUpperCase(),
                textAlign: TextAlign.center,
                style: PortfolioTypography.eyebrow(colors).copyWith(
                  fontSize: rem(12),
                  letterSpacing: rem(1.2),
                ),
              ),
              SizedBox(height: rem(PortfolioTokens.space3)),
            ],
            Text.rich(
              TextSpan(
                style: titleStyle,
                children: [
                  if (titlePrefix.isNotEmpty) TextSpan(text: titlePrefix),
                  TextSpan(
                    text: titleAccent,
                    style: TextStyle(color: colors.accentBlue),
                  ),
                  if (titleSuffix.isNotEmpty) TextSpan(text: titleSuffix),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            if (description != null) ...[
              SizedBox(height: rem(PortfolioTokens.space4)),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: descriptionStyle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
