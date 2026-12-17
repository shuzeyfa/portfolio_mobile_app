import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';

/// `.hero-rise` entrance from `app/globals.css`: opacity 0→1, `translateY`
/// 16px→0 and blur 6px→0 over 600ms, staggered 90ms per [index] after a 100ms
/// base delay. The site uses CSS here so the headline paints on first frame;
/// this is the Flutter equivalent, played once on mount.
///
/// Reduced motion renders the child immediately.
class RiseIn extends StatefulWidget {
  const RiseIn({super.key, required this.child, this.index = 0});

  final Widget child;

  /// Stagger slot (`--i` on the site).
  final int index;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final Duration _delay =
      PortfolioMotion.heroRiseBaseDelay +
      PortfolioMotion.heroRiseStepDelay * widget.index;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _delay + PortfolioMotion.heroRiseDuration,
  );

  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _delay.inMicroseconds /
          (_delay + PortfolioMotion.heroRiseDuration).inMicroseconds,
      1,
      curve: PortfolioMotion.heroRiseCurve,
    ),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (PortfolioMotion.reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        final t = _progress.value;
        if (t >= 1) return child!;

        final blur = PortfolioMotion.heroRiseBlur * (1 - t);
        Widget content = child!;
        if (blur > 0.05) {
          content = ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: content,
          );
        }

        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, PortfolioMotion.heroRiseOffset * (1 - t)),
            child: content,
          ),
        );
      },
    );
  }
}
