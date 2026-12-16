import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';

/// Icon swap with the beUI blur transition (`ActionSwapIcon`,
/// `animation="blur"` in `components/motion/action-swap.tsx`): 200ms
/// ease-in-out, scale 0.25→1, blur 8px→0.
///
/// Used by the theme toggle, whose sun/moon icon swaps with a blur when the
/// theme flips. The icon is keyed by codepoint, so only a different glyph
/// animates — a color change on hover repaints without swapping.
class BlurIconSwap extends StatelessWidget {
  const BlurIconSwap({super.key, required this.icon, this.size, this.color});

  final IconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: PortfolioMotion.effectiveDuration(
        context,
        PortfolioMotion.iconSwapDuration,
      ),
      switchInCurve: PortfolioMotion.iconSwapCurve,
      switchOutCurve: PortfolioMotion.iconSwapCurve,
      transitionBuilder: (child, animation) =>
          _BlurSwapTransition(animation: animation, child: child),
      child: Icon(
        icon,
        key: ValueKey<int>(icon.codePoint),
        size: size,
        color: color,
      ),
    );
  }
}

class _BlurSwapTransition extends StatelessWidget {
  const _BlurSwapTransition({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final progress = animation.value.clamp(0.0, 1.0);
        final sigma = PortfolioMotion.iconSwapBlur * (1 - progress);

        return Opacity(
          opacity: progress,
          child: Transform.scale(
            scale:
                PortfolioMotion.iconSwapStartScale +
                (1 - PortfolioMotion.iconSwapStartScale) * progress,
            child: sigma <= 0.01
                ? child
                : ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: sigma,
                      sigmaY: sigma,
                    ),
                    child: child,
                  ),
          ),
        );
      },
    );
  }
}
