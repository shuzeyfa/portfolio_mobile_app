import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/site_info.dart';
import 'package:portfolio/core/format/number_format.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/features/cp/charts/difficulty_bar_chart.dart';
import 'package:portfolio/features/cp/charts/progress_line_chart.dart';
import 'package:portfolio/features/cp/cp_stats.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';
import 'package:portfolio/shared/widgets/dashed_card.dart';
import 'package:portfolio/shared/widgets/reveal_in_view.dart';
import 'package:portfolio/shared/widgets/section_heading.dart';
import 'package:url_launcher/url_launcher.dart';

/// Competitive Programming section, ported from
/// `components/sections/competitveprogramming.tsx`: stat cards, the two
/// Recharts ports (difficulty bars + cumulative progress line), and profile
/// links.
class CpSection extends StatefulWidget {
  const CpSection({super.key, this.repository});

  /// Shared activity loader; injected in tests.
  final ActivityRepository? repository;

  @override
  State<CpSection> createState() => _CpSectionState();
}

class _CpSectionState extends State<CpSection> {
  late final ActivityRepository _repository =
      widget.repository ?? ActivityRepository();

  PlatformActivity? _codeforces;
  PlatformActivity? _leetcode;

  @override
  void initState() {
    super.initState();
    _load(ActivityPlatform.codeforces).then((data) {
      if (mounted && data != null) setState(() => _codeforces = data);
    });
    _load(ActivityPlatform.leetcode).then((data) {
      if (mounted && data != null) setState(() => _leetcode = data);
    });
  }

  Future<PlatformActivity?> _load(ActivityPlatform platform) async {
    try {
      return await _repository.load(platform);
    } catch (_) {
      return null;
    }
  }

