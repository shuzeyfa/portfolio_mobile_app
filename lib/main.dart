import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';
import 'package:portfolio/features/home/portfolio_home_page.dart';
import 'package:portfolio/shared/widgets/theme_reveal_layer.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key, this.activityRepository});

  /// Injected in tests; the app creates its own loader by default.
  final ActivityRepository? activityRepository;

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  final GlobalKey<ThemeRevealLayerState> _revealKey =
      GlobalKey<ThemeRevealLayerState>();

  ThemeMode _themeMode = ThemeMode.dark;

  void _flipTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  void _toggleTheme() {
    final reveal = _revealKey.currentState;
    if (reveal == null) {
      _flipTheme();
      return;
    }
    // Bottom-up wipe matching the site's beUI ThemeToggle; the layer falls
    // back to an instant flip under reduced motion.
    reveal.runThemeSwap(_flipTheme);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Huzeyfa Suleyman',
      debugShowCheckedModeBanner: false,
      theme: PortfolioTheme.light(),
      darkTheme: PortfolioTheme.dark(),
      themeMode: _themeMode,
      // The theme flips instantly underneath ThemeRevealLayer's wipe; the
      // default 200ms AnimatedTheme lerp would otherwise show half-blended
      // colors inside the revealed band.
      themeAnimationDuration: Duration.zero,
      builder: (context, child) => ThemeRevealLayer(
        key: _revealKey,
        child: child ?? const SizedBox.shrink(),
      ),
      home: PortfolioHomePage(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
        activityRepository: widget.activityRepository,
      ),
    );
  }
}
