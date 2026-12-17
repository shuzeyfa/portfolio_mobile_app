import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';

/// "Open to opportunities" pill — `rounded-sm border border-border/50
/// bg-background px-3.5 py-1.5 text-sm` with the pulsing availability dot
/// (`animate-ping` emerald halo + solid ViaBlue core) from `hero.tsx`.
class HeroStatusBadge extends StatefulWidget {
  const HeroStatusBadge({super.key, this.label = 'Open to opportunities'});

  final String label;

  @override
  State<HeroStatusBadge> createState() => _HeroStatusBadgeState();
}

class _HeroStatusBadgeState extends State<HeroStatusBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ping = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  /// Tailwind `animate-ping`: scale 1→2 and fade to 0 by 75% of the cycle,
  /// then hold until the loop restarts.
  late final Animation<double> _pingProgress = CurvedAnimation(
    parent: _ping,
    curve: const Cubic(0, 0, 0.2, 1),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!PortfolioMotion.reduceMotion(context)) {
      _ping.repeat();
    }
  }

  @override
  void dispose() {
    _ping.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final dotSize = rem(8);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: rem(14),
        vertical: rem(6),
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
        border: Border.all(
          color: colors.border.withValues(alpha: colors.border.a * 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: dotSize,
            height: dotSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!PortfolioMotion.reduceMotion(context))
                  AnimatedBuilder(
                    animation: _pingProgress,
                    builder: (context, _) {
                      final p = (_pingProgress.value / 0.75).clamp(0.0, 1.0);
                      return Transform.scale(
                        scale: 1 + p,
                        child: Opacity(
                          opacity: 1 - p,
                          child: _Dot(
                            size: dotSize,
                            color: PortfolioPalette.emerald500.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                _Dot(size: dotSize, color: PortfolioPalette.viaBlue),
              ],
            ),
          ),
          SizedBox(width: rem(PortfolioTokens.space2)),
          Text(
            widget.label,
            style: TextStyle(
              fontFamily: PortfolioTypography.sansFamily,
              fontSize: rem(14),
              height: 1.25,
              color: colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