  Future<void> _open(String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open that link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rem = context.rem;
    final width = MediaQuery.sizeOf(context).width;
    final stats = CpStats.merge(codeforces: _codeforces, leetcode: _leetcode);

    final horizontalPadding = width >= PortfolioTokens.bpLarge
        ? rem(32)
        : width >= PortfolioTokens.bpSmall
        ? rem(24)
        : rem(16);

    final statCards = <({IconData icon, String label, String value, String subtitle})>[
      (
        icon: Icons.emoji_events_outlined,
        label: 'Codeforces',
        value: formatCount(stats.cfSolved),
        subtitle: 'Problems solved',
      ),
      (
        icon: Icons.track_changes,
        label: 'LeetCode',
        value: formatCount(stats.lcSolved),
        subtitle: 'Problems solved',
      ),
      (
        icon: Icons.military_tech_outlined,
        label: 'CF Rating',
        value: stats.cfRank,
        subtitle: stats.cfPeakRating != null
            ? '${stats.cfPeakRating} peak'
            : 'Peak rating',
      ),
      (
        icon: Icons.trending_up,
        label: 'Total Solved',
        value: formatCount(stats.totalSolved),
        subtitle: 'Across platforms',
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: rem(80), // py-20
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: rem(PortfolioTokens.maxWidth6xl)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RevealInView(
                child: SectionHeading(
                  eyebrow: 'Competitive Programming',
                  titleAccent: 'Problem Solving',
                  titleSuffix: ' & Algorithms',
                  description:
                      'Consistency, analytical depth, and long-term '
                      'problem-solving discipline.',
                ),
              ),
              _StatCardGrid(stats: statCards),
              SizedBox(height: rem(PortfolioTokens.space12)),
              _ChartCardGrid(
                stats: stats,
                bar: DifficultyBarChart(rows: stats.difficulty),
                line: ProgressLineChart(progress: stats.progress),
              ),
              SizedBox(height: rem(PortfolioTokens.space12)),
              RevealInView(
                delay: const Duration(milliseconds: 200),
                duration: const Duration(milliseconds: 500),
                offset: 24,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: rem(PortfolioTokens.space3),
                  runSpacing: rem(PortfolioTokens.space3),
                  children: [
                    _ProfileButton(
                      label: 'Codeforces Profile',
                      icon: Icons.emoji_events_outlined,
                      primary: true,
                      onTap: () => _open(SiteInfo.codeforcesProfile),
                    ),
                    _ProfileButton(
                      label: 'LeetCode Profile',
                      icon: Icons.track_changes,
                      onTap: () => _open(SiteInfo.leetcodeProfile),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCardGrid extends StatelessWidget {
  const _StatCardGrid({required this.stats});

  final List<({IconData icon, String label, String value, String subtitle})>
  stats;

  @override
  Widget build(BuildContext context) {
    final rem = context.rem;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= PortfolioTokens.bpLarge ? 4 : 2;
    final gap = rem(PortfolioTokens.space4);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = PortfolioTokens.gridCellWidth(
          maxWidth: constraints.maxWidth,
          gap: gap,
          columns: columns,
        );
        final rows = <Widget>[];
        for (var start = 0; start < stats.length; start += columns) {
          final end = (start + columns).clamp(0, stats.length);
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: end < stats.length ? gap : 0),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < end; i++) ...[
                      if (i > start) SizedBox(width: gap),
                      SizedBox(
                        width: cardWidth,
                        child: RevealInView(
                          delay: Duration(milliseconds: 100 + i * 60),
                          duration: PortfolioMotion.staggerItemDuration,
                          offset: 28,
                          startScale: 0.98,
                          child: _StatCard(
                            icon: stats[i].icon,
                            label: stats[i].label,
                            value: stats[i].value,
                            subtitle: stats[i].subtitle,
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
    );
  }
}

class _StatCard extends StatefulWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final accentBorder = colors.accentBlue.withValues(alpha: 0.4);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: _hovered ? 1 : 0),
        duration: PortfolioMotion.effectiveDuration(
          context,
          PortfolioMotion.hoverTransition,
        ),
        curve: PortfolioMotion.standardEase,
        builder: (context, t, child) => Transform.translate(
          offset: Offset(0, -rem(4) * t),
          child: child,
        ),
        child: DashedCard(
          padding: EdgeInsets.all(rem(PortfolioTokens.space5)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: PortfolioMotion.effectiveDuration(
                  context,
                  PortfolioMotion.borderTransition,
                ),
                curve: PortfolioMotion.standardEase,
                width: rem(44),
                height: rem(44),
                margin: EdgeInsets.only(bottom: rem(12)),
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
                  widget.icon,
                  size: rem(20),
                  color: colors.accentBlue,
                ),
              ),
              Text(
                widget.value,
                textAlign: TextAlign.center,
                style: PortfolioTypography.statValue(
                  colors,
                  fontSize: rem(24),
                ),
              ),
              SizedBox(height: rem(2)),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: PortfolioTypography.sansFamily,
                  fontFamilyFallback: PortfolioTypography.sansFallback,
                  fontSize: rem(14),
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                  color: colors.foreground.withValues(alpha: 0.8),
                ),
              ),
              SizedBox(height: rem(2)),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: PortfolioTypography.sansFamily,
                  fontFamilyFallback: PortfolioTypography.sansFallback,
                  fontSize: rem(12),
                  height: 16 / 12,
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartCardGrid extends StatelessWidget {
  const _ChartCardGrid({
    required this.stats,
    required this.bar,
    required this.line,
  });

  final CpStats stats;
  final Widget bar;
  final Widget line;

  @override
  Widget build(BuildContext context) {
    final rem = context.rem;
    final wide =
        MediaQuery.sizeOf(context).width >= PortfolioTokens.bpLarge;

    final barCard = RevealInView(
      delay: const Duration(milliseconds: 100),
      duration: PortfolioMotion.staggerItemDuration,
      offset: 28,
      startScale: 0.98,
      child: _ChartCard(
        title: 'Problems by Difficulty',
        subtitle: 'Codeforces vs LeetCode',
        child: bar,
      ),
    );
    final lineCard = RevealInView(
      delay: const Duration(milliseconds: 160),
      duration: PortfolioMotion.staggerItemDuration,
      offset: 28,
      startScale: 0.98,
      child: _ChartCard(
        title: 'Progress Over Time',
        subtitle: 'Cumulative Codeforces problems solved',
        child: line,
      ),
    );

    if (!wide) {
      return Column(
        children: [
          barCard,
          SizedBox(height: rem(PortfolioTokens.space6)),
          lineCard,
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: barCard),
          SizedBox(width: rem(PortfolioTokens.space6)),
          Expanded(child: lineCard),
        ],
      ),
    );
  }
}

/// shadcn Card on the site: rounded, dashed border, `py-6` vertical padding,
/// `gap-6` between header and content; both padded horizontally by `px-6`.
class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return DashedCard(
      padding: EdgeInsets.symmetric(vertical: rem(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: rem(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: PortfolioTypography.sansFamily,
                    fontFamilyFallback: PortfolioTypography.sansFallback,
                    fontSize: rem(16),
                    height: 24 / 16,
                    fontWeight: FontWeight.w600,
                    color: colors.foreground,
                  ),
                ),
                SizedBox(height: rem(8)),
                Text(
                  subtitle,
                  style: PortfolioTypography.mono(
                    color: colors.mutedForeground,
                    fontSize: rem(12),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: rem(24)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: rem(24)),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// shadcn Button `size="lg"`: `h-10` (rem), `px-4` when it has an icon,
/// `text-sm font-medium`, radius token. Default variant is primary; the
/// LeetCode button is the outline variant (`dark:bg-input/30`).
class _ProfileButton extends StatefulWidget {
  const _ProfileButton({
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
  State<_ProfileButton> createState() => _ProfileButtonState();
}

class _ProfileButtonState extends State<_ProfileButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color background;
    final Color foreground;
    if (widget.primary) {
      background = _hovered
          ? colors.primary.withValues(alpha: 0.9)
          : colors.primary;
      foreground = colors.primaryForeground;
    } else {
      // `dark:bg-input/30` multiplies the token's own alpha (15% → ~4.5%) and
      // `dark:hover:bg-input/50` (~7.5%); light mode has no fill.
      final inputAlpha = colors.input.a;
      background = !isDark
          ? Colors.transparent
          : _hovered
          ? colors.input.withValues(alpha: inputAlpha * 0.5)
          : colors.input.withValues(alpha: inputAlpha * 0.3);
      foreground = colors.foreground;
    }

    final content = AnimatedContainer(
      duration: PortfolioMotion.effectiveDuration(
        context,
        PortfolioMotion.hoverTransition,
      ),
      curve: PortfolioMotion.standardEase,
      height: rem(40),
      padding: EdgeInsets.symmetric(horizontal: rem(16)),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
        border: widget.primary ? null : Border.all(color: colors.border),
        boxShadow: !widget.primary && _focused
            ? [
                BoxShadow(
                  color: colors.ring.withValues(alpha: 0.5),
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: rem(16), color: foreground),
          SizedBox(width: rem(8)),
          Text(
            widget.label,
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

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (value) => setState(() => _hovered = value),
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: content,
      ),
    );
  }
}
