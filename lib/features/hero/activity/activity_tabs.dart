import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';
import 'package:portfolio/features/hero/activity/activity_panel.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';

/// Segmented activity switcher from `activity-tabs.tsx`: rounded container with
/// a sliding pill indicator, 250ms panel crossfade.
class ActivityTabs extends StatefulWidget {
  const ActivityTabs({super.key, required this.repository});

  final ActivityRepository repository;

  @override
  State<ActivityTabs> createState() => _ActivityTabsState();
}

class _ActivityTabsState extends State<ActivityTabs> {
  static const List<({ActivityPlatform platform, String label, IconData icon})>
  _tabs = [
    (
      platform: ActivityPlatform.github,
      label: 'GitHub',
      icon: Icons.code,
    ),
    (
      platform: ActivityPlatform.codeforces,
      label: 'Codeforces',
      icon: Icons.terminal,
    ),
    (
      platform: ActivityPlatform.leetcode,
      label: 'LeetCode',
      icon: Icons.data_object,
    ),
  ];

  ActivityPlatform _active = ActivityPlatform.github;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final wide = MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall;
    final horizontalPadding = rem(wide ? 20 : 14);
    final tabHeight = rem(36);
    final padding = rem(4);

    final tabStyle = TextStyle(
      fontFamily: PortfolioTypography.sansFamily,
      fontFamilyFallback: PortfolioTypography.sansFallback,
      fontSize: rem(14),
      height: 20 / 14,
      fontWeight: FontWeight.w500,
    );

    final widths = [
      for (final tab in _tabs)
        horizontalPadding * 2 +
            rem(16) +
            rem(8) +
            _measureText(context, tab.label, tabStyle),
    ];

    var indicatorLeft = padding;
    for (var i = 0; i < _tabs.length; i++) {
      if (_tabs[i].platform == _active) break;
      indicatorLeft += widths[i];
    }
    final activeIndex = _tabs.indexWhere((t) => t.platform == _active);

    final totalWidth =
        widths.fold<double>(0, (sum, width) => sum + width) + padding * 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          // The site's `inline-flex` tablist can be wider than the narrow
          // content column (e.g. 342px on a 360px phone); it simply centres
          // and overflows into the page gutters. OverflowBox reproduces that
          // without Flutter's Row overflow assertion.
          child: SizedBox(
            height: tabHeight + padding * 2,
            child: OverflowBox(
              maxWidth: double.infinity,
              alignment: Alignment.center,
              child: SizedBox(
                width: totalWidth,
                height: tabHeight + padding * 2,
                child: Stack(
                  children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.muted.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(
                          rem(PortfolioTokens.radius),
                        ),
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
                    top: padding,
                    width: widths[activeIndex],
                    height: tabHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.background,
                        borderRadius: BorderRadius.circular(
                          rem(PortfolioTokens.radius),
                        ),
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
                    left: padding,
                    top: padding,
                    child: Row(
                      children: [
                        for (var i = 0; i < _tabs.length; i++)
                          _TabButton(
                            label: _tabs[i].label,
                            icon: _tabs[i].icon,
                            width: widths[i],
                            height: tabHeight,
                            selected: _tabs[i].platform == _active,
                            onTap: () =>
                                setState(() => _active = _tabs[i].platform),
                          ),
                      ],
                    ),
                  ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: rem(PortfolioTokens.space6)),
        AnimatedSwitcher(
          duration: PortfolioMotion.effectiveDuration(
            context,
            const Duration(milliseconds: 250),
          ),
          switchInCurve: PortfolioMotion.heroRiseCurve,
          switchOutCurve: PortfolioMotion.heroRiseCurve,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.02),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          layoutBuilder: (currentChild, previousChildren) => Stack(
            alignment: Alignment.topCenter,
            children: [...previousChildren, ?currentChild],
          ),
          child: ActivityPanel(
            key: ValueKey(_active),
            platform: _active,
            repository: widget.repository,
          ),
        ),
      ],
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
