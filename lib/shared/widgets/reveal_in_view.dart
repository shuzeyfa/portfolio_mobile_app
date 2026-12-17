import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';

/// Plays a Framer-Motion-style "fade up" once the widget scrolls into view —
/// the Flutter equivalent of `initial="hidden" whileInView="show"
/// viewport={{ once: true, margin: "-80px" }}` used across the site sections.
///
/// Listens to the nearest [Scrollable]'s position and triggers when the
/// widget's rect enters the viewport inset by [margin] on each side. With
/// reduced motion the final state is shown immediately.
class RevealInView extends StatefulWidget {
  const RevealInView({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = PortfolioMotion.fadeUpDuration,
    this.offset = PortfolioMotion.fadeUpOffset,
    this.startScale = 1,
    this.margin = 80,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Vertical travel in logical pixels (`y` in the motion variant).
  final double offset;

  /// Starting scale for `staggerItem` (0.98); 1 means no scale animation.
  final double startScale;

  /// Viewport inset (`margin: "-80px"` in the site presets).
  final double margin;

  @override
  State<RevealInView> createState() => _RevealInViewState();
}

class _RevealInViewState extends State<RevealInView>
    with SingleTickerProviderStateMixin {
  late final Duration _total = widget.delay + widget.duration;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
  );

  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds / _total.inMicroseconds,
      1,
      curve: PortfolioMotion.standardEase,
    ),
  );

  ScrollPosition? _position;
  bool _started = false;
  bool _triggered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ScrollableState recreates its ScrollPosition whenever its own
    // dependencies change (notably when the window resizes from Android's
    // transient zero-width launch frame to the real surface size). Re-subscribe
    // whenever the position instance changes, or the listener stays attached
    // to a dead position and never fires.
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_checkVisibility);
      _position = position;
      if (!PortfolioMotion.reduceMotion(context)) {
        _position?.addListener(_checkVisibility);
      }
    }

    if (_started) return;
    _started = true;

    if (PortfolioMotion.reduceMotion(context)) {
      _controller.value = 1;
      _triggered = true;
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  void _checkVisibility() {
    if (_triggered || !mounted) return;
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    final self = context.findRenderObject();
    if (viewport is! RenderBox || self is! RenderBox) return;
    if (!viewport.hasSize || !self.hasSize) return;

    final selfRect =
        self.localToGlobal(Offset.zero) & self.size;
    final viewportRect =
        viewport.localToGlobal(Offset.zero) & viewport.size;
    final visible = selfRect.bottom > viewportRect.top + widget.margin &&
        selfRect.top < viewportRect.bottom - widget.margin;
    if (!visible) return;

    _triggered = true;
    _position?.removeListener(_checkVisibility);
    _controller.forward();
  }

  @override
  void dispose() {
    _position?.removeListener(_checkVisibility);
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

        Widget content = Opacity(opacity: t, child: child);
        content = Transform.translate(
          offset: Offset(0, widget.offset * (1 - t)),
          child: content,
        );
        if (widget.startScale != 1) {
          content = Transform.scale(
            scale: widget.startScale + (1 - widget.startScale) * t,
            child: content,
          );
        }
        return content;
      },
    );
  }
}
