import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/skills_data.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/shared/widgets/dashed_card.dart';
import 'package:portfolio/shared/widgets/reveal_in_view.dart';
import 'package:portfolio/shared/widgets/section_heading.dart';

/// Skills & Tooling section, ported from `components/sections/skills.tsx`:
/// heading, a responsive category card grid, and the closing note.
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final width = MediaQuery.sizeOf(context).width;

    final horizontalPadding = width >= PortfolioTokens.bpLarge
        ? rem(32)
        : width >= PortfolioTokens.bpSmall
        ? rem(24)
        : rem(16);
    final verticalPadding = width >= PortfolioTokens.bpLarge
        ? rem(80)
        : rem(64);

    final columns = width >= PortfolioTokens.bpLarge
        ? 3
        : width >= PortfolioTokens.bpSmall
        ? 2
        : 1;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: rem(PortfolioTokens.maxWidth5xl)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RevealInView(
                child: SectionHeading(
                  eyebrow: 'Skills & Tooling',
                  titlePrefix: 'Technical ',
                  titleAccent: 'Toolkit',
                  description:
                      'The technologies I use to design, build, and ship '
                      'full-stack applications.',
                  bottomSpacing: PortfolioTokens.space12,
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final gap = rem(PortfolioTokens.space4);
                  final cardWidth = PortfolioTokens.gridCellWidth(
                    maxWidth: constraints.maxWidth,
                    gap: gap,
                    columns: columns,
                  );

                  // Rows rather than a Wrap so cards in the same row share
                  // the tallest card's height (`h-full` in the site grid).
                  final rows = <Widget>[];
                  for (var start = 0;
                      start < SkillsData.categories.length;
                      start += columns) {
                    final rowEnd = (start + columns).clamp(
                      0,
                      SkillsData.categories.length,
                    );
                    rows.add(
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: rowEnd < SkillsData.categories.length ? gap : 0,
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = start; i < rowEnd; i++) ...[
                                if (i > start) SizedBox(width: gap),
                                SizedBox(
                                  width: cardWidth,
                                  child: RevealInView(
                                    delay: Duration(
                                      milliseconds: 100 + i * 160,
                                    ),
                                    duration:
                                        PortfolioMotion.staggerItemDuration,
                                    offset: 28,
                                    startScale: 0.98,
                                    child: _SkillCategoryCard(
                                      category: SkillsData.categories[i],
                                      index: i,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return Column(children: rows);
                },
              ),
              SizedBox(height: rem(PortfolioTokens.space12)),
              RevealInView(
                delay: const Duration(milliseconds: 200),
                duration: const Duration(milliseconds: 500),
                offset: 16,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontFamily: PortfolioTypography.sansFamily,
                      fontFamilyFallback: PortfolioTypography.sansFallback,
                      fontSize: rem(14),
                      height: 20 / 14,
                      color: colors.mutedForeground,
                    ),
                    children: [
                      const TextSpan(text: 'Always learning — currently deepening '),
                      TextSpan(
                        text: 'full-stack engineering',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: colors.foreground,
                        ),
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'competitive programming',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: colors.foreground,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillCategoryCard extends StatefulWidget {
  const _SkillCategoryCard({required this.category, required this.index});

  final SkillCategory category;
  final int index;

  @override
  State<_SkillCategoryCard> createState() => _SkillCategoryCardState();
}

class _SkillCategoryCardState extends State<_SkillCategoryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final category = widget.category;

    final accentBorder = colors.accentBlue.withValues(alpha: 0.4);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _hovered ? 1 : 0),
      duration: PortfolioMotion.effectiveDuration(
        context,
        const Duration(milliseconds: 200),
      ),
      curve: PortfolioMotion.standardEase,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(0, -rem(4) * t),
        child: child,
      ),
      child: DashedCard(
        onHoverChanged: (hovered) => setState(() => _hovered = hovered),
        child: Padding(
          padding: EdgeInsets.all(rem(PortfolioTokens.space5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: PortfolioMotion.effectiveDuration(
                      context,
                      PortfolioMotion.borderTransition,
                    ),
                    curve: PortfolioMotion.standardEase,
                    width: rem(40),
                    height: rem(40),
                    decoration: BoxDecoration(
                      color: colors.muted.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(
                        rem(PortfolioTokens.radius),
                      ),
                      border: Border.all(
                        color: _hovered ? accentBorder : colors.border,
                      ),
                    ),
                    child: Icon(
                      category.icon,
                      size: rem(20),
                      color: colors.accentBlue,
                    ),
                  ),
                  SizedBox(width: rem(PortfolioTokens.space3)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                category.title,
                                style: TextStyle(
                                  fontFamily: PortfolioTypography.sansFamily,
                                  fontFamilyFallback:
                                      PortfolioTypography.sansFallback,
                                  fontSize: rem(16),
                                  height: 1.25, // leading-tight
                                  fontWeight: FontWeight.w600,
                                  color: colors.foreground,
                                ),
                              ),
                            ),
                            Text(
                              (widget.index + 1).toString().padLeft(2, '0'),
                              style: PortfolioTypography.mono(
                                color: colors.mutedForeground.withValues(
                                  alpha: 0.6,
                                ),
                                fontSize: rem(12),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: rem(2)),
                        Text(
                          category.description,
                          style: TextStyle(
                            fontFamily: PortfolioTypography.sansFamily,
                            fontFamilyFallback: PortfolioTypography.sansFallback,
                            fontSize: rem(12),
                            height: 1.375, // leading-snug
                            color: colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: rem(PortfolioTokens.space4)),
              Container(height: 1, color: colors.border),
              SizedBox(height: rem(PortfolioTokens.space4)),
              Wrap(
                spacing: rem(6),
                runSpacing: rem(6),
                children: [
                  for (final skill in category.skills)
                    _SkillChip(skill: skill, isDark: isDark),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillChip extends StatefulWidget {
  const _SkillChip({required this.skill, required this.isDark});

  final SkillItem skill;
  final bool isDark;

  @override
  State<_SkillChip> createState() => _SkillChipState();
}

class _SkillChipState extends State<_SkillChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final skill = widget.skill;

    final borderColor = _hovered
        ? colors.accentBlue.withValues(alpha: 0.4)
        : colors.border;
    final textColor = _hovered ? colors.foreground : colors.mutedForeground;
    final iconColor = _hovered
        ? (skill.brandColor ?? colors.foreground)
        : colors.mutedForeground.withValues(alpha: 0.7);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: PortfolioMotion.effectiveDuration(
          context,
          PortfolioMotion.hoverTransition,
        ),
        curve: PortfolioMotion.standardEase,
        padding: EdgeInsets.symmetric(
          horizontal: rem(10),
          vertical: rem(4),
        ),
        decoration: BoxDecoration(
          color: colors.muted.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (skill.icon != null) ...[
              Icon(skill.icon, size: rem(14), color: iconColor),
              SizedBox(width: rem(6)),
            ],
            Flexible(
              child: Text(
                skill.name,
                softWrap: true,
                style: PortfolioTypography.mono(
                  color: textColor,
                  fontSize: rem(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
