import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';

/// Four L-shaped corner ticks used on scrolled nav, featured projects, clock
/// pill, and analytics — matches the motif in `navigation.tsx`.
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
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: PortfolioMotion.borderTransition,
        curve: PortfolioMotion.standardEase,
        child: AnimatedScale(
          scale: visible ? 1 : 0.5,
          duration: PortfolioMotion.borderTransition,
          curve: PortfolioMotion.standardEase,
          child: Stack(
            children: [
              _Tick(alignment: Alignment.topLeft, size: size, color: tickColor),
              _Tick(alignment: Alignment.topRight, size: size, color: tickColor),
              _Tick(
                alignment: Alignment.bottomLeft,
                size: size,
                color: tickColor,
              ),
              _Tick(
                alignment: Alignment.bottomRight,
                size: size,
                color: tickColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({
    required this.alignment,
    required this.size,
    required this.color,
  });

  final Alignment alignment;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final left = alignment.x < 0;
    final top = alignment.y < 0;
    const width = PortfolioTokens.borderWidth;

    return Positioned(
      left: left ? -width : null,
      right: left ? null : -width,
      top: top ? -width : null,
      bottom: top ? null : -width,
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
    );
  }
}
