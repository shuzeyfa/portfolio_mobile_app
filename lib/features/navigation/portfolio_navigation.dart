import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/nav_links.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/shared/widgets/corner_brackets.dart';
import 'package:portfolio/shared/widgets/dashed_border.dart';
import 'package:portfolio/shared/widgets/icon_swap.dart';
import 'package:url_launcher/url_launcher.dart';

/// Fixed top bar + mobile bottom pill, ported from `components/navigation.tsx`.
///
/// Includes brand, section links, scroll compaction, theme toggle, analytics
/// link, social links, and the mobile sheet. Analytics currently opens the
/// deployed page until its native Flutter screen is implemented.
class PortfolioNavigation extends StatefulWidget {
  const PortfolioNavigation({
    super.key,
    required this.activeSectionId,
    required this.scrolled,
    required this.isDark,
    required this.onToggleTheme,
    required this.onNavigate,
  });

  final String activeSectionId;
  final bool scrolled;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final ValueChanged<String> onNavigate;

  @override
  State<PortfolioNavigation> createState() => _PortfolioNavigationState();
}

class _PortfolioNavigationState extends State<PortfolioNavigation> {
  bool _sheetOpen = false;

  void _navigate(String id) {
    if (_sheetOpen) {
      _setSheetOpen(false);
      // Let the sheet collapse before the parent scrolls (mirrors the web
      // pendingScrollId + double-rAF pattern at a Flutter-friendly delay).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.onNavigate(id);
        });
      });
      return;
    }
    widget.onNavigate(id);
  }

  void _setSheetOpen(bool open) {
    if (_sheetOpen == open) return;
    setState(() => _sheetOpen = open);
    if (open) {
      HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    } else {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    }
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _setSheetOpen(false);
      return true;
    }
    return false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sheetOpen &&
        MediaQuery.sizeOf(context).width >= PortfolioTokens.bpMedium) {
      _sheetOpen = false;
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showDesktopNav = width >= PortfolioTokens.bpMedium;
    final showExternalLinks = width >= PortfolioTokens.bpSmall;

    return Stack(
      children: [
        if (!showDesktopNav)
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: PortfolioMotion.effectiveDuration(
                context,
                PortfolioMotion.backdropDuration,
              ),
              child: _sheetOpen
                  ? _SheetBackdrop(
                      key: const ValueKey('sheet-backdrop'),
                      onDismiss: () => _setSheetOpen(false),
                    )
                  : const SizedBox.shrink(key: ValueKey('sheet-backdrop-hidden')),
            ),
          ),
        _TopBar(
          scrolled: widget.scrolled,
          activeSectionId: widget.activeSectionId,
          showLinks: showDesktopNav,
          showExternalLinks: showExternalLinks,
          isDark: widget.isDark,
          onToggleTheme: widget.onToggleTheme,
          onNavigate: _navigate,
        ),
        if (!showDesktopNav)
          _MobilePill(
            activeSectionId: widget.activeSectionId,
            sheetOpen: _sheetOpen,
            onToggle: () => _setSheetOpen(!_sheetOpen),
            onNavigate: _navigate,
          ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.scrolled,
    required this.activeSectionId,
    required this.showLinks,
    required this.showExternalLinks,
    required this.isDark,
    required this.onToggleTheme,
    required this.onNavigate,
  });

  final bool scrolled;
  final String activeSectionId;
  final bool showLinks;
  final bool showExternalLinks;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final rem = context.rem;
    // `px-4 sm:px-6 lg:px-8` stays constant across scroll states; the extra
    // 1px accounts for the border-box border that CSS adds before padding.
    final horizontal =
        rem(
          width >= PortfolioTokens.bpLarge
              ? PortfolioTokens.space8
              : width >= PortfolioTokens.bpSmall
              ? PortfolioTokens.space6
              : PortfolioTokens.space4,
        ) +
        PortfolioTokens.borderWidth;
    final barWidth = math.min(
      width,
      rem(
        scrolled
            ? PortfolioTokens.maxWidth4xl
            : PortfolioTokens.maxWidth6xl,
      ),
    );

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: AnimatedContainer(
            duration: PortfolioMotion.effectiveDuration(
              context,
              PortfolioMotion.borderTransition,
            ),
            curve: PortfolioMotion.easeOut,
            margin: EdgeInsets.only(
              top: scrolled ? rem(PortfolioTokens.space2) : 0,
            ),
            width: barWidth,
            height: rem(
              scrolled
                  ? PortfolioTokens.navHeightScrolled
                  : PortfolioTokens.navHeightRest,
            ),
            child: Stack(
              // Corner brackets sit 1px outside the frame, like the site's
              // `-left-px -top-px` spans, so the stack must not clip.
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: _TopBarChrome(scrolled: scrolled)),
                Positioned.fill(
                  child: CornerBrackets(
                    visible: scrolled,
                    size: rem(PortfolioTokens.cornerTickSize),
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontal),
                    child: Row(
                      children: [
                        _BrandButton(onTap: () => onNavigate('hero')),
                        if (showLinks)
                          Expanded(
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: rem(PortfolioTokens.space8),
                                  children: [
                                    for (final link in NavLinks.primary)
                                      _DesktopNavLink(
                                        link: link,
                                        active: activeSectionId == link.id,
                                        onTap: () => onNavigate(link.id),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        else
                          const Spacer(),
                        _TopBarActions(
                          showExternalLinks: showExternalLinks,
                          isDark: isDark,
                          onToggleTheme: onToggleTheme,
                        ),
                      ],
                    ),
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

/// Background + dashed border: transparent at rest, `bg-background/80` with
/// `backdrop-blur-md` and `border-border` once compacted.
class _TopBarChrome extends StatelessWidget {
  const _TopBarChrome({required this.scrolled});

  final bool scrolled;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: scrolled ? 1.0 : 0.0),
      duration: PortfolioMotion.effectiveDuration(
        context,
        PortfolioMotion.borderTransition,
      ),
      curve: PortfolioMotion.easeOut,
      builder: (context, t, _) {
        Widget surface = ColoredBox(
          color: colors.background.withValues(alpha: 0.8 * t),
          child: const SizedBox.expand(),
        );
        if (t > 0) {
          final sigma = 12 * t;
          surface = ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: surface,
            ),
          );
        }
        return Stack(
          children: [
            Positioned.fill(child: surface),
            Positioned.fill(
              child: DashedBorder(
                color: colors.border.withValues(alpha: colors.border.a * t),
                radius: 0,
                child: const SizedBox.expand(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TopBarActions extends StatelessWidget {
  const _TopBarActions({
    required this.showExternalLinks,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool showExternalLinks;
  final bool isDark;
  final VoidCallback onToggleTheme;

  Future<void> _openLink(BuildContext context, String address) async {
    final launched = await launchUrl(
      Uri.parse(address),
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

    // Analytics stays visible at every width on the deployed site (its
    // `inline-flex` button class wins over `hidden`), while socials only
    // appear from `sm` up.
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: rem(PortfolioTokens.space1),
      children: [
        _NavTooltip(
          content: const _AnalyticsTooltip(),
          child: _IconAction(
            label: 'Open analytics dashboard',
            icon: Icons.analytics_outlined,
            onTap: () =>
                _openLink(context, 'https://huzeyfa-dev.vercel.app/analytics'),
          ),
        ),
        if (showExternalLinks)
          Padding(
            padding: EdgeInsets.only(right: rem(PortfolioTokens.space1)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: rem(PortfolioTokens.space1),
              children: [
                for (final social in NavLinks.socials)
                  _IconAction(
                    label: social.label,
                    icon: social.icon,
                    onTap: () => _openLink(context, social.url),
                  ),
              ],
            ),
          ),
        _IconAction(
          label: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          onTap: onToggleTheme,
        ),
      ],
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rem = context.rem;
    final size = rem(36);
    final iconSize = rem(16);

    return _Pressable(
      semanticLabel: label,
      onTap: onTap,
      focusRingWidth: 3,
      focusRingOpacity: 0.5,
      builder: (context, states) {
        final colors = context.portfolioColors;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final background = states.hovered
            ? (isDark ? colors.accent.withValues(alpha: 0.5) : colors.accent)
            : Colors.transparent;

        return AnimatedContainer(
          duration: PortfolioMotion.effectiveDuration(
            context,
            PortfolioMotion.hoverTransition,
          ),
          curve: PortfolioMotion.easeOut,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
          ),
          child: BlurIconSwap(
            icon: icon,
            size: iconSize,
            color: states.hovered
                ? colors.accentForeground
                : colors.foreground,
          ),
        );
      },
    );
  }
}

class _AnalyticsTooltip extends StatelessWidget {
  const _AnalyticsTooltip();

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, 2),
            blurRadius: 4,
            spreadRadius: -2,
          ),
        ],
      ),
      child: DashedBorder(
        color: colors.border,
        radius: rem(PortfolioTokens.radius),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: rem(PortfolioTokens.space3),
            vertical: rem(PortfolioTokens.space2),
          ),
          child: Text.rich(
            TextSpan(
              style: PortfolioTypography.mono(
                color: colors.foreground,
                fontSize: rem(12),
                height: 16 / 12, // text-xs line-height
              ),
              children: [
                TextSpan(
                  text: '/',
                  style: TextStyle(color: colors.accentBlue),
                ),
                const TextSpan(text: 'analytics'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashed-card tooltip shown on hover, matching the Radix tooltip styled in
/// `navigation.tsx` (side bottom, 8px offset, fade + zoom-in-95).
class _NavTooltip extends StatefulWidget {
  const _NavTooltip({required this.content, required this.child});

  final Widget content;
  final Widget child;

  @override
  State<_NavTooltip> createState() => _NavTooltipState();
}

class _NavTooltipState extends State<_NavTooltip> {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();

  void _show() => _portal.show();
  void _hide() => _portal.hide();

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: MouseRegion(
        onEnter: (_) => _show(),
        onExit: (_) => _hide(),
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: (context) {
            return CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomCenter,
              followerAnchor: Alignment.topCenter,
              offset: const Offset(0, 8),
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: PortfolioMotion.effectiveDuration(
                    context,
                    PortfolioMotion.tooltipDuration,
                  ),
                  curve: PortfolioMotion.easeOut,
                  builder: (context, t, child) => Opacity(
                    opacity: t,
                    child: Transform.scale(
                      scale: 0.95 + 0.05 * t,
                      child: child,
                    ),
                  ),
                  child: widget.content,
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _BrandButton extends StatelessWidget {
  const _BrandButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final fontSize = context.rem(14);

    return _Pressable(
      semanticLabel: 'huzeyfa.dev',
      excludeSemantics: true,
      onTap: onTap,
      builder: (context, states) => AnimatedOpacity(
        opacity: states.hovered ? 0.7 : 1,
        duration: PortfolioMotion.effectiveDuration(
          context,
          PortfolioMotion.hoverTransition,
        ),
        curve: PortfolioMotion.easeOut,
        child: Text.rich(
          TextSpan(
            style: PortfolioTypography.mono(
              color: colors.foreground,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: fontSize * -0.025, // tracking-tight
              height: 20 / 14,
            ),
            children: [
              const TextSpan(text: 'huzeyfa'),
              TextSpan(
                text: '.dev',
                style: TextStyle(color: colors.accentBlue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopNavLink extends StatelessWidget {
  const _DesktopNavLink({
    required this.link,
    required this.active,
    required this.onTap,
  });

  final NavLink link;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final fontSize = rem(14);

    return _Pressable(
      semanticLabel: link.name,
      semanticSelected: active,
      excludeSemantics: true,
      onTap: onTap,
      builder: (context, states) {
        final emphasize = active || states.hovered;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedDefaultTextStyle(
              duration: PortfolioMotion.effectiveDuration(
                context,
                PortfolioMotion.hoverTransition,
              ),
              curve: PortfolioMotion.easeOut,
              style: TextStyle(
                fontFamily: PortfolioTypography.sansFamily,
                fontFamilyFallback: PortfolioTypography.sansFallback,
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                height: 20 / 14,
                color: emphasize ? colors.foreground : colors.mutedForeground,
              ),
              child: Text(link.name),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: -rem(PortfolioTokens.space1),
              height: rem(PortfolioTokens.space1 / 2),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: emphasize ? 1.0 : 0.0),
                duration: PortfolioMotion.effectiveDuration(
                  context,
                  PortfolioMotion.borderTransition,
                ),
                curve: PortfolioMotion.easeOut,
                builder: (context, value, child) => Transform.scale(
                  scaleX: value,
                  alignment: Alignment.centerLeft,
                  child: child,
                ),
                child: ColoredBox(color: colors.accentBlue),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SheetBackdrop extends StatelessWidget {
  const _SheetBackdrop({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;

    return Semantics(
      button: true,
      label: 'Close menu',
      child: GestureDetector(
        onTap: onDismiss,
        behavior: HitTestBehavior.opaque,
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: ColoredBox(
              color: colors.background.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobilePill extends StatefulWidget {
  const _MobilePill({
    required this.activeSectionId,
    required this.sheetOpen,
    required this.onToggle,
    required this.onNavigate,
  });

  final String activeSectionId;
  final bool sheetOpen;
  final VoidCallback onToggle;
  final ValueChanged<String> onNavigate;

  @override
  State<_MobilePill> createState() => _MobilePillState();
}

class _MobilePillState extends State<_MobilePill>
    with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _sheet = AnimationController(
    vsync: this,
    duration: PortfolioMotion.drawerDuration,
    value: widget.sheetOpen ? 1 : 0,
  );
  late final CurvedAnimation _sheetCurve = CurvedAnimation(
    parent: _sheet,
    curve: PortfolioMotion.easeDrawer,
  );
  bool _entranceStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entranceStarted) return;
    _entranceStarted = true;
    if (PortfolioMotion.reduceMotion(context)) {
      _entrance.value = 1;
    } else {
      _entrance.animateWith(
        SpringSimulation(PortfolioMotion.springPanel, 0, 1, 0),
      );
    }
  }

  @override
  void didUpdateWidget(covariant _MobilePill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sheetOpen == widget.sheetOpen) return;
    if (PortfolioMotion.reduceMotion(context)) {
      _sheet.value = widget.sheetOpen ? 1 : 0;
    } else if (widget.sheetOpen) {
      _sheet.forward();
    } else {
      _sheet.reverse();
    }
  }

  @override
  void dispose() {
    _sheetCurve.dispose();
    _sheet.dispose();
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = NavLinks.byId(widget.activeSectionId);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final reduce = PortfolioMotion.reduceMotion(context);

    return Positioned(
      left: 0,
      right: 0,
      bottom: PortfolioTokens.space3 + bottomInset,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PortfolioTokens.space4,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: AnimatedBuilder(
              animation: _entrance,
              builder: (context, child) {
                final value = _entrance.value;
                return Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, reduce ? 0 : (1 - value) * 16),
                    child: child,
                  ),
                );
              },
              child: _buildPill(context, active),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill(BuildContext context, NavLink active) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(rem(PortfolioTokens.radius));
    final borderColor = isDark
        ? colors.border.withValues(alpha: colors.border.a * 0.6)
        : colors.border.withValues(alpha: colors.border.a * 0.8);
    final background = colors.background.withValues(
      alpha: isDark ? 0.85 : 0.8,
    );
    final ringColor = (isDark ? Colors.white : Colors.black).withValues(
      alpha: 0.05,
    );
    final dividerColor = colors.border.withValues(
      alpha: colors.border.a * 0.8,
    );

    return CustomPaint(
      foregroundPainter: _PillOutlinePainter(
        ringColor: ringColor,
        highlightColor: Colors.white.withValues(alpha: 0.04),
        radius: rem(PortfolioTokens.radius),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: radius,
              border: Border.all(color: borderColor),
            ),
            child: Padding(
              padding: const EdgeInsets.all(PortfolioTokens.borderWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IgnorePointer(
                    ignoring: !widget.sheetOpen,
                    child: ExcludeSemantics(
                      excluding: !widget.sheetOpen,
                      child: SizeTransition(
                        sizeFactor: _sheetCurve,
                        alignment: Alignment.topCenter,
                        child: FadeTransition(
                          opacity: _sheetCurve,
                          child: _MobileLinkList(
                            activeSectionId: widget.activeSectionId,
                            onNavigate: widget.onNavigate,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        Expanded(child: _pillActiveButton(context, active)),
                        Container(width: 1, height: 20, color: dividerColor),
                        SizedBox(
                          width: 44,
                          child: _pillToggleButton(context),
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
    );
  }

  Widget _pillActiveButton(BuildContext context, NavLink active) {
    final colors = context.portfolioColors;

    return _Pressable(
      semanticLabel:
          '${active.name} — ${widget.sheetOpen ? 'close' : 'open'} navigation',
      semanticExpanded: widget.sheetOpen,
      excludeSemantics: true,
      focusRingInset: true,
      onTap: widget.onToggle,
      builder: (context, states) => AnimatedScale(
        scale: states.pressed ? 0.98 : 1,
        duration: PortfolioMotion.effectiveDuration(
          context,
          const Duration(milliseconds: 120),
        ),
        curve: PortfolioMotion.easeOut,
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PortfolioTokens.space3 + 2,
            ),
            child: Row(
              children: [
                Icon(
                  active.icon,
                  size: 16,
                  color: states.hovered
                      ? colors.foreground
                      : colors.mutedForeground,
                ),
                const SizedBox(width: PortfolioTokens.space2 - 2),
                Expanded(
                  child: Text(
                    active.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: PortfolioTypography.sansFamily,
                      fontFamilyFallback: PortfolioTypography.sansFallback,
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.35, // tracking-tight @ 14px
                      color: states.hovered
                          ? colors.foreground
                          : colors.mutedForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pillToggleButton(BuildContext context) {
    final colors = context.portfolioColors;

    return _Pressable(
      semanticLabel: widget.sheetOpen ? 'Close menu' : 'Open menu',
      semanticExpanded: widget.sheetOpen,
      excludeSemantics: true,
      focusRingInset: true,
      onTap: widget.onToggle,
      builder: (context, states) => AnimatedScale(
        scale: states.pressed ? 0.9 : 1,
        duration: PortfolioMotion.effectiveDuration(
          context,
          const Duration(milliseconds: 120),
        ),
        curve: PortfolioMotion.easeOut,
        child: SizedBox(
          height: 44,
          child: Icon(
            widget.sheetOpen ? Icons.close : Icons.menu,
            size: 16,
            color: states.hovered
                ? colors.foreground
                : colors.mutedForeground,
          ),
        ),
      ),
    );
  }
}

class _MobileLinkList extends StatelessWidget {
  const _MobileLinkList({
    required this.activeSectionId,
    required this.onNavigate,
  });

  final String activeSectionId;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.border.withValues(alpha: colors.border.a * 0.6),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PortfolioTokens.space2 - 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: PortfolioTokens.space1 / 2,
          children: [
            for (final link in NavLinks.primary)
              _MobileLinkTile(
                link: link,
                active: activeSectionId == link.id,
                onTap: () => onNavigate(link.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileLinkTile extends StatelessWidget {
  const _MobileLinkTile({
    required this.link,
    required this.active,
    required this.onTap,
  });

  final NavLink link;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return _Pressable(
      semanticLabel: link.name,
      semanticSelected: active,
      excludeSemantics: true,
      focusRingInset: true,
      onTap: onTap,
      builder: (context, states) {
        final background = active
            ? colors.muted
            : states.hovered
            ? colors.muted.withValues(alpha: 0.6)
            : Colors.transparent;

        return AnimatedContainer(
          duration: PortfolioMotion.effectiveDuration(
            context,
            PortfolioMotion.hoverTransition,
          ),
          curve: PortfolioMotion.easeOut,
          padding: EdgeInsets.symmetric(
            horizontal: rem(PortfolioTokens.space3),
            vertical: rem(PortfolioTokens.space2),
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
          ),
          child: Row(
            children: [
              Icon(
                link.icon,
                size: rem(16),
                color: active ? colors.accentBlue : colors.mutedForeground,
              ),
              SizedBox(width: rem(PortfolioTokens.space2 + 2)),
              Expanded(
                child: Text(
                  link.name,
                  style: PortfolioTypography.mono(
                    color: active || states.hovered
                        ? colors.foreground
                        : colors.mutedForeground,
                    fontSize: rem(13),
                    fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                    letterSpacing: rem(13) * -0.025, // tracking-tight
                    height: 20 / 14,
                  ),
                ),
              ),
              if (active)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colors.accentBlue,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Pointer + keyboard activation wrapper with hover, pressed, and focus-ring
/// states shared by every nav control.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.onTap,
    required this.builder,
    this.semanticLabel,
    this.semanticSelected,
    this.semanticExpanded,
    this.excludeSemantics = false,
    this.focusRingWidth = 2,
    this.focusRingOpacity = 1,
    this.focusRingInset = false,
  });

  final VoidCallback onTap;
  final Widget Function(BuildContext context, _PressStates states) builder;
  final String? semanticLabel;
  final bool? semanticSelected;
  final bool? semanticExpanded;
  final bool excludeSemantics;
  final double focusRingWidth;
  final double focusRingOpacity;
  final bool focusRingInset;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressStates {
  const _PressStates({
    required this.hovered,
    required this.focused,
    required this.pressed,
  });

  final bool hovered;
  final bool focused;
  final bool pressed;
}

class _PressableState extends State<_Pressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  static const Map<ShortcutActivator, Intent> _shortcuts = {
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
  };

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      shortcuts: _shortcuts,
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      onShowHoverHighlight: (value) {
        if (_hovered != value) setState(() => _hovered = value);
      },
      onShowFocusHighlight: (value) {
        if (_focused != value) setState(() => _focused = value);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: _FocusRing(
          visible: _focused,
          color: colors.ring.withValues(alpha: widget.focusRingOpacity),
          width: widget.focusRingWidth,
          radius: rem(PortfolioTokens.radius),
          inset: widget.focusRingInset,
          child: Semantics(
            button: true,
            label: widget.semanticLabel,
            selected: widget.semanticSelected,
            expanded: widget.semanticExpanded,
            excludeSemantics: widget.excludeSemantics,
            child: widget.builder(
              context,
              _PressStates(
                hovered: _hovered,
                focused: _focused,
                pressed: _pressed,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FocusRing extends StatelessWidget {
  const _FocusRing({
    required this.visible,
    required this.color,
    required this.width,
    required this.radius,
    required this.inset,
    required this.child,
  });

  final bool visible;
  final Color color;
  final double width;
  final double radius;
  final bool inset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: visible
          ? _FocusRingPainter(
              color: color,
              width: width,
              radius: radius,
              inset: inset,
            )
          : null,
      child: child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.color,
    required this.width,
    required this.radius,
    required this.inset,
  });

  final Color color;
  final double width;
  final double radius;
  final bool inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = inset
        ? Rect.fromLTWH(
            width / 2,
            width / 2,
            math.max(0, size.width - width),
            math.max(0, size.height - width),
          )
        : Rect.fromLTWH(
            -width / 2,
            -width / 2,
            size.width + width,
            size.height + width,
          );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _FocusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.width != width ||
        oldDelegate.radius != radius ||
        oldDelegate.inset != inset;
  }
}

/// Outer 1px ring (`ring-1 ring-black/5 dark:ring-white/5`) plus the inset top
/// highlight (`0 1px 0 0 rgba(255,255,255,0.04) inset`) on the mobile pill.
class _PillOutlinePainter extends CustomPainter {
  const _PillOutlinePainter({
    required this.ringColor,
    required this.highlightColor,
    required this.radius,
  });

  final Color ringColor;
  final Color highlightColor;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-0.5, -0.5, size.width + 1, size.height + 1),
        Radius.circular(radius + 0.5),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ringColor,
    );
    canvas.drawLine(
      Offset(radius, 1.5),
      Offset(size.width - radius, 1.5),
      Paint()
        ..strokeWidth = 1
        ..color = highlightColor,
    );
  }

  @override
  bool shouldRepaint(covariant _PillOutlinePainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.radius != radius;
  }
}
