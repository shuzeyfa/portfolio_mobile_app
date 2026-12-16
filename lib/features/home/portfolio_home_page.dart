import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/nav_links.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/features/navigation/portfolio_navigation.dart';

/// Scrollable portfolio shell: navigation chrome + section placeholders.
///
/// Real section bodies land in later steps. Placeholders keep scroll-spy and
/// scroll-to working so Navigation can be verified on its own.
class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {
    for (final link in NavLinks.primary) link.id: GlobalKey(),
  };

  String _activeSectionId = NavLinks.primary.first.id;
  bool _scrolled = false;
  bool _scrollingProgrammatically = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final scrolled = _scrollController.offset > 24;
    if (scrolled != _scrolled) {
      setState(() => _scrolled = scrolled);
    }

    if (_scrollingProgrammatically) return;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final line = viewportHeight * 0.35;
    var current = NavLinks.primary.first.id;

    for (final link in NavLinks.primary) {
      final ctx = _sectionKeys[link.id]?.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= line) current = link.id;
    }

    if (current != _activeSectionId) {
      setState(() => _activeSectionId = current);
    }
  }

  Future<void> _navigateTo(String id) async {
    final ctx = _sectionKeys[id]?.currentContext;
    if (ctx == null) return;

    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !_scrollController.hasClients) return;

    final top = box.localToGlobal(Offset.zero).dy + _scrollController.offset;
    final target = (top - PortfolioTokens.navScrollOffset).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    setState(() {
      _scrollingProgrammatically = true;
      _activeSectionId = id;
    });

    final reduce = PortfolioMotion.reduceMotion(context);
    await _scrollController.animateTo(
      target,
      duration: reduce ? Duration.zero : PortfolioMotion.fadeUpDuration,
      curve: PortfolioMotion.standardEase,
    );

    if (mounted) {
      setState(() => _scrollingProgrammatically = false);
      _onScroll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              for (final link in NavLinks.primary)
                SliverToBoxAdapter(
                  child: _SectionPlaceholder(
                    key: _sectionKeys[link.id],
                    id: link.id,
                    name: link.name,
                  ),
                ),
              // Clearance so the last section can clear the mobile pill.
              const SliverToBoxAdapter(
                child: SizedBox(height: PortfolioTokens.space24),
              ),
            ],
          ),
          PortfolioNavigation(
            activeSectionId: _activeSectionId,
            scrolled: _scrolled,
            isDark: widget.isDark,
            onToggleTheme: widget.onToggleTheme,
            onNavigate: _navigateTo,
          ),
        ],
      ),
    );
  }
}

class _SectionPlaceholder extends StatelessWidget {
  const _SectionPlaceholder({super.key, required this.id, required this.name});

  final String id;
  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final height = MediaQuery.sizeOf(context).height * 0.85;

    return SizedBox(
      key: ValueKey('section-$id'),
      height: height,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name.toUpperCase(),
              style: PortfolioTypography.eyebrow(colors),
            ),
            const SizedBox(height: PortfolioTokens.space3),
            Text(
              '#$id',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(color: colors.foreground),
            ),
            const SizedBox(height: PortfolioTokens.space2),
            Text(
              'Section placeholder — content in a later step',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
