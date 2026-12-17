import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/hero_stats.dart';
import 'package:portfolio/core/data/site_info.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';
import 'package:portfolio/features/hero/activity/hero_activity.dart';
import 'package:portfolio/features/hero/widgets/hero_status_badge.dart';
import 'package:portfolio/features/hero/widgets/role_typing.dart';
import 'package:portfolio/shared/widgets/dashed_card.dart';
import 'package:portfolio/shared/widgets/rise_in.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hero section, ported from `components/sections/hero.tsx`: the above-the-fold
/// intro (badge, name, typing role line, bio, CTAs, live stat strip) and the
/// "Recent activity" block below the fold.
class HeroSection extends StatefulWidget {
  const HeroSection({
    super.key,
    this.onContactPressed,
    this.repository,
    this.scrollController,
  });

  /// Scrolls to the contact section (the site's `#contact` anchor).
  final VoidCallback? onContactPressed;

  /// Shared activity loader; injected in tests.
  final ActivityRepository? repository;

  /// Page scroll controller, used by the scroll cue.
  final ScrollController? scrollController;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  late final ActivityRepository _repository =
      widget.repository ?? ActivityRepository();
  final GlobalKey _activityKey = GlobalKey();

  PlatformActivity? _codeforces;
  PlatformActivity? _leetcode;

  @override
  void initState() {
    super.initState();
    _loadStats(ActivityPlatform.codeforces).then((data) {
      if (mounted && data != null) setState(() => _codeforces = data);
    });
    _loadStats(ActivityPlatform.leetcode).then((data) {
      if (mounted && data != null) setState(() => _leetcode = data);
    });
  }

  Future<PlatformActivity?> _loadStats(ActivityPlatform platform) async {
    try {
      return await _repository.load(platform);
    } catch (_) {
      return null; // keep the fallback numbers
    }
  }

  Future<void> _openResume() async {
    final launched = await launchUrl(
      Uri.parse(SiteInfo.resumeUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the resume link.')),
      );
    }
  }

  Future<void> _scrollToActivity() async {
    final controller = widget.scrollController;
    final anchor = _activityKey.currentContext;
    if (controller == null || anchor == null || !controller.hasClients) return;

    final box = anchor.findRenderObject() as RenderBox?;
    if (box == null) return;
    final top = box.localToGlobal(Offset.zero).dy + controller.offset;
    final target = (top - PortfolioTokens.navScrollOffset).clamp(
      0.0,
      controller.position.maxScrollExtent,
    );

    if (PortfolioMotion.reduceMotion(context)) {
      controller.jumpTo(target);
    } else {
      await controller.animateTo(
        target,
        duration: PortfolioMotion.fadeUpDuration,
        curve: PortfolioMotion.standardEase,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final size = MediaQuery.sizeOf(context);
    final width = size.width;

    final horizontalPadding = width >= PortfolioTokens.bpLarge
        ? rem(32)
        : width >= PortfolioTokens.bpSmall
        ? rem(24)
        : rem(16);

    final nameSize = rem(width >= PortfolioTokens.bpSmall ? 60 : 48);

    final codeforces = _codeforces;
    final leetcode = _leetcode;
    final solved =
        (codeforces?.solved ?? HeroStats.codeforcesSolved) +
        (leetcode?.solved ?? HeroStats.leetcodeSolved);

    final stats = <({String value, String label})>[
      (value: '${HeroStats.projectsShipped}', label: 'Projects Shipped'),
      (value: '$solved', label: 'Problems Solved'),
      (
        value: '${codeforces?.peakRating ?? HeroStats.peakCodeforcesRating}',
        label: 'Peak CF Rating',
      ),
      (value: '${HeroStats.certifications}', label: 'Certifications'),
    ];

    final intro = ConstrainedBox(
      constraints: BoxConstraints(minHeight: size.height),
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(
            left: horizontalPadding,
            right: horizontalPadding,
            top: rem(112), // pt-28 leaves room for the fixed top bar
            bottom: rem(80), // pb-20
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: rem(PortfolioTokens.maxWidth3xl),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const RiseIn(index: 0, child: HeroStatusBadge()),
                SizedBox(height: rem(32)),
                RiseIn(
                  index: 1,
                  child: Text(
                    "Hi, I'm Huzeyfa Suleyman",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: PortfolioTypography.sansFamily,
                      fontFamilyFallback: PortfolioTypography.sansFallback,
                      fontSize: nameSize,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.05 * nameSize,
                      color: colors.foreground,
                    ),
                  ),
                ),
                SizedBox(height: rem(24)),
                const RiseIn(index: 2, child: RoleTyping()),
                SizedBox(height: rem(24)),
                RiseIn(
                  index: 3,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: rem(576)),
                    child: Text(
                      'A full-stack developer from Ethiopia with a passion for '
                      'backend engineering, competitive programming, and '
                      'building modern web applications.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: PortfolioTypography.sansFamily,
                        fontFamilyFallback: PortfolioTypography.sansFallback,
                        fontSize: rem(width >= PortfolioTokens.bpSmall ? 18 : 16),
                        height: 1.625, // leading-relaxed
                        color: colors.mutedForeground,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: rem(40)),
                RiseIn(
                  index: 4,
                  child: _HeroActions(
                    onContactPressed: widget.onContactPressed,
                    onResumePressed: _openResume,
                  ),
                ),
                SizedBox(height: rem(48)),
                RiseIn(index: 5, child: _HeroStats(stats: stats)),
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            intro,
            if (width >= PortfolioTokens.bpMedium)
              Positioned(
                left: 0,
                right: 0,
                bottom: rem(32),
                child: Center(
                  child: _ScrollCue(onTap: _scrollToActivity),
                ),
              ),
          ],
        ),
        HeroActivity(key: _activityKey, repository: _repository),
      ],
    );
  }
}

