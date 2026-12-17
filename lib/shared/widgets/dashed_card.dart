import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/shared/widgets/dashed_border.dart';

/// Portfolio card shell: `bg-card` + dashed border at rest, foreground/40 when
/// hovered or pressed. Matches the dashed card pattern used across sections.
///
/// Padding and content layout stay with the caller — this widget is only the
/// framed surface (the shadcn `Card` + `border-dashed` overrides on the site).
class DashedCard extends StatefulWidget {
  const DashedCard({
    super.key,
    required this.child,
    this.onTap,
    this.onHoverChanged,
    this.padding,
    this.clipBehavior = Clip.antiAlias,
    this.backgroundColor,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Notifies a parent that needs to react to hover (e.g. a card whose child
  /// chrome colorizes alongside the border).
  final ValueChanged<bool>? onHoverChanged;
  final EdgeInsetsGeometry? padding;
  final Clip clipBehavior;

  /// Defaults to [PortfolioColors.card].
  final Color? backgroundColor;

  @override
  State<DashedCard> createState() => _DashedCardState();
}

class _DashedCardState extends State<DashedCard> {
  bool _hovered = false;
  bool _pressed = false;

  bool get _active => _hovered || _pressed;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
    widget.onHoverChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final borderColor = _active ? colors.borderHover : colors.border;
    final background = widget.backgroundColor ?? colors.card;

    Widget content = AnimatedContainer(
      duration: PortfolioMotion.borderTransition,
      curve: PortfolioMotion.standardEase,
      decoration: BoxDecoration(
        color: background,
        borderRadius: PortfolioTokens.borderRadius,
      ),
      clipBehavior: widget.clipBehavior,
      child: DashedBorder(
        color: borderColor,
        child: Padding(
          padding: widget.padding ?? EdgeInsets.zero,
          child: widget.child,
        ),
      ),
    );

    if (widget.onTap == null) {
      return MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: content,
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: content,
      ),
    );
  }
}
