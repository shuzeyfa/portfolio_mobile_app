import 'package:material_ui/material_ui.dart';

/// Shared easing curves, durations, spring physics, and animation timings
/// ported from `app/globals.css`, `lib/ease.ts`, `lib/motion.ts`,
/// `components/sections/rotate.tsx`, and `components/analytics-dashboard.tsx`.
abstract final class PortfolioMotion {
  // Easing curves
  static const Curve heroRiseCurve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve standardEase = Cubic(0.25, 0.1, 0.25, 1.0);
  static const Curve easeOut = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve easeInOut = Cubic(0.77, 0.0, 0.175, 1.0);
  static const Curve easeDrawer = Cubic(0.32, 0.72, 0.0, 1.0);

  // Durations
  static const Duration heroRiseDuration = Duration(milliseconds: 600);
  static const Duration heroRiseBaseDelay = Duration(milliseconds: 100);
  static const Duration heroRiseStepDelay = Duration(milliseconds: 90);

  /// `translateY(16px)` / `blur(6px)` from `@keyframes hero-rise` in `globals.css`.
  static const double heroRiseOffset = 16;
  static const double heroRiseBlur = 6;

  static const Duration fadeUpDuration = Duration(milliseconds: 550);

  /// Activity-block entrance in `hero.tsx` (`y: 24`, `blur(6px)`).
  static const double fadeUpOffset = 24;
  static const double fadeUpBlur = 6;

  static const Duration staggerItemDuration = Duration(milliseconds: 500);
  static const Duration staggerDelay = Duration(milliseconds: 60);
  static const Duration staggerChildrenInterval = Duration(milliseconds: 100);

  static const Duration hoverTransition = Duration(milliseconds: 200);
  static const Duration borderTransition = Duration(milliseconds: 300);

  /// beUI `ThemeToggle` rectangle reveal (`variant="rectangle"`,
  /// `start="bottom-up"` in `components/motion/theme-toggle.tsx`): the new
  /// theme wipes in from the bottom edge over 400ms CSS `ease-out`, which is
  /// exactly `Curves.easeOut` (cubic-bezier(0, 0, 0.58, 1)).
  static const Duration themeRevealDuration = Duration(milliseconds: 400);
  static const Curve themeRevealCurve = Curves.easeOut;

  /// beUI `ActionSwapIcon` blur swap used by the theme toggle icon: 200ms CSS
  /// `ease-in-out`, scale 0.25→1, blur 8px→0.
  static const Duration iconSwapDuration = Duration(milliseconds: 200);
  static const Curve iconSwapCurve = Curves.easeInOut;
  static const double iconSwapBlur = 8;
  static const double iconSwapStartScale = 0.25;
  static const Duration drawerDuration = Duration(milliseconds: 340);
  static const Duration backdropDuration = Duration(milliseconds: 240);
  static const Duration tabPanelDuration = Duration(milliseconds: 250);
  static const Duration dividerDrawDuration = Duration(milliseconds: 900);
  static const Duration tooltipDuration = Duration(milliseconds: 140);
  static const Duration clockTickDuration = Duration(milliseconds: 450);
  static const Duration analyticsCountUpDuration = Duration(milliseconds: 700);

  /// `.blink` period in `globals.css`. Opacity drops twice inside one cycle
  /// (at 25% and 75%), so two caret flashes per second.
  static const Duration cursorBlinkPeriod = Duration(seconds: 1);
  static const int cursorBlinkFlashesPerPeriod = 2;

  // Typewriter timings (`components/sections/rotate.tsx`)
  static const Duration typeCharDelay = Duration(milliseconds: 70);
  static const Duration deleteCharDelay = Duration(milliseconds: 35);
  static const Duration holdEndDelay = Duration(milliseconds: 1500);
  static const Duration holdEmptyDelay = Duration(milliseconds: 300);

  // Spring definitions (`lib/ease.ts`)
  static const SpringDescription springPress = SpringDescription(
    mass: 0.6,
    stiffness: 500,
    damping: 30,
  );
  static const SpringDescription springSwap = SpringDescription(
    mass: 0.55,
    stiffness: 460,
    damping: 30,
  );
  static const SpringDescription springPanel = SpringDescription(
    mass: 0.5,
    stiffness: 420,
    damping: 40,
  );
  static const SpringDescription springLayout = SpringDescription(
    mass: 0.6,
    stiffness: 360,
    damping: 32,
  );
  static const SpringDescription springMouse = SpringDescription(
    mass: 0.3,
    stiffness: 200,
    damping: 15,
  );
  static const SpringDescription springGlide = SpringDescription(
    mass: 0.5,
    stiffness: 700,
    damping: 50,
  );

  /// Respects OS reduced-motion setting (`@media (prefers-reduced-motion)`).
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Returns `Duration.zero` when reduced motion is enabled.
  static Duration effectiveDuration(BuildContext context, Duration duration) =>
      reduceMotion(context) ? Duration.zero : duration;
}