/// Bouncing scroll-down cue pinned to the bottom of the first screen
/// (`animate-bounce`, hidden below `md`).
class _ScrollCue extends StatefulWidget {
  const _ScrollCue({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_ScrollCue> createState() => _ScrollCueState();
}

class _ScrollCueState extends State<_ScrollCue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  bool _started = false;
  bool _hovered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!PortfolioMotion.reduceMotion(context)) {
      _bounce.repeat();
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;

    final arrow = Icon(
      Icons.arrow_downward,
      size: rem(16),
      color: _hovered ? colors.foreground : colors.mutedForeground,
    );

    return Semantics(
      label: 'Scroll to activity',
      button: true,
      child: GestureDetector(
        onTap: widget.onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedContainer(
            duration: PortfolioMotion.effectiveDuration(
              context,
              PortfolioMotion.hoverTransition,
            ),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
            ),
            child: AnimatedBuilder(
              animation: _bounce,
              builder: (context, child) => Transform.translate(
                // CSS animate-bounce: raised at 0%/100%, down at 50%.
                offset: Offset(
                  0,
                  -2 * (1 + math.cos(2 * math.pi * _bounce.value)),
                ),
                child: child,
              ),
              child: arrow,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroActions extends StatelessWidget {
  const _HeroActions({
    required this.onContactPressed,
    required this.onResumePressed,
  });

  final VoidCallback? onContactPressed;
  final VoidCallback onResumePressed;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall;
    final gap = context.rem(PortfolioTokens.space4);

    final primary = _HeroButton(
      label: "Let's connect",
      icon: Icons.arrow_forward,
      kind: _HeroButtonKind.primary,
      iconAfterText: true,
      onTap: onContactPressed ?? () {},
    );
    final secondary = _HeroButton(
      label: 'View Resume',
      icon: Icons.description_outlined,
      kind: _HeroButtonKind.secondary,
      onTap: onResumePressed,
    );

    if (wide) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          primary,
          SizedBox(width: gap),
          secondary,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        primary,
        SizedBox(height: gap),
        secondary,
      ],
    );
  }
}

enum _HeroButtonKind { primary, secondary }

/// Hero CTA matching the site's two custom Button overrides: 40px tall,
/// `rounded` corners, hover lift, and theme-specific fills/shadows.
class _HeroButton extends StatefulWidget {
  const _HeroButton({
    required this.label,
    required this.icon,
    required this.kind,
    required this.onTap,
    this.iconAfterText = false,
  });

  final String label;
  final IconData icon;
  final _HeroButtonKind kind;
  final VoidCallback onTap;
  final bool iconAfterText;

  @override
  State<_HeroButton> createState() => _HeroButtonState();
}

class _HeroButtonState extends State<_HeroButton> {
  bool _hovered = false;
  bool _focused = false;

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

  static const List<BoxShadow> _shadowXl = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 20),
      blurRadius: 25,
      spreadRadius: -5,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 8),
      blurRadius: 10,
      spreadRadius: -6,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    var background = Colors.transparent;
    var foreground = colors.foreground;
    var border = const Border();
    var restShadows = <BoxShadow>[];
    var hoverShadows = <BoxShadow>[];

