import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';

/// Typing role line from `components/sections/rotate.tsx`: a mono `> ` prompt,
/// the current role typed/deleted character by character, and a blinking
/// caret. Reduced motion shows the first role statically, like the site.
///
/// Screen readers get the stable role list, not the per-character churn.
class RoleTyping extends StatefulWidget {
  const RoleTyping({super.key});

  static const List<String> roles = [
    'Full-stack Developer',
    'Competitive Programmer',
    'Problem Solver',
  ];

  @override
  State<RoleTyping> createState() => _RoleTypingState();
}

class _RoleTypingState extends State<RoleTyping>
    with SingleTickerProviderStateMixin {
  late final AnimationController _caret = AnimationController(
    vsync: this,
    duration: PortfolioMotion.cursorBlinkPeriod,
  );

  /// `.blink` keyframes: on at 0/50/100%, off at 25/75%.
  late final Animation<double> _caretOpacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 25),
  ]).animate(_caret);

  Timer? _timer;
  String _text = '';
  int _roleIndex = 0;
  int _charIndex = 0;
  bool _deleting = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (PortfolioMotion.reduceMotion(context)) {
      _text = RoleTyping.roles.first;
      _caret.value = 0;
      return;
    }

    _caret.repeat();
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _caret.dispose();
    super.dispose();
  }

  void _schedule() {
    final current = RoleTyping.roles[_roleIndex];
    final atEnd = !_deleting && _charIndex == current.length;
    final atStart = _deleting && _charIndex == 0;
    final delay = atEnd
        ? PortfolioMotion.holdEndDelay
        : atStart
        ? PortfolioMotion.holdEmptyDelay
        : _deleting
        ? PortfolioMotion.deleteCharDelay
        : PortfolioMotion.typeCharDelay;

    _timer?.cancel();
    _timer = Timer(delay, _advance);
  }

  void _advance() {
    final current = RoleTyping.roles[_roleIndex];
    final atEnd = !_deleting && _charIndex == current.length;
    final atStart = _deleting && _charIndex == 0;

    if (atEnd) {
      setState(() => _deleting = true);
    } else if (atStart) {
      setState(() {
        _deleting = false;
        _roleIndex = (_roleIndex + 1) % RoleTyping.roles.length;
      });
    } else {
      setState(() {
        _charIndex += _deleting ? -1 : 1;
        _text = current.substring(0, _charIndex);
      });
    }

    _schedule();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final wide = MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall;
    final fontSize = rem(wide ? 20 : 18);

    return Semantics(
      label: RoleTyping.roles.join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: rem(28), // min-h-7 — reserves the line as it types
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '> ',
                style: PortfolioTypography.mono(
                  color: colors.accentBlue,
                  fontSize: fontSize,
                ),
              ),
              Text(
                _text,
                style: PortfolioTypography.mono(
                  color: colors.foreground,
                  fontSize: fontSize,
                ),
              ),
              const SizedBox(width: 2),
              FadeTransition(
                opacity: _caretOpacity,
                child: Container(
                  width: rem(2),
                  height: fontSize * 1.05,
                  transform: Matrix4.translationValues(0, 1, 0),
                  color: colors.accentBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
