import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/nav_links.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/shared/widgets/corner_brackets.dart';
import 'package:portfolio/shared/widgets/dashed_border.dart';

/// Fixed top bar + mobile bottom pill, ported from `components/navigation.tsx`.
///
/// This step covers brand, section links, scroll compaction, corner brackets,
/// active underline, and the mobile sheet. Theme toggle, analytics route, and
/// launching social URLs are deferred (need app-level theme state / routing /
/// `url_launcher`).
class PortfolioNavigation extends StatefulWidget {
  const PortfolioNavigation({
    super.key,
    required this.activeSectionId,
    required this.scrolled,
    required this.onNavigate,
  });

  final String activeSectionId;
  final bool scrolled;
  final ValueChanged<String> onNavigate;

  @override
  State<PortfolioNavigation> createState() => _PortfolioNavigationState();
}

class _PortfolioNavigationState extends State<PortfolioNavigation> {
  bool _sheetOpen = false;

  void _navigate(String id) {
    if (_sheetOpen) {
      setState(() => _sheetOpen = false);
      // Let the sheet collapse before the parent scrolls (mirrors the web
      // pendingScrollId + double-rAF pattern at a Flutter-friendly delay).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.onNavigate(id);
        });
      });
      return;
    }
    widget.onNavigate(id);
  }

  void _setSheetOpen(bool open) {
    if (_sheetOpen == open) return;
    setState(() => _sheetOpen = open);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= PortfolioTokens.bpLarge;

    return Stack(
      children: [
        _TopBar(
          scrolled: widget.scrolled,
          activeSectionId: widget.activeSectionId,
          showLinks: isWide,
          onNavigate: _navigate,
        ),
        if (!isWide) ...[
          if (_sheetOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => _setSheetOpen(false),
                behavior: HitTestBehavior.opaque,
                child: AnimatedOpacity(
                  opacity: _sheetOpen ? 1 : 0,
                  duration: PortfolioMotion.effectiveDuration(
                    context,
                    PortfolioMotion.backdropDuration,
                  ),
                  child: ColoredBox(
                    color: context.portfolioColors.background.withValues(
                      alpha: 0.4,
                    ),
                  ),
                ),
              ),
            ),
          _MobilePill(
            activeSectionId: widget.activeSectionId,
            sheetOpen: _sheetOpen,
            onToggle: () => _setSheetOpen(!_sheetOpen),
            onNavigate: _navigate,
          ),
        ],
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.scrolled,
    required this.activeSectionId,
    required this.showLinks,
    required this.onNavigate,
  });

  final bool scrolled;
  final String activeSectionId;
  final bool showLinks;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final horizontal = MediaQuery.sizeOf(context).width >= PortfolioTokens.bpLarge
        ? PortfolioTokens.space8
        : MediaQuery.sizeOf(context).width >= PortfolioTokens.bpSmall
            ? PortfolioTokens.space6
            : PortfolioTokens.space4;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: AnimatedContainer(
            duration: PortfolioMotion.borderTransition,
            curve: PortfolioMotion.standardEase,
            margin: EdgeInsets.only(top: scrolled ? PortfolioTokens.space2 : 0),
            height: scrolled
                ? PortfolioTokens.navHeightScrolled
                : PortfolioTokens.navHeightRest,
            constraints: BoxConstraints(
              maxWidth: scrolled
                  ? PortfolioTokens.maxWidth4xl
                  : PortfolioTokens.maxWidth6xl,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AnimatedContainer(
                    duration: PortfolioMotion.borderTransition,
                    curve: PortfolioMotion.standardEase,
                    decoration: BoxDecoration(
                      color: scrolled
                          ? colors.background.withValues(alpha: 0.8)
                          : colors.background.withValues(alpha: 0),
                      borderRadius: PortfolioTokens.borderRadius,
                    ),
                    child: DashedBorder(
                      color: scrolled ? colors.border : Colors.transparent,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
                CornerBrackets(visible: scrolled),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: Row(
                    children: [
                      _BrandMark(onTap: () => onNavigate('hero')),
                      if (showLinks) ...[
                        const Spacer(),
                        for (final link in NavLinks.primary)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: PortfolioTokens.space2,
                            ),
                            child: _DesktopNavLink(
                              link: link,
                              active: activeSectionId == link.id,
                              onTap: () => onNavigate(link.id),
                            ),
                          ),
                        const Spacer(),
                      ] else
                        const Spacer(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: colors.foreground,
      ),
      child: Text.rich(
        TextSpan(
          style: PortfolioTypography.mono(
            color: colors.foreground,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          children: [
            const TextSpan(text: 'huzeyfa'),
            TextSpan(
              text: '.dev',
              style: TextStyle(color: colors.accentBlue),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopNavLink extends StatefulWidget {
  const _DesktopNavLink({
    required this.link,
    required this.active,
    required this.onTap,
  });

  final NavLink link;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_DesktopNavLink> createState() => _DesktopNavLinkState();
}

class _DesktopNavLinkState extends State<_DesktopNavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final emphasize = widget.active || _hovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Semantics(
          button: true,
          selected: widget.active,
          label: widget.link.name,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.link.name,
                style: TextStyle(
                  fontFamily: PortfolioTypography.sansFamily,
                  fontFamilyFallback: PortfolioTypography.sansFallback,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: emphasize ? colors.foreground : colors.mutedForeground,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: PortfolioMotion.borderTransition,
                curve: PortfolioMotion.standardEase,
                height: 2,
                width: emphasize ? 24 : 0,
                color: colors.accentBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobilePill extends StatelessWidget {
  const _MobilePill({
    required this.activeSectionId,
    required this.sheetOpen,
    required this.onToggle,
    required this.onNavigate,
  });

  final String activeSectionId;
  final bool sheetOpen;
  final VoidCallback onToggle;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final active = NavLinks.byId(activeSectionId);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Positioned(
      left: 0,
      right: 0,
      bottom: PortfolioTokens.space3 + bottomInset,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Material(
            color: colors.background.withValues(alpha: 0.9),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: PortfolioTokens.borderRadius,
              side: BorderSide(color: colors.border.withValues(alpha: 0.8)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSize(
                  duration: PortfolioMotion.effectiveDuration(
                    context,
                    PortfolioMotion.drawerDuration,
                  ),
                  curve: PortfolioMotion.easeDrawer,
                  alignment: Alignment.topCenter,
                  child: sheetOpen
                      ? _MobileLinkList(
                          activeSectionId: activeSectionId,
                          onNavigate: onNavigate,
                        )
                      : const SizedBox(width: double.infinity),
                ),
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: onToggle,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: PortfolioTokens.space3 + 2,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  active.icon,
                                  size: 16,
                                  color: colors.mutedForeground,
                                ),
                                const SizedBox(width: PortfolioTokens.space2 - 2),
                                Flexible(
                                  child: Text(
                                    active.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: PortfolioTypography.sansFamily,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: colors.mutedForeground,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 20,
                        color: colors.border.withValues(alpha: 0.8),
                      ),
                      SizedBox(
                        width: 44,
                        child: IconButton(
                          onPressed: onToggle,
                          tooltip: sheetOpen ? 'Close menu' : 'Open menu',
                          icon: Icon(
                            sheetOpen ? Icons.close : Icons.menu,
                            size: 16,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileLinkList extends StatelessWidget {
  const _MobileLinkList({
    required this.activeSectionId,
    required this.onNavigate,
  });

  final String activeSectionId;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.border.withValues(alpha: 0.6)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PortfolioTokens.space2 - 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final link in NavLinks.primary)
              _MobileLinkTile(
                link: link,
                active: activeSectionId == link.id,
                onTap: () => onNavigate(link.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileLinkTile extends StatelessWidget {
  const _MobileLinkTile({
    required this.link,
    required this.active,
    required this.onTap,
  });

  final NavLink link;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;

    return Material(
      color: active ? colors.muted : Colors.transparent,
      borderRadius: PortfolioTokens.borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: PortfolioTokens.borderRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PortfolioTokens.space3,
            vertical: PortfolioTokens.space2,
          ),
          child: Row(
            children: [
              Icon(
                link.icon,
                size: 16,
                color: active ? colors.accentBlue : colors.mutedForeground,
              ),
              const SizedBox(width: PortfolioTokens.space2 + 2),
              Expanded(
                child: Text(
                  link.name,
                  style: PortfolioTypography.mono(
                    color: active ? colors.foreground : colors.mutedForeground,
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ),
              if (active)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colors.accentBlue,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
