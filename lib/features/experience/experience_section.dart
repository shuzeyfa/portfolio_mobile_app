import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/experience_data.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/features/experience/certificate_dialog.dart';
import 'package:portfolio/shared/widgets/dashed_border.dart';
import 'package:portfolio/shared/widgets/reveal_in_view.dart';
import 'package:portfolio/shared/widgets/section_heading.dart';

/// Experience section, ported from `components/sections/experience.tsx`:
/// Work / Education tab switcher, vertical timelines, and grouped
/// certifications with a lightbox dialog.
class ExperienceSection extends StatefulWidget {
  const ExperienceSection({super.key});

  @override
  State<ExperienceSection> createState() => _ExperienceSectionState();
}

enum _ExperienceTab { work, education }

class _ExperienceSectionState extends State<ExperienceSection> {
  _ExperienceTab _active = _ExperienceTab.work;

  Future<void> _openCert(Certification cert) async {
    final reduce = PortfolioMotion.reduceMotion(context);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: reduce ? Duration.zero : const Duration(milliseconds: 200),
      pageBuilder: (dialogContext, animation, secondaryAnimation) =>
          CertificateDialog(
            cert: cert,
            onClose: () => Navigator.of(dialogContext).pop(),
          ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: PortfolioMotion.easeOut,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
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

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: rem(80), // py-20
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: rem(PortfolioTokens.maxWidth4xl)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const RevealInView(
                child: SectionHeading(
                  eyebrow: "Where I've Been",
                  titlePrefix: 'Professional ',
                  titleAccent: 'Journey',
                  description:
                      'Growing as a developer through real projects and '
                      'continuous learning.',
                ),
              ),
              _TabSwitcher(
                active: _active,
                onChanged: (tab) => setState(() => _active = tab),
              ),
              SizedBox(height: rem(PortfolioTokens.space12)), // mb-12
              _PanelSwitcher(
                active: _active,
                builder: (tab) => tab == _ExperienceTab.work
                    ? const _WorkPanel()
                    : _EducationPanel(onOpenCert: _openCert),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sequential tab-panel swap matching `AnimatePresence mode="wait"`: the
/// outgoing panel fades out and lifts 8px (300ms) before the incoming panel
/// fades in from 12px below (300ms), both on `easeInOut`.
class _PanelSwitcher extends StatefulWidget {
  const _PanelSwitcher({required this.active, required this.builder});

  final _ExperienceTab active;
  final Widget Function(_ExperienceTab tab) builder;

  @override
  State<_PanelSwitcher> createState() => _PanelSwitcherState();
}

class _PanelSwitcherState extends State<_PanelSwitcher>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 300);

  late _ExperienceTab _shown = widget.active;
  bool _exiting = false;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
    value: 1,
  )..addStatusListener(_onStatus);

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_exiting) return;
    // Reset to the enter start frame before swapping so the incoming panel
    // never paints one settled frame between exit and enter.
    _controller.value = 0;
    setState(() {
      _shown = widget.active;
      _exiting = false;
    });
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant _PanelSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == _shown && !_exiting) return;

    if (PortfolioMotion.reduceMotion(context)) {
      _controller.value = 1;
      _shown = widget.active;
      _exiting = false;
      return;
    }

    // If the incoming tab changed mid-exit, keep exiting; `_shown` picks up the
    // latest `widget.active` when the exit completes.
    if (_exiting) return;
    _exiting = true;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        final opacity = _exiting ? 1 - t : t;
        final dy = _exiting ? -8 * t : 12 * (1 - t);
        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: widget.builder(_shown),
          ),
        );
      },
    );
  }
}

class _TabSwitcher extends StatelessWidget {
  const _TabSwitcher({required this.active, required this.onChanged});

  final _ExperienceTab active;
  final ValueChanged<_ExperienceTab> onChanged;