    if (widget.kind == _HeroButtonKind.primary) {
      if (isDark) {
        foreground = Colors.white;
        if (_hovered) {
          border = Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
            left: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
          );
        }
        final white = Colors.white.withValues(alpha: 0.5);
        restShadows = [
          BoxShadow(
            color: white,
            offset: const Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: white,
            offset: const Offset(0, 2),
            blurRadius: 4,
            spreadRadius: -2,
          ),
        ];
        // Same geometry with transparent copies, so the glow can fade on hover.
        hoverShadows = [
          for (final shadow in restShadows)
            BoxShadow(
              color: shadow.color.withValues(alpha: 0),
              offset: shadow.offset,
              blurRadius: shadow.blurRadius,
              spreadRadius: shadow.spreadRadius,
            ),
        ];
      } else {
        background = PortfolioPalette.gray900;
        foreground = Colors.white;
        restShadows = _shadowLg;
        hoverShadows = _shadowXl;
      }
    } else {
      if (isDark) {
        background = Colors.white;
        foreground = Colors.black;
        if (_hovered) {
          border = const Border(
            top: BorderSide(color: Colors.black, width: 2),
            left: BorderSide(color: Colors.black, width: 2),
          );
        }
      } else {
        foreground = Colors.black;
        border = Border.all(color: PortfolioPalette.gray200);
        restShadows = _shadowLg;
        hoverShadows = _shadowXl;
      }
    }

    final ringShadow = BoxShadow(
      color: colors.ring.withValues(alpha: 0.5),
      spreadRadius: 3,
    );

    final motionDuration = PortfolioMotion.effectiveDuration(
      context,
      const Duration(milliseconds: 300),
    );

    final content = AnimatedContainer(
      duration: motionDuration,
      curve: PortfolioMotion.standardEase,
      height: rem(40),
      padding: EdgeInsets.symmetric(horizontal: rem(32)),
      transform: Matrix4.translationValues(0, _hovered ? -rem(4) : 0, 0),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
        border: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.iconAfterText) ...[
            _swapIcon(foreground),
            SizedBox(width: rem(8)),
          ],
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
          if (widget.iconAfterText) ...[
            SizedBox(width: rem(8)),
            _swapIcon(foreground),
          ],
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
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: _hovered ? 1 : 0),
          duration: motionDuration,
          curve: PortfolioMotion.standardEase,
          builder: (context, t, child) {
            final shadows = <BoxShadow>[
              for (var i = 0; i < restShadows.length; i++)
                BoxShadow.lerp(restShadows[i], hoverShadows[i], t)!,
              if (_focused) ringShadow,
            ];

            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _OuterShadowPainter(
                      shadows: shadows,
                      radius: rem(PortfolioTokens.radius),
                    ),
                  ),
                ),
                child!,
              ],
            );
          },
          child: content,
        ),
      ),
    );
  }

  /// Arrow slides right / file icon grows on hover, mirroring the site's
  /// `group-hover` icon transforms.
  Widget _swapIcon(Color color) {
    final rem = context.rem;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _hovered ? 1 : 0),
      duration: PortfolioMotion.effectiveDuration(
        context,
        const Duration(milliseconds: 300),
      ),
      curve: PortfolioMotion.standardEase,
      builder: (context, t, child) {
        if (widget.iconAfterText) {
          return Transform.translate(offset: Offset(rem(4) * t, 0), child: child);
        }
        return Transform.scale(scale: 1 + 0.1 * t, child: child);
      },
      child: Icon(widget.icon, size: rem(20), color: color),
    );
  }
}

/// CSS paints outer box-shadows only outside the border box; Flutter's
/// [BoxShadow] also renders under a transparent background. This painter
/// reproduces the CSS behavior: draw the shadows, then clear the button's own
/// rounded rect out of them.
class _OuterShadowPainter extends CustomPainter {
  const _OuterShadowPainter({required this.shadows, required this.radius});

  final List<BoxShadow> shadows;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (shadows.isEmpty) return;

    final rect = Offset.zero & size;
    final inner = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    canvas.saveLayer(rect.inflate(80), Paint());
    for (final shadow in shadows) {
      final rrect = RRect.fromRectAndRadius(
        rect.shift(shadow.offset).inflate(shadow.spreadRadius),
        Radius.circular(radius),
      );
      canvas.drawRRect(rrect, shadow.toPaint());
    }
    canvas.drawRRect(inner, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter oldDelegate) =>
      radius != oldDelegate.radius || !listEquals(shadows, oldDelegate.shadows);
}

class _HeroStats extends StatelessWidget {
  const _HeroStats({required this.stats});

  final List<({String value, String label})> stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final columns =
        MediaQuery.sizeOf(context).width >= PortfolioTokens.bpMedium ? 4 : 2;
    final gap = rem(PortfolioTokens.space4);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: rem(PortfolioTokens.maxWidth2xl)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = PortfolioTokens.gridCellWidth(
            maxWidth: constraints.maxWidth,
            gap: gap,
            columns: columns,
          );

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final stat in stats)
                SizedBox(
                  width: itemWidth,
                  child: DashedCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: rem(16),
                      vertical: rem(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          stat.value,
                          textAlign: TextAlign.center,
                          style: PortfolioTypography.statValue(
                            colors,
                            fontSize: rem(24),
                          ),
                        ),
                        SizedBox(height: rem(4)),
                        Text(
                          stat.label,
                          textAlign: TextAlign.center,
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
                ),
            ],
          );
        },
      ),
    );
  }
}
