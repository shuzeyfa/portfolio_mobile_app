import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/projects_data.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/shared/widgets/corner_brackets.dart';
import 'package:portfolio/shared/widgets/dashed_border.dart';
import 'package:portfolio/shared/widgets/reveal_in_view.dart';
import 'package:portfolio/shared/widgets/section_heading.dart';
import 'package:url_launcher/url_launcher.dart';

/// Projects section, ported from `components/sections/projects.tsx`:
/// featured project cards (alternating image side, corner brackets, elevation)
/// and the "More Projects" secondary grid.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  static Future<void> _openLink(BuildContext context, String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open that link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rem = context.rem;
    final width = MediaQuery.sizeOf(context).width;

    final horizontalPadding = width >= PortfolioTokens.bpLarge
        ? rem(32)
        : width >= PortfolioTokens.bpSmall
        ? rem(24)
        : rem(16);
    final verticalPadding = width >= PortfolioTokens.bpLarge
        ? rem(128) // lg:py-32
        : rem(96); // py-24

    final featured = ProjectsData.featured;
    final others = ProjectsData.others;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: rem(PortfolioTokens.maxWidth6xl)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RevealInView(
                child: SectionHeading(
                  eyebrow: 'Selected Work',
                  titlePrefix: 'Featured ',
                  titleAccent: 'Projects',
                  description:
                      "Real-world applications I've designed, built, and shipped.",
                  bottomSpacing: 56, // mb-14
                ),
              ),
              for (var i = 0; i < featured.length; i++) ...[
                if (i > 0) SizedBox(height: rem(PortfolioTokens.space6)),
                RevealInView(
                  delay: Duration(milliseconds: 100 + i * 60),
                  duration: PortfolioMotion.staggerItemDuration,
                  offset: 28,
                  startScale: 0.98,
                  child: _FeaturedProjectCard(
                    project: featured[i],
                    index: i,
                    onOpen: (url) => _openLink(context, url),
                  ),
                ),
              ],
              SizedBox(height: rem(PortfolioTokens.space24)), // mt-24
              const _MoreProjectsDivider(),
              SizedBox(height: rem(32)), // mb-8
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = width >= PortfolioTokens.bpLarge
                      ? 3
                      : width >= PortfolioTokens.bpMedium
                      ? 2
                      : 1;
                  final gap = rem(PortfolioTokens.space6);
                  final cardWidth = PortfolioTokens.gridCellWidth(
                    maxWidth: constraints.maxWidth,
                    gap: gap,
                    columns: columns,
                  );

                  final rows = <Widget>[];
                  for (var start = 0; start < others.length; start += columns) {
                    final rowEnd =
                        (start + columns).clamp(0, others.length);
                    rows.add(
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: rowEnd < others.length ? gap : 0,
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
                                      milliseconds: 100 + (i - start) * 100,
                                    ),
                                    duration: PortfolioMotion.staggerItemDuration,
                                    offset: 28,
                                    startScale: 0.98,
                                    child: _SecondaryProjectCard(
                                      project: others[i],
                                      onOpen: (url) => _openLink(context, url),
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
              SizedBox(height: rem(56)), // mt-14
              RevealInView(
                delay: const Duration(milliseconds: 150),
                duration: const Duration(milliseconds: 500),
                offset: 24,
                child: Center(
                  child: _GithubAllButton(
                    onTap: () =>
                        _openLink(context, 'https://github.com/shuzeyfa/'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Same rule-and-label motif as the hero's "Recent activity" divider.
class _MoreProjectsDivider extends StatelessWidget {
  const _MoreProjectsDivider();

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return Row(
      children: [
        Text(
          'MORE PROJECTS',
          style: PortfolioTypography.dividerLabel(colors),
        ),
        SizedBox(width: rem(PortfolioTokens.space4)),
        Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: PortfolioMotion.effectiveDuration(
              context,
              const Duration(milliseconds: 900),
            ),
            curve: PortfolioMotion.heroRiseCurve,
            builder: (context, t, _) => Transform.scale(
              alignment: Alignment.centerLeft,
              scaleX: t,
              child: Container(height: 1, color: colors.border),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProjectImage extends StatelessWidget {
  const _ProjectImage({
    required this.project,
    required this.height,
    required this.hovered,
    this.scrimAlpha = 0.25,
  });

  final Project project;
  final double height;
  final bool hovered;
  final double scrimAlpha;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;

    return ClipRRect(
      borderRadius: BorderRadius.zero,
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // `object-cover` + `group-hover:scale-[1.06]` over 700ms.
            // Decoded at display width; the source assets are ~1920px wide.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: hovered ? 1.06 : 1),
              duration: PortfolioMotion.effectiveDuration(
                context,
                const Duration(milliseconds: 700),
              ),
              curve: Curves.easeOut,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: child,
              ),
              child: Image.asset(
                project.image,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                cacheWidth: 1200,
                errorBuilder: (context, error, stack) => ColoredBox(
                  color: colors.muted,
                  child: SizedBox.expand(),
                ),
                semanticLabel: 'Screenshot of ${project.title}',
              ),
            ),
            // Scrim (`bg-linear-to-t from-background/25 to-transparent`).
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    colors.background.withValues(alpha: scrimAlpha),
                    colors.background.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedProjectCard extends StatefulWidget {
  const _FeaturedProjectCard({
    required this.project,
    required this.index,
    required this.onOpen,
  });

  final Project project;
  final int index;
  final ValueChanged<String> onOpen;

  @override
  State<_FeaturedProjectCard> createState() => _FeaturedProjectCardState();
}

class _FeaturedProjectCardState extends State<_FeaturedProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final wide = MediaQuery.sizeOf(context).width >= PortfolioTokens.bpMedium;
    final project = widget.project;

    final imageOnRight = wide && widget.index.isOdd;

    // Card: `shadow-sm` at rest → `hover:shadow-2xl`; 24px (`py-6`) vertical
    // padding comes from the shadcn Card defaults, and the image/content grid
    // spans full width inside it.
    final shadow = [
      BoxShadow(
        color: Colors.black.withValues(alpha: _hovered ? 0.25 : 0.05),
        offset: Offset(0, _hovered ? 25 : 1),
        blurRadius: _hovered ? 50 : 2,
        spreadRadius: _hovered ? -12 : 0,
      ),
    ];

    final imagePanel = _ProjectImage(
      project: project,
      height: wide ? double.infinity : rem(256), // min-h-64 on mobile
      hovered: _hovered,
      scrimAlpha: 0.25,
    );

    final content = _FeaturedContent(
      project: project,
      index: widget.index,
      hovered: _hovered,
      onOpen: widget.onOpen,
    );

    final media = wide
        ? [
            if (imageOnRight) ...[
              Expanded(child: content),
              Expanded(child: imagePanel),
            ] else ...[
              Expanded(child: imagePanel),
              Expanded(child: content),
            ],
          ]
        : [
            SizedBox(height: rem(256), child: imagePanel),
            content,
          ];

    final grid = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: media,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: media,
          );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: _hovered ? 1 : 0),
            duration: PortfolioMotion.effectiveDuration(
              context,
              PortfolioMotion.borderTransition,
            ),
            curve: PortfolioMotion.easeOut,
            builder: (context, t, child) => Container(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(
                  rem(PortfolioTokens.radius),
                ),
                boxShadow: shadow,
              ),
              child: DashedBorder(
                color: Color.lerp(colors.border, colors.borderHover, t)!,
                radius: rem(PortfolioTokens.radius),
                child: child!,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: rem(24)),
                child: IntrinsicHeight(child: grid),
              ),
            ),
          ),
          Positioned(
            left: -1,
            top: -1,
            right: -1,
            bottom: -1,
            child: CornerBrackets(
              size: rem(PortfolioTokens.cornerTickSize),
              color: _hovered
                  ? colors.accentBlueHover
                  : colors.mutedForeground.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedContent extends StatelessWidget {
  const _FeaturedContent({
    required this.project,
    required this.index,
    required this.hovered,
    required this.onOpen,
  });

  final Project project;
  final int index;
  final bool hovered;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= PortfolioTokens.bpLarge
        ? rem(40)
        : width >= PortfolioTokens.bpSmall
        ? rem(32)
        : rem(24);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Text(
                'FEATURED',
                style: PortfolioTypography.mono(
                  color: colors.accentBlue,
                  fontSize: rem(11),
                  letterSpacing: rem(1.98), // tracking-[0.18em]
                ),
              ),
              SizedBox(width: rem(12)),
              Container(width: rem(24), height: 1, color: colors.border),
              SizedBox(width: rem(12)),
              Text(
                (index + 1).toString().padLeft(2, '0'),
                style: PortfolioTypography.mono(
                  color: colors.mutedForeground,
                  fontSize: rem(11),
                  letterSpacing: rem(1.98),
                ),
              ),
            ],
          ),
          SizedBox(height: rem(16)),
          Text(
            project.title,
            style: TextStyle(
              fontFamily: PortfolioTypography.sansFamily,
              fontFamilyFallback: PortfolioTypography.sansFallback,
              fontSize: rem(24),
              height: 32 / 24,
              fontWeight: FontWeight.w600,
              letterSpacing: rem(-0.6), // tracking-tight (-0.025em)
              color: hovered ? colors.accentBlue : colors.foreground,
            ),
          ),
          SizedBox(height: rem(16)),
          Text(
            project.description,
            style: TextStyle(
              fontFamily: PortfolioTypography.sansFamily,
              fontFamilyFallback: PortfolioTypography.sansFallback,
              fontSize: rem(16),
              height: 26 / 16, // leading-relaxed
              color: colors.mutedForeground,
            ),
          ),
          SizedBox(height: rem(16)),
          Wrap(
            spacing: rem(6),
            runSpacing: rem(6),
            children: [
              for (final tag in project.tags)
                _TagChip(label: tag, fontSize: rem(12)),
            ],
          ),
          SizedBox(height: rem(16)),
          Wrap(
            spacing: rem(10),
            runSpacing: rem(10),
            children: [
              _ProjectButton(
                label: 'Live Demo',
                icon: Icons.open_in_new,
                primary: true,
                onTap: () => onOpen(project.demo),
              ),
              if (project.githubBackend != null) ...[
                _ProjectButton(
                  label: 'Frontend',
                  icon: Icons.code,
                  onTap: () => onOpen(project.github!),
                ),
                _ProjectButton(
                  label: 'Backend',
                  icon: Icons.code,
                  onTap: () => onOpen(project.githubBackend!),
                ),
              ] else if (project.github != null)
                _ProjectButton(
                  label: 'Code',
                  icon: Icons.code,
                  onTap: () => onOpen(project.github!),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SecondaryProjectCard extends StatefulWidget {
  const _SecondaryProjectCard({required this.project, required this.onOpen});

  final Project project;
  final ValueChanged<String> onOpen;

  @override
  State<_SecondaryProjectCard> createState() => _SecondaryProjectCardState();
}

class _SecondaryProjectCardState extends State<_SecondaryProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final project = widget.project;
    final visibleTags = project.tags.take(4).toList();
    final extraTags = project.tags.length - visibleTags.length;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: _hovered ? 1 : 0),
        duration: PortfolioMotion.effectiveDuration(
          context,
          PortfolioMotion.borderTransition,
        ),
        curve: PortfolioMotion.easeOut,
        builder: (context, t, child) => Container(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      offset: const Offset(0, 10),
                      blurRadius: 15,
                      spreadRadius: -3,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      offset: const Offset(0, 4),
                      blurRadius: 6,
                      spreadRadius: -4,
                    ),
                  ]
                : null,
          ),
          child: DashedBorder(
            color: Color.lerp(colors.border, colors.borderHover, t)!,
            radius: rem(PortfolioTokens.radius),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: rem(24)),
                child: child,
              ),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // aspect-16/10 image panel
            AspectRatio(
              aspectRatio: 16 / 10,
              child: _ProjectImage(
                project: project,
                height: double.infinity,
                hovered: _hovered,
                scrimAlpha: 0.30,
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(rem(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: TextStyle(
                        fontFamily: PortfolioTypography.sansFamily,
                        fontFamilyFallback: PortfolioTypography.sansFallback,
                        fontSize: rem(18),
                        height: 28 / 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: rem(-0.45), // tracking-tight
                        color: _hovered
                            ? colors.accentBlue
                            : colors.foreground,
                      ),
                    ),
                    SizedBox(height: rem(12)),
                    Expanded(
                      child: Text(
                        project.description,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: PortfolioTypography.sansFamily,
                          fontFamilyFallback: PortfolioTypography.sansFallback,
                          fontSize: rem(14),
                          height: 22.75 / 14, // leading-relaxed @ text-sm
                          color: colors.mutedForeground,
                        ),
                      ),
                    ),
                    SizedBox(height: rem(12)),
                    Wrap(
                      spacing: rem(6),
                      runSpacing: rem(6),
                      children: [
                        for (final tag in visibleTags)
                          _TagChip(
                            label: tag,
                            fontSize: rem(11),
                            verticalPad: rem(2),
                            horizontalPad: rem(8),
                          ),
                        if (extraTags > 0)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: rem(4),
                              vertical: rem(2),
                            ),
                            child: Text(
                              '+$extraTags',
                              style: PortfolioTypography.mono(
                                color: colors.mutedForeground.withValues(
                                  alpha: 0.7,
                                ),
                                fontSize: rem(11),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: rem(12)),
                    Divider(height: 1, color: colors.border),
                    SizedBox(height: rem(12)),
                    Row(
                      children: [
                        _TextLink(
                          label: 'Demo',
                          icon: Icons.open_in_new,
                          onTap: () => widget.onOpen(project.demo),
                        ),
                        if (project.github != null) ...[
                          SizedBox(width: rem(16)),
                          _TextLink(
                            label: 'Code',
                            icon: Icons.code,
                            muted: true,
                            onTap: () => widget.onOpen(project.github!),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.fontSize,
    this.verticalPad = 4,
    this.horizontalPad = 10,
  });

  final String label;
  final double fontSize;
  final double verticalPad;
  final double horizontalPad;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: rem(horizontalPad),
        vertical: rem(verticalPad),
      ),
      decoration: BoxDecoration(
        color: colors.muted.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        label,
        style: PortfolioTypography.mono(
          color: colors.mutedForeground,
          fontSize: fontSize,
        ),
      ),
    );
  }
}

/// shadcn Button defaults: `size="sm"` = 32px tall, `px-3` (with svg `px-2.5`),
/// 14px medium text, 4px radius. Default variant is `bg-primary
/// text-primary-foreground`; outline is transparent with a border.
class _ProjectButton extends StatelessWidget {
  const _ProjectButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return _Pressable(
      onTap: onTap,
      builder: (context, hovered) {
        final background = primary
            ? (hovered
                ? colors.primary.withValues(alpha: 0.9)
                : colors.primary)
            : const Color(0x00000000);
        final foreground = primary
            ? colors.primaryForeground
            : colors.foreground;

        return AnimatedContainer(
          duration: PortfolioMotion.effectiveDuration(
            context,
            PortfolioMotion.hoverTransition,
          ),
          curve: PortfolioMotion.standardEase,
          height: rem(32),
          padding: EdgeInsets.symmetric(horizontal: rem(10)),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
            border: primary ? null : Border.all(color: colors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: rem(16), color: foreground),
              SizedBox(width: rem(6)),
              Text(
                label,
                style: TextStyle(
                  fontFamily: PortfolioTypography.sansFamily,
                  fontFamilyFallback: PortfolioTypography.sansFallback,
                  fontSize: rem(14),
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TextLink extends StatefulWidget {
  const _TextLink({
    required this.label,
    required this.icon,
    required this.onTap,
    this.muted = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool muted;

  @override
  State<_TextLink> createState() => _TextLinkState();
}

class _TextLinkState extends State<_TextLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final color = widget.muted
        ? (_hovered ? colors.foreground : colors.mutedForeground)
        : (_hovered ? colors.accentBlue : colors.foreground);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, size: rem(16), color: color),
            SizedBox(width: rem(6)),
            Text(
              widget.label,
              style: TextStyle(
                fontFamily: PortfolioTypography.sansFamily,
                fontFamilyFallback: PortfolioTypography.sansFallback,
                fontSize: rem(14),
                height: 20 / 14,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GithubAllButton extends StatefulWidget {
  const _GithubAllButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_GithubAllButton> createState() => _GithubAllButtonState();
}

class _GithubAllButtonState extends State<_GithubAllButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: PortfolioMotion.effectiveDuration(
            context,
            PortfolioMotion.hoverTransition,
          ),
          curve: PortfolioMotion.standardEase,
          constraints: BoxConstraints(minHeight: rem(40)),
          padding: EdgeInsets.symmetric(
            horizontal: rem(25.6),
            vertical: rem(8),
          ),
          decoration: BoxDecoration(
            color: _hovered
                ? colors.accent
                : Colors.transparent,
            borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  'View all projects on GitHub',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: PortfolioTypography.sansFamily,
                    fontFamilyFallback: PortfolioTypography.sansFallback,
                    fontSize: rem(14),
                    height: 20 / 14,
                    fontWeight: FontWeight.w500,
                    color: colors.foreground,
                  ),
                ),
              ),
              SizedBox(width: rem(8)),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _hovered ? 1 : 0),
                duration: PortfolioMotion.effectiveDuration(
                  context,
                  PortfolioMotion.hoverTransition,
                ),
                builder: (context, t, child) => Transform.translate(
                  offset: Offset(rem(2) * t, 0),
                  child: child,
                ),
                child: Icon(
                  Icons.arrow_forward,
                  size: rem(16),
                  color: colors.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _HoverBuilder = Widget Function(BuildContext context, bool hovered);

class _Pressable extends StatefulWidget {
  const _Pressable({required this.onTap, required this.builder});

  final VoidCallback onTap;
  final _HoverBuilder builder;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: widget.builder(context, _hovered),
      ),
    );
  }
}