  static const List<({_ExperienceTab id, String label, IconData icon})> _tabs = [
    (id: _ExperienceTab.work, label: 'Work', icon: Icons.work_outline),
    (
      id: _ExperienceTab.education,
      label: 'Education',
      icon: Icons.school_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final padding = rem(4);
    final border = PortfolioTokens.borderWidth;
    final radius = rem(PortfolioTokens.radius);

    final tabStyle = TextStyle(
      fontFamily: PortfolioTypography.sansFamily,
      fontFamilyFallback: PortfolioTypography.sansFallback,
      fontSize: rem(14),
      height: 20 / 14,
      fontWeight: FontWeight.w500,
    );

    final widths = [
      for (final tab in _tabs)
        rem(24) * 2 +
            rem(16) +
            rem(8) +
            _measureText(context, tab.label, tabStyle),
    ];

    final activeIndex = _tabs.indexWhere((t) => t.id == active);
    final edge = padding + border;
    var indicatorLeft = edge;
    for (var i = 0; i < activeIndex; i++) {
      indicatorLeft += widths[i];
    }
    final totalWidth =
        widths.fold<double>(0, (sum, width) => sum + width) + edge * 2;
    // `py-2.5` + `text-sm`: the inline-flex label sits on the text baseline,
    // adding the font descender (~15% of the 20px line box) — 43px at 16px root.
    final tabHeight = rem(43);

    return Center(
      child: SizedBox(
        height: tabHeight + edge * 2,
        child: OverflowBox(
          maxWidth: double.infinity,
          alignment: Alignment.center,
          child: SizedBox(
            width: totalWidth,
            height: tabHeight + edge * 2,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.muted.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(color: colors.border),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: PortfolioMotion.effectiveDuration(
                    context,
                    const Duration(milliseconds: 250),
                  ),
                  curve: PortfolioMotion.easeOut,
                  left: indicatorLeft,
                  top: edge,
                  width: widths[activeIndex],
                  height: tabHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.1),
                          offset: Offset(0, 1),
                          blurRadius: 3,
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.1),
                          offset: Offset(0, 1),
                          blurRadius: 2,
                          spreadRadius: -1,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: edge,
                  top: edge,
                  child: Row(
                    children: [
                      for (var i = 0; i < _tabs.length; i++)
                        _TabButton(
                          label: _tabs[i].label,
                          icon: _tabs[i].icon,
                          width: widths[i],
                          height: tabHeight,
                          selected: _tabs[i].id == active,
                          onTap: () => onChanged(_tabs[i].id),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static double _measureText(
    BuildContext context,
    String text,
    TextStyle style,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return painter.width;
  }
}

class _TabButton extends StatefulWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.width,
    required this.height,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final double width;
  final double height;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final color = widget.selected || _hovered || _focused
        ? colors.foreground
        : colors.mutedForeground;

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: FocusableActionDetector(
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
          child: AnimatedContainer(
            duration: PortfolioMotion.effectiveDuration(
              context,
              PortfolioMotion.hoverTransition,
            ),
            width: widget.width,
            height: widget.height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
              border: _focused
                  ? Border.all(
                      color: colors.ring.withValues(alpha: 0.5),
                      width: 2,
                    )
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: rem(16), color: color),
                SizedBox(width: rem(8)),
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
        ),
      ),
    );
  }
}

class _WorkPanel extends StatelessWidget {
  const _WorkPanel();

  @override
  Widget build(BuildContext context) {
    return _Timeline(
      children: [
        for (var i = 0; i < ExperienceData.work.length; i++)
          _TimelineEntry(
            index: i,
            child: _EntryCard(
              headerBuilder: (hovered) => _EntryHeader(
                title: ExperienceData.work[i].title,
                subtitle: ExperienceData.work[i].organization,
                location: ExperienceData.work[i].location,
                period: ExperienceData.work[i].period,
                hovered: hovered,
              ),
              children: [
                _BulletList(items: ExperienceData.work[i].description),
                _TechChips(items: ExperienceData.work[i].technologies),
              ],
            ),
          ),
      ],
    );
  }
}

class _EducationPanel extends StatelessWidget {
  const _EducationPanel({required this.onOpenCert});

  final ValueChanged<Certification> onOpenCert;

  @override
  Widget build(BuildContext context) {
    final rem = context.rem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Timeline(
          children: [
            for (var i = 0; i < ExperienceData.education.length; i++)
              _TimelineEntry(
                index: i,
                child: _EntryCard(
                  headerBuilder: (hovered) => _EntryHeader(
                    title: ExperienceData.education[i].degree,
                    subtitle: ExperienceData.education[i].institution,
                    location: ExperienceData.education[i].location,
                    period: ExperienceData.education[i].period,
                    hovered: hovered,
                  ),
                  children: [
                    _BulletList(items: ExperienceData.education[i].description),
                    if (ExperienceData.education[i].achievements.isNotEmpty)
                      _HighlightsBox(
                        items: ExperienceData.education[i].achievements,
                      ),
                  ],
                ),
              ),
          ],
        ),
        SizedBox(height: rem(64)), // mt-16
        const _CertificationsHeader(),
        SizedBox(height: rem(32)), // mb-8
        for (var g = 0; g < ExperienceData.certificationGroups.length; g++) ...[
          if (g > 0) SizedBox(height: rem(40)), // mb-10 on previous group
          _CertificationGroupBlock(
            group: ExperienceData.certificationGroups[g],
            onOpenCert: onOpenCert,
          ),
        ],
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return Padding(
      padding: EdgeInsets.only(left: rem(12)), // ml-3
      // Container applies the decoration's border width as layout padding, so
      // the 1px spine occupies space like CSS `border-l`.
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: colors.border, width: 1),
          ),
        ),
        padding: EdgeInsets.only(left: rem(32)), // pl-8
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(height: rem(24)), // space-y-6
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final nodeSize = rem(12);

    return RevealInView(
      delay: Duration(milliseconds: 100 + index * 60),
      duration: PortfolioMotion.staggerItemDuration,
      offset: 28,
      startScale: 0.98,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Node: -left-8 -translate-x-1/2 top-7 (28px), 12px circle with a
          // 2px blue ring and background-colored fill.
          Positioned(
            left: -rem(32) - nodeSize / 2,
            top: rem(28),
            child: Container(
              width: nodeSize,
              height: nodeSize,
              decoration: BoxDecoration(
                color: colors.background,
                shape: BoxShape.circle,
                border: Border.all(color: colors.accentBlue, width: 2),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// shadcn Card on the site (`py-6`) holding a `p-6 sm:p-7` flex column with
/// `gap-5` between header, bullets, and chips/highlights.
class _EntryCard extends StatefulWidget {
  const _EntryCard({required this.headerBuilder, required this.children});

  final Widget Function(bool hovered) headerBuilder;
  final List<Widget> children;

  @override
  State<_EntryCard> createState() => _EntryCardState();
}

class _EntryCardState extends State<_EntryCard> {
  bool _hovered = false;

  static const List<BoxShadow> _shadowSm = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: -1,
    ),
  ];
  static const List<BoxShadow> _shadowLg = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final wide = MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall;
    final padding = rem(wide ? 28 : 24); // p-6 sm:p-7

    final shadow = _hovered ? _shadowLg : _shadowSm;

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
            boxShadow: shadow,
          ),
          child: DashedBorder(
            color: Color.lerp(colors.border, colors.borderHover, t)!,
            radius: rem(PortfolioTokens.radius),
            child: child!,
          ),
        ),
        child: Padding(
          // Inset for the 1px border (CSS border-box content area).
          padding: EdgeInsets.all(PortfolioTokens.borderWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: rem(24), // Card py-6
            ),
            child: Padding(
              padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                widget.headerBuilder(_hovered),
                for (final child in widget.children) ...[
                  SizedBox(height: rem(20)), // gap-5
                  child,
                ],
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _EntryHeader extends StatelessWidget {
  const _EntryHeader({
    required this.title,
    required this.subtitle,
    required this.location,
    required this.period,
    required this.hovered,
  });

  final String title;
  final String subtitle;
  final String location;
  final String period;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final wide = MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: PortfolioTypography.sansFamily,
            fontFamilyFallback: PortfolioTypography.sansFallback,
            fontSize: rem(20),
            height: 28 / 20,
            fontWeight: FontWeight.w600,
            letterSpacing: rem(-0.5), // tracking-tight
            color: hovered ? colors.accentBlue : colors.foreground,
          ),
        ),
        SizedBox(height: rem(4)), // mt-1
        Text(
          subtitle,
          style: TextStyle(
            fontFamily: PortfolioTypography.sansFamily,
            fontFamilyFallback: PortfolioTypography.sansFallback,
            fontSize: rem(16),
            height: 24 / 16,
            fontWeight: FontWeight.w500,
            color: colors.foreground.withValues(alpha: 0.8),
          ),
        ),
        Text(
          location,
          style: TextStyle(
            fontFamily: PortfolioTypography.sansFamily,
            fontFamilyFallback: PortfolioTypography.sansFallback,
            fontSize: rem(14),
            height: 20 / 14,
            color: colors.mutedForeground,
          ),
        ),
      ],
    );

    final periodRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: rem(14),
          color: colors.mutedForeground,
        ),
        SizedBox(width: rem(6)),
        Text(
          period,
          style: PortfolioTypography.mono(
            color: colors.mutedForeground,
            fontSize: rem(12),
            height: 16 / 12,
          ),
        ),
      ],
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          SizedBox(height: rem(4)), // gap-1
          periodRow,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: titleBlock),
        SizedBox(width: rem(8)),
        periodRow,
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(height: rem(8)), // space-y-2
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: rem(6)), // mt-1.5
                child: Container(
                  width: rem(6),
                  height: rem(6),
                  decoration: BoxDecoration(
                    color: colors.accentBlue,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(width: rem(10)), // gap-2.5
              Expanded(
                child: Text(
                  items[i],
                  style: TextStyle(
                    fontFamily: PortfolioTypography.sansFamily,
                    fontFamilyFallback: PortfolioTypography.sansFallback,
                    fontSize: rem(14),
                    height: 1.625, // leading-relaxed
                    color: colors.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TechChips extends StatelessWidget {
  const _TechChips({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return Wrap(
      spacing: rem(6),
      runSpacing: rem(6),
      children: [
        for (final tech in items)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: rem(10),
              vertical: rem(4),
            ),
            decoration: BoxDecoration(
              color: colors.muted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              tech,
              style: PortfolioTypography.mono(
                color: colors.mutedForeground,
                fontSize: rem(12),
                height: 16 / 12,
              ),
            ),
          ),
      ],
    );
  }
}

class _HighlightsBox extends StatelessWidget {
  const _HighlightsBox({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return Container(
      padding: EdgeInsets.all(rem(16)), // p-4
      decoration: BoxDecoration(
        color: colors.muted.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.emoji_events_outlined,
                size: rem(16),
                color: colors.accentBlue,
              ),
              SizedBox(width: rem(8)),
              Text(
                'Highlights',
                style: TextStyle(
                  fontFamily: PortfolioTypography.sansFamily,
                  fontFamilyFallback: PortfolioTypography.sansFallback,
                  fontSize: rem(14),
                  height: 20 / 14,
                  fontWeight: FontWeight.w600,
                  color: colors.foreground,
                ),
              ),
            ],
          ),
          SizedBox(height: rem(12)), // mb-3
          _BulletList(items: items),
        ],
      ),
    );
  }
}

class _CertificationsHeader extends StatelessWidget {
  const _CertificationsHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return Row(
      children: [
        Icon(Icons.emoji_events_outlined, size: rem(20), color: colors.accentBlue),
        SizedBox(width: rem(12)),
        Text(
          'Certifications',
          style: TextStyle(
            fontFamily: PortfolioTypography.sansFamily,
            fontFamilyFallback: PortfolioTypography.sansFallback,
            fontSize: rem(18),
            height: 28 / 18,
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
      ],
    );
  }
}

class _CertificationGroupBlock extends StatelessWidget {
  const _CertificationGroupBlock({
    required this.group,
    required this.onOpenCert,
  });

  final CertificationGroup group;
  final ValueChanged<Certification> onOpenCert;

  @override
  Widget build(BuildContext context) {
    final rem = context.rem;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= PortfolioTokens.bpLarge
        ? 3
        : width >= PortfolioTokens.bpSmall
        ? 2
        : 1;
    final gap = rem(16); // gap-4

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              group.title.toUpperCase(),
              style: PortfolioTypography.mono(
                color: PortfolioPalette.fromBlue, // text-FromBlue
                fontSize: rem(14),
                height: 20 / 14,
                letterSpacing: rem(1.4), // tracking-widest
              ),
            ),
          ],
        ),
        SizedBox(height: rem(16)), // mb-4
        LayoutBuilder(
          builder: (context, constraints) {
            final cellWidth = PortfolioTokens.gridCellWidth(
              maxWidth: constraints.maxWidth,
              gap: gap,
              columns: columns,
            );
            final rows = <Widget>[];
            for (var start = 0; start < group.items.length; start += columns) {
              final end = (start + columns).clamp(0, group.items.length);
              rows.add(
                Padding(
                  padding: EdgeInsets.only(
                    bottom: end < group.items.length ? gap : 0,
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = start; i < end; i++) ...[
                          if (i > start) SizedBox(width: gap),
                          SizedBox(
                            width: cellWidth,
                            child: RevealInView(
                              delay: Duration(
                                milliseconds: 100 + (i - start) * 100,
                              ),
                              duration: PortfolioMotion.staggerItemDuration,
                              offset: 28,
                              startScale: 0.98,
                              child: _CertificationCard(
                                cert: group.items[i],
                                onTap: () => onOpenCert(group.items[i]),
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
      ],
    );
  }
}

class _CertificationCard extends StatefulWidget {
  const _CertificationCard({required this.cert, required this.onTap});

  final Certification cert;
  final VoidCallback onTap;

  @override
  State<_CertificationCard> createState() => _CertificationCardState();
}

class _CertificationCardState extends State<_CertificationCard> {
  bool _hovered = false;
  bool _focused = false;

  static const List<BoxShadow> _shadowSm = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: -1,
    ),
  ];
  static const List<BoxShadow> _shadowLg = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    final shadow = _hovered ? _shadowLg : _shadowSm;

    final content = Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
        boxShadow: shadow,
      ),
      child: DashedBorder(
        color: _hovered ? colors.borderHover : colors.border,
        radius: rem(PortfolioTokens.radius),
        child: Padding(
          padding: EdgeInsets.all(PortfolioTokens.borderWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: rem(24)), // Card py-6
            child: Padding(
              padding: EdgeInsets.all(rem(20)), // p-5
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.cert.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: PortfolioTypography.sansFamily,
                          fontFamilyFallback: PortfolioTypography.sansFallback,
                          fontSize: rem(16),
                          height: 1.375, // leading-snug
                          fontWeight: FontWeight.w500,
                          color: _hovered ? colors.accentBlue : colors.foreground,
                        ),
                      ),
                      SizedBox(height: rem(8)), // mt-2
                      Text(
                        widget.cert.issuer,
                        style: TextStyle(
                          fontFamily: PortfolioTypography.sansFamily,
                          fontFamilyFallback: PortfolioTypography.sansFallback,
                          fontSize: rem(14),
                          height: 20 / 14,
                          color: colors.mutedForeground,
                        ),
                      ),
                      SizedBox(height: rem(2)), // mt-0.5
                      Text(
                        widget.cert.date,
                        style: PortfolioTypography.mono(
                          color: colors.mutedForeground.withValues(alpha: 0.7),
                          fontSize: rem(12),
                          height: 16 / 12,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: rem(12)), // gap-3
                Padding(
                  padding: EdgeInsets.only(top: rem(4)), // mt-1
                  child: Icon(
                    Icons.visibility_outlined,
                    size: rem(16),
                    color: _hovered ? colors.accentBlue : colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: _focused,
      label: 'View ${widget.cert.title} certificate',
      child: FocusableActionDetector(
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
      ),
    );
  }
}
