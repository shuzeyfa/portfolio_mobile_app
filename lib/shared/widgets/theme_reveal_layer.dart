import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';

/// Key on the shrinking old-frame band, so tests can assert the wipe geometry.
/// (A plain `ClipRect` lookup would also match the navigation's own clips.)
const ValueKey<String> themeRevealOldFrameKey = ValueKey<String>(
  'theme-reveal-old-frame',
);

/// Bottom-up theme reveal — the Flutter port of beUI's `ThemeToggle`
/// (`variant="rectangle"`, `start="bottom-up"` in
/// `components/motion/theme-toggle.tsx`).
///
/// On the site the View Transitions API freezes the outgoing theme as a
/// snapshot and clips the incoming theme in with
/// `clip-path: inset(100% 0 0 0)` → `inset(0)` over 400ms `ease-out`, so the
/// new theme grows from the bottom edge upward.
///
/// Flutter has no view transitions, so this layer reproduces the same effect:
/// capture the current frame, flip the theme underneath it, then clip the old
/// frame away from the bottom up. Reduced motion skips the capture and flips
/// immediately.
class ThemeRevealLayer extends StatefulWidget {
  const ThemeRevealLayer({super.key, required this.child});

  final Widget child;

  @override
  State<ThemeRevealLayer> createState() => ThemeRevealLayerState();
}

class ThemeRevealLayerState extends State<ThemeRevealLayer>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: PortfolioMotion.themeRevealDuration,
  );

  ui.Image? _snapshot;
  bool _running = false;

  bool get isRevealing => _snapshot != null;

  @override
  void dispose() {
    _snapshot?.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Captures the current frame, applies [flipTheme], then reveals the new
  /// theme bottom-up. Falls back to an instant flip when reduced motion is on,
  /// the frame cannot be captured, or a reveal is already running.
  Future<void> runThemeSwap(VoidCallback flipTheme) async {
    if (_running) return;

    // The builder context may sit above MediaQuery in some hosts, so fall
    // back to the platform's own accessibility flag.
    final reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ??
        WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations;
    final renderObject = _boundaryKey.currentContext?.findRenderObject();
    if (reduceMotion || renderObject is! RenderRepaintBoundary) {
      flipTheme();
      return;
    }

    _running = true;
    var flipped = false;
    void flipOnce() {
      if (flipped) return;
      flipped = true;
      flipTheme();
    }

    try {
      final image = await renderObject.toImage(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
      if (!mounted) {
        image.dispose();
        return;
      }

      setState(() => _snapshot = image);
      flipOnce();
      await _controller.forward(from: 0);
      if (!mounted) return;
      setState(() {
        _snapshot?.dispose();
        _snapshot = null;
      });
    } catch (error, stack) {
      assert(() {
        debugPrint('ThemeRevealLayer: capture failed, flipping instantly: $error');
        debugPrintStack(stackTrace: stack);
        return true;
      }());
      flipOnce();
    } finally {
      _running = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(key: _boundaryKey, child: widget.child),
        if (snapshot != null)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = PortfolioMotion.themeRevealCurve.transform(
                  _controller.value.clamp(0.0, 1.0),
                );
                // The old frame stays pinned to the top and its visible band
                // shrinks upward as the new theme is revealed from the bottom.
                // Sized explicitly: a Stack hands its children tight
                // constraints, so `Align(heightFactor:)` would clamp back to
                // full height and never clip.
                return LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: constraints.maxHeight * (1 - t),
                        child: ClipRect(
                          key: themeRevealOldFrameKey,
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: constraints.maxWidth,
                            maxWidth: constraints.maxWidth,
                            minHeight: constraints.maxHeight,
                            maxHeight: constraints.maxHeight,
                            child: RawImage(image: snapshot, fit: BoxFit.fill),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
