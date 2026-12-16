import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';

/// Four L-shaped corner ticks used on scrolled nav, featured projects, clock
/// pill, and analytics — matches the motif in `navigation.tsx`.
///
/// Each tick fades and scales around its own corner (CSS `scale-50` on the
/// individually positioned spans) rather than the group scaling from center.
class CornerBrackets extends StatelessWidget {
  const CornerBrackets({
    super.key,
    this.visible = true,
    this.size = PortfolioTokens.cornerTickSize,
    this.color,
  });

  final bool visible;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tickColor =
        color ?? context.portfolioColors.mutedForeground.withValues(alpha: 0.7);

    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final alignment in const [
            Alignment.topLeft,
            Alignment.topRight,
            Alignment.bottomLeft,
            Alignment.bottomRight,
          ])
            _Tick(
              alignment: alignment,
              size: size,
              color: tickColor,
              visible: visible,
            ),
        ],
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({
    required this.alignment,
    required this.size,
    required this.color,
    required this.visible,
  });

  final Alignment alignment;
  final double size;
  final Color color;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final left = alignment.x < 0;
    final top = alignment.y < 0;
    const width = PortfolioTokens.borderWidth;
    final duration = PortfolioMotion.effectiveDuration(
      context,
      PortfolioMotion.borderTransition,
    );

    return Positioned(
      left: left ? -width : null,
      right: left ? null : -width,
      top: top ? -width : null,
      bottom: top ? null : -width,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: duration,
        curve: PortfolioMotion.standardEase,
        child: AnimatedScale(
          scale: visible ? 1 : 0.5,
          duration: duration,
          curve: PortfolioMotion.standardEase,
          child: SizedBox(
            width: size,
            height: size,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: left ? BorderSide(color: color) : BorderSide.none,
                  right: left ? BorderSide.none : BorderSide(color: color),
                  top: top ? BorderSide(color: color) : BorderSide.none,
                  bottom: top ? BorderSide.none : BorderSide(color: color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
