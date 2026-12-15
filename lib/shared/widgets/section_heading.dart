import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';

/// Shared section header: mono eyebrow, title with an accent word, description.
///
/// Matches `components/section-heading.tsx` layout and typography. Entrance
/// motion (`fadeUp` / while-in-view) is intentionally deferred until sections
/// are wired — this step is structure and tokens only.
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

  /// Outer bottom gap (`mb-12` on the web).
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final textTheme = Theme.of(context).textTheme;
    final wide =
        MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall;

    final titleStyle = (wide
            ? textTheme.headlineLarge
            : textTheme.headlineMedium)
        ?.copyWith(color: colors.foreground);

    final descriptionStyle = (wide
            ? textTheme.bodyLarge?.copyWith(fontSize: 18)
            : textTheme.bodyLarge)
        ?.copyWith(color: colors.mutedForeground);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: PortfolioTokens.maxWidth2xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (eyebrow != null) ...[
              Text(
                eyebrow!.toUpperCase(),
                textAlign: TextAlign.center,
                style: PortfolioTypography.eyebrow(colors),
              ),
              const SizedBox(height: PortfolioTokens.space3),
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
              const SizedBox(height: PortfolioTokens.space4),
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
