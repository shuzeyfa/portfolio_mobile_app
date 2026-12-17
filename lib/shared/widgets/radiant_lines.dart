import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';

/// Hyperspace starfield ported from `components/ui/radiant-lines.tsx` (the
/// site mounts it once in `app/layout.tsx` behind every route as a fixed,
/// full-viewport canvas at `intensity: 0.55`, `displacement: 1`).
///
/// Stars streak outward from the center: a gentle idle drift, boostable by
/// scroll velocity and decaying back through the same overdamped spring. The
/// center haze and the edge falloff are static gradients, as on the site.
///
/// Reduced motion renders one still field and stops the ticker.
class RadiantLines extends StatefulWidget {
  const RadiantLines({
    super.key,
    this.starCount,
    this.intensity = 0.55,
    this.displacement = 1,
    this.scrollController,
  });

  /// Defaults to 420 on ≥768px-wide viewports, 220 below, like the site.
  final int? starCount;

  /// 0–1 atmospheric multiplier.
  final double intensity;

  /// How far stars travel per unit of warp speed.
  final double displacement;

  /// Scroll source for the warp; the site reads `window.scrollY`.
  final ScrollController? scrollController;

  @override
  State<RadiantLines> createState() => _RadiantLinesState();
}

class _RadiantLinesState extends State<RadiantLines>
    with SingleTickerProviderStateMixin {
  late final _StarField _field = _StarField(
    intensity: widget.intensity,
    displacement: widget.displacement,
    random: math.Random(),
  );

  late final Ticker _ticker = createTicker(_onTick);
  Duration? _lastElapsed;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final count =
        widget.starCount ??
        (MediaQuery.sizeOf(context).width < 768 ? 220 : 420);
    _field.reset(count);
    _field.buildSprites();

    if (PortfolioMotion.reduceMotion(context)) {
      _field.advance(0, _scrollPixels);
    } else {
      _ticker.start();
    }
  }

  double get _scrollPixels {
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return 0;
    return controller.position.pixels;
  }

  void _onTick(Duration elapsed) {
    final last = _lastElapsed ?? elapsed;
    _lastElapsed = elapsed;
    final dt = ((elapsed - last).inMicroseconds / 1000000).clamp(0.0, 0.05);
    _field.advance(dt, _scrollPixels);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          _field.resize(constraints.biggest);
          return RepaintBoundary(
            child: CustomPaint(
              painter: _RadiantLinesPainter(_field),
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Simulation constants, ported verbatim from `radiant-lines.tsx`.
// ---------------------------------------------------------------------------

const double _depth = 1000;
const double _idleSpeed = 0.22;
const double _velocityScale = 80;
const double _maxBoost = 8;
const double _velocityTau = 0.06;
const double _directionThreshold = 60;
const double _stiffness = 70;
const double _damping = 32;
const double _mass = 0.5;
const double _springStep = 1 / 240;
const double _maxSpeed = _idleSpeed + _maxBoost;
const double _travelPerSec = 2.4 * 60;
const double _trailDt = 1 / 60;
const double _minTrailSpeed = 0.15;
const double _alphaGain = 1.75;
const double _twinkleSpeed = 1.5;
const int _spriteR = 32;

const List<double> _spriteStops = [0, 0.16, 0.42, 0.7, 1];

Color _withAlpha(Color color, double alpha) =>
    color.withValues(alpha: color.a * alpha);

class _Star {
  _Star({required this.x, required this.y, required this.z})
    : pz = z,
      size = 1,
      phase = 0,
      ci = 0;

  double x;
  double y;
  double z;
  double pz;
  double size;
  double phase;
  int ci;
}

class _StarField extends ChangeNotifier {
  _StarField({
    required this.intensity,
    required this.displacement,
    required this.random,
  });

  final double intensity;
  final double displacement;
  final math.Random random;

  final List<_Star> stars = [];
  final List<ui.Image> sprites = [];
  bool spritesLoading = false;
  bool _disposed = false;

  Size size = Size.zero;
  double clock = 0;

  double speed = _idleSpeed;
  double speedVel = 0;
  double speedTarget = _idleSpeed;
  double smoothedVelocity = 0;
  double _springAccum = 0;
  int dir = -1;
  double _lastPixels = 0;
  bool _pixelsSeeded = false;

  static const List<Color> _palette = PortfolioPalette.radiantLinesColors;

  void resize(Size next) {
    if (next == size) return;
    size = next;
    notifyListeners();
  }

  void reset(int count) {
    stars.clear();
    for (var i = 0; i < count; i++) {
      final star = _Star(
        x: 0,
        y: 0,
        z: random.nextDouble() * _depth,
      );
      _place(star);
      stars.add(star);
    }
    notifyListeners();
  }

  Future<void> buildSprites() async {
    if (spritesLoading || sprites.isNotEmpty) return;
    spritesLoading = true;
    for (final color in _palette) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final center = Offset(_spriteR.toDouble(), _spriteR.toDouble());
      final shader = ui.Gradient.radial(
        center,
        _spriteR.toDouble(),
        [
          const Color.fromRGBO(255, 255, 255, 0.95),
          _withAlpha(color, 1),
          _withAlpha(color, 0.3),
          _withAlpha(color, 0.08),
          _withAlpha(color, 0),
        ],
        _spriteStops,
      );
      canvas.drawCircle(center, _spriteR.toDouble(), Paint()..shader = shader);
      sprites.add(
        await recorder.endRecording().toImage(_spriteR * 2, _spriteR * 2),
      );
      if (_disposed) return;
    }
    spritesLoading = false;
    if (!_disposed) notifyListeners();
  }

  void _place(_Star star) {
    final angle = random.nextDouble() * math.pi * 2;
    final radius =
        (0.06 + 0.94 * math.sqrt(random.nextDouble())) * _depth * 0.5;
    star.x = math.cos(angle) * radius;
    star.y = math.sin(angle) * radius;
    star.size = 0.45 + math.pow(random.nextDouble(), 2.3) * 1.45;
    star.phase = random.nextDouble() * math.pi * 2;
    star.ci = random.nextInt(_palette.length);
  }

  void advance(double dt, double scrollPixels) {
    if (!_pixelsSeeded) {
      _pixelsSeeded = true;
      _lastPixels = scrollPixels;
    }

    if (dt > 0) {
      final delta = scrollPixels - _lastPixels;
      _lastPixels = scrollPixels;

      final rawVelocity = delta / dt;
      smoothedVelocity +=
          (rawVelocity - smoothedVelocity) * (1 - math.exp(-dt / _velocityTau));
      if (smoothedVelocity.abs() < 1) smoothedVelocity = 0;

      // Commit to a direction only on real intent, so jitter can't flip it.
      if (smoothedVelocity.abs() > _directionThreshold) {
        dir = smoothedVelocity > 0 ? 1 : -1;
      }
      speedTarget =
          _idleSpeed + math.min(_maxBoost, smoothedVelocity.abs() / _velocityScale);

      // Fixed substeps keep the overdamped spring stable on dropped frames.
      _springAccum += dt;
      while (_springAccum > 0) {
        final h = math.min(_springAccum, _springStep);
        _springAccum -= h;
        final accel = (_stiffness * (speedTarget - speed) - _damping * speedVel) / _mass;
        speedVel += accel * h;
        speed += speedVel * h;
      }
      speed = speed.clamp(0.0, _maxSpeed);

      final travel = speed * _travelPerSec * displacement;
      final trailTravel = math.max(travel, _minTrailSpeed * _travelPerSec);

      for (final star in stars) {
        star.z -= dir * travel * dt;

        if (star.z <= 1) {
          star.z = _depth;
          star.pz = _depth;
          _place(star);
        } else if (star.z >= _depth) {
          star.z = 1.5;
          star.pz = 1.5;
          _place(star);
        } else {
          star.pz = math.min(
            _depth,
            math.max(1.01, star.z + dir * trailTravel * _trailDt),
          );
        }
      }

      clock += dt;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final sprite in sprites) {
      sprite.dispose();
    }
    super.dispose();
  }
}

class _RadiantLinesPainter extends CustomPainter {
  _RadiantLinesPainter(this.field) : super(repaint: field);

  final _StarField field;

  static const Color _hazeCenter = PortfolioPalette.ambientGlowCenter;
  static const Color _hazeMid = PortfolioPalette.ambientGlowMid;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final field = this.field;
    final center = size.center(Offset.zero);

    _paintHaze(canvas, size);

    // The edge falloff masks the stars; draw into a layer, then apply the
    // vignette as an alpha mask (CSS `mask-image: radial-gradient(...)`).
    canvas.saveLayer(Offset.zero & size, Paint());

    final warp = field.speed;
    final focal = math.max(size.width, size.height) * 0.5;
    final colors = PortfolioPalette.radiantLinesColors;
    final intensity = field.intensity.clamp(0.0, 1.0);
    final warpGlow = 1 + math.min(0.35, warp * 0.06);
    final haloNear = 0.45 + math.min(0.3, warp * 0.05);

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    for (final star in field.stars) {
      final k = focal / star.z;
      final x = center.dx + star.x * k;
      final y = center.dy + star.y * k;

      final pk = focal / star.pz;
      final px = center.dx + star.x * pk;
      final py = center.dy + star.y * pk;

      if ((x < -50 && px < -50) ||
          (x > size.width + 50 && px > size.width + 50) ||
          (y < -50 && py < -50) ||
          (y > size.height + 50 && py > size.height + 50)) {
        continue;
      }

      final near = 1 - star.z / _depth;
      final depthFade = 0.12 + 0.88 * math.pow(near, 1.35);
      final twinkle = 1 + 0.16 * math.sin(field.clock * _twinkleSpeed + star.phase);
      final lum = math.min(
        1.0,
        depthFade * twinkle * warpGlow * intensity * _alphaGain,
      );
      final coreW = math.max(0.5, star.size * (0.7 + near * (1.5 + warp * 0.07)));
      final color = colors[star.ci % colors.length];
      final strokePaint = Paint()
        ..color = color.withValues(alpha: color.a * lum)
        ..strokeWidth = coreW
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      // Wide soft pass + narrow bright pass = a glowing tube, not a hairline.
      if (near > haloNear) {
        canvas.drawLine(
          Offset(px, py),
          Offset(x, y),
          Paint()
            ..color = color.withValues(alpha: color.a * lum * 0.22)
            ..strokeWidth = coreW * 3.4
            ..strokeCap = StrokeCap.round,
        );
      }
      canvas.drawLine(Offset(px, py), Offset(x, y), strokePaint);

      final r = coreW * (2.5 + near * 2.4);
      if (r > 1.6 && field.sprites.isNotEmpty) {
        final sprite = field.sprites[star.ci % field.sprites.length];
        final src = Rect.fromLTWH(
          0,
          0,
          sprite.width.toDouble(),
          sprite.height.toDouble(),
        );
        canvas.drawImageRect(
          sprite,
          src,
          Rect.fromCircle(center: Offset(x, y), radius: r),
          Paint()
            ..colorFilter = ui.ColorFilter.mode(
              Color.fromRGBO(255, 255, 255, lum * 0.9),
              BlendMode.modulate,
            )
            ..filterQuality = FilterQuality.low,
        );
      }
    }
    canvas.restore();

    // Outer falloff: opaque center → transparent corners.
    final edge = Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = ui.Gradient.radial(
        center,
        math.max(size.width, size.height) * 0.7,
        const [
          Color.fromRGBO(0, 0, 0, 1),
          Color.fromRGBO(0, 0, 0, 0.8),
          Color.fromRGBO(0, 0, 0, 0),
        ],
        const [0.72, 0.9, 1],
      );
    canvas.drawRect(Offset.zero & size, edge);
    canvas.restore();
  }

  /// Static center haze (`radial-gradient(60% 55% at 50% 50%, ...)`).
  void _paintHaze(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        math.max(size.width * 0.6, size.height * 0.55) * 0.5,
        [_hazeCenter, _hazeMid, const Color(0x00000000)],
        const [0, 0.45, 1],
      );
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_RadiantLinesPainter oldDelegate) => false;
}
