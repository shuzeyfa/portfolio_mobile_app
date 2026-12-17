import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/shared/widgets/corner_brackets.dart';
import 'package:portfolio/shared/widgets/dashed_border.dart';

/// Fixed "Cyber-HUD" clock from `hero.tsx`: location row + split-flap digital
/// readout for Addis Ababa (UTC+3, 12-hour), in a translucent dashed card with
/// the corner-bracket motif.
///
/// The parent positions it bottom-right and hides it below `sm`, like the site.
class LiveClock extends StatefulWidget {
  const LiveClock({super.key});

  /// Ethiopia is a fixed UTC+3 with no DST (the site formats in
  /// Africa/Addis_Ababa).
  static DateTime _addisNow() =>
      DateTime.now().toUtc().add(const Duration(hours: 3));

  /// 12-hour `HH:MM:SS AM/PM` for an Addis Ababa wall-clock time.
  static String formatTime(DateTime now) {
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final period = now.hour < 12 ? 'AM' : 'PM';
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(hour)}:${two(now.minute)}:${two(now.second)} $period';
  }

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  late String _time = LiveClock.formatTime(LiveClock._addisNow());
  Timer? _timer;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _time = LiveClock.formatTime(LiveClock._addisNow())),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final radius = BorderRadius.circular(rem(PortfolioTokens.radius));
    final duration = PortfolioMotion.effectiveDuration(
      context,
      PortfolioMotion.borderTransition,
    );

    final background = _hovered
        ? colors.background.withValues(alpha: 0.95)
        : colors.background.withValues(alpha: 0.8);
    final borderColor = _hovered
        ? colors.foreground
        : colors.border;
    final tickColor = _hovered
        ? colors.foreground
        : colors.mutedForeground.withValues(alpha: 0.6);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: duration,
            curve: PortfolioMotion.easeOut,
            decoration: BoxDecoration(
              color: background,
              borderRadius: radius,
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.25),
                  offset: Offset(0, 25),
                  blurRadius: 50,
                  spreadRadius: -12,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: DashedBorder(
                  color: borderColor,
                  radius: rem(PortfolioTokens.radius),
                  // The card is content-sized; `IntrinsicWidth` gives the
                  // inner stretch column a bounded width for the divider.
                  child: IntrinsicWidth(
                    child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: rem(14),
                      vertical: rem(8),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(bottom: rem(6)),
                          child: Row(
                            children: [
                              Text(
                                'ADDIS ABABA',
                                style: PortfolioTypography.mono(
                                  color: colors.mutedForeground,
                                  fontSize: rem(10),
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: rem(1.4),
                                ),
                              ),
                              SizedBox(width: rem(12)),
                              const Spacer(),
                              Text(
                                'UTC+3',
                                style: PortfolioTypography.mono(
                                  color: colors.mutedForeground.withValues(
                                    alpha: 0.5,
                                  ),
                                  fontSize: rem(9),
                                  letterSpacing: rem(0.45),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Site: `border-b border-dashed border-border/70`.
                        _DashedDivider(
                          color: borderColor.withValues(alpha: 0.7),
                        ),
                        SizedBox(height: rem(4)),
                        _ClockReadout(
                          time: _time,
                          color: colors.foreground,
                          fontSize: rem(14),
                        ),
                      ],
                    ),
                  ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: -1,
            top: -1,
            right: -1,
            bottom: -1,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: tickColor),
              duration: duration,
              curve: PortfolioMotion.easeOut,
              builder: (context, color, _) => CornerBrackets(
                size: rem(PortfolioTokens.cornerTickSizeCompact),
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClockReadout extends StatelessWidget {
  const _ClockReadout({
    required this.time,
    required this.color,
    required this.fontSize,
  });

  final String time;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final style = PortfolioTypography.mono(
      color: color,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.025 * fontSize,
      tabular: true,
    );
    // Geist Mono advances all glyphs at 0.6em, so every cell can be fixed.
    final cellWidth = fontSize * 0.6;
    final cellHeight = fontSize * 1.1;

    return Semantics(
      label: 'Addis Ababa local time',
      value: time,
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < time.length; i++)
              if (i < 8)
                _RollingDigit(
                  key: ValueKey('clock-digit-$i'),
                  digit: int.tryParse(time[i]) ?? 0,
                  isDigit: int.tryParse(time[i]) != null,
                  character: time[i],
                  style: style,
                  width: cellWidth,
                  height: cellHeight,
                )
              else
                Text(
                  time[i],
                  style: style,
                  textAlign: TextAlign.center,
                ),
          ],
        ),
      ),
    );
  }
}

/// One split-flap cell: a vertical 0–9 strip slides to the new digit with a
/// short blur, matching `NumberTicker` (`duration 0.45`, blur 10px→0 in 320ms).
class _RollingDigit extends StatefulWidget {
  const _RollingDigit({
    super.key,
    required this.digit,
    required this.isDigit,
    required this.character,
    required this.style,
    required this.width,
    required this.height,
  });

  final int digit;
  final bool isDigit;
  final String character;
  final TextStyle style;
  final double width;
  final double height;

  @override
  State<_RollingDigit> createState() => _RollingDigitState();
}

class _RollingDigitState extends State<_RollingDigit>
    with SingleTickerProviderStateMixin {
  late int _from = widget.digit;
  late int _to = widget.digit;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: PortfolioMotion.clockTickDuration,
    // Idle digits sit at the end of the roll (no blur); only a change animates.
    value: 1,
  );

  @override
  void didUpdateWidget(covariant _RollingDigit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isDigit || widget.digit == _to) return;
    _from = _to;
    _to = widget.digit;
    if (PortfolioMotion.reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isDigit) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Center(
          child: Text(widget.character, style: widget.style, textAlign: TextAlign.center),
        ),
      );
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = PortfolioMotion.easeOut.transform(_controller.value);
            final position = _from + (_to - _from) * t;
            final blur = 10 * (1 - t).clamp(0.0, 1.0);

            Widget strip = Transform.translate(
              offset: Offset(0, -position * widget.height),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var digit = 0; digit <= 9; digit++)
                    SizedBox(
                      width: widget.width,
                      height: widget.height,
                      child: Center(
                        child: Text(
                          '$digit',
                          style: widget.style,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            );

            if (blur > 0.1) {
              strip = ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: blur * 0.7, sigmaY: blur * 0.7),
                child: strip,
              );
            }
            // The 0–9 strip is taller than the cell; let it overflow freely and
            // let the surrounding ClipRect do the masking.
            return OverflowBox(
              alignment: Alignment.topCenter,
              minWidth: widget.width,
              maxWidth: widget.width,
              minHeight: 0,
              maxHeight: double.infinity,
              child: strip,
            );
          },
        ),
      ),
    );
  }
}


class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: PortfolioTokens.borderWidth,
      width: double.infinity,
      child: CustomPaint(painter: _DashedLinePainter(color)),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.butt;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(math.min(x + PortfolioTokens.dashLength, size.width), size.height / 2),
        paint,
      );
      x += PortfolioTokens.dashLength + PortfolioTokens.dashGap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
