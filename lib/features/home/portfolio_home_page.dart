import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/nav_links.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/features/cp/cp_section.dart';
import 'package:portfolio/features/experience/experience_section.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';
import 'package:portfolio/features/hero/hero_section.dart';
import 'package:portfolio/features/hero/widgets/live_clock.dart';
import 'package:portfolio/features/projects/projects_section.dart';
import 'package:portfolio/features/skills/skills_section.dart';
import 'package:portfolio/features/navigation/portfolio_navigation.dart';
import 'package:portfolio/shared/widgets/radiant_lines.dart';

/// Scrollable portfolio shell: navigation chrome + section placeholders.
///
/// Real section bodies land in later steps. Placeholders keep scroll-spy and
/// scroll-to working so Navigation can be verified on its own.
class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    this.activityRepository,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  /// Injected in tests; the hero creates its own loader by default.
  final ActivityRepository? activityRepository;

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();

  /// One loader shared by the hero stats, activity tabs, and CP section, so
  /// each `/api/*` endpoint is fetched once (the site's `loadOnce` dedupe).
  late final ActivityRepository _repository =
      widget.activityRepository ?? ActivityRepository();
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
    if (reduce) {
      // `animateTo` asserts on a zero duration, which is what reduced motion
      // asks for — jump instead.
      _scrollController.jumpTo(target);
    } else {
      await _scrollController.animateTo(
        target,
        duration: PortfolioMotion.fadeUpDuration,
        curve: PortfolioMotion.standardEase,
      );
    }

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
          // Global starfield: fixed behind the page, warping with scroll
          // velocity (the site mounts it once in `app/layout.tsx`).
          Positioned.fill(
            child: RadiantLines(scrollController: _scrollController),
          ),
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              for (final link in NavLinks.primary)
                SliverToBoxAdapter(
                  child: switch (link.id) {
                    'hero' => HeroSection(
                      key: _sectionKeys[link.id],
                      onContactPressed: () => _navigateTo('contact'),
                      scrollController: _scrollController,
                      repository: _repository,
                    ),
                    'skills' => SkillsSection(key: _sectionKeys[link.id]),
                    'projects' => ProjectsSection(key: _sectionKeys[link.id]),
                    'cp' => CpSection(
                      key: _sectionKeys[link.id],
                      repository: _repository,
                    ),
                    'experience' => ExperienceSection(
                      key: _sectionKeys[link.id],
                    ),
                    _ => _SectionPlaceholder(
                      key: _sectionKeys[link.id],
                      id: link.id,
                      name: link.name,
                    ),
                  },
                ),
              // Clearance so the last section can clear the mobile pill.
              const SliverToBoxAdapter(
                child: SizedBox(height: PortfolioTokens.space24),
              ),
            ],
          ),
          // Fixed telemetry clock (hidden below `sm`, like the site).
          if (MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall)
            const Positioned(
              right: 24,
              bottom: 24,
              child: LiveClock(),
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
