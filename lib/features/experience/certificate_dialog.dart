import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/experience_data.dart';
import 'package:portfolio/core/data/site_info.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:url_launcher/url_launcher.dart';

/// Certificate lightbox, ported from the Radix Dialog in
/// `components/sections/experience.tsx`: dimmed overlay, centered card with
/// the full certificate image, footer title/issuer and "Open full size" /
/// "✅ Verify credential" links, plus a close button at the top-right.
class CertificateDialog extends StatelessWidget {
  const CertificateDialog({super.key, required this.cert, required this.onClose});

  final Certification cert;
  final VoidCallback onClose;

  static const List<BoxShadow> _imageShadow = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 20),
      blurRadius: 25,
      spreadRadius: -5,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      offset: Offset(0, 8),
      blurRadius: 10,
      spreadRadius: -6,
    ),
  ];

  Future<void> _open(BuildContext context, String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open that link.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= PortfolioTokens.bpSmall;
    // `sm:max-w-lg` = 32rem; below `sm` the content is `w-full`.
    final contentWidth = wide ? rem(512) : size.width;
    final horizontalInset = rem(24); // p-6

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: contentWidth),
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: '${cert.title} certificate',
          child: Material(
            color: colors.background,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(rem(PortfolioTokens.radius)),
              side: BorderSide(color: colors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      color: colors.muted.withValues(alpha: 0.3),
                      padding: EdgeInsets.all(horizontalInset),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: size.height * 0.8 - horizontalInset * 2,
                          ),
                          child: AspectRatio(
                            aspectRatio: cert.aspectRatio,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  rem(PortfolioTokens.radius),
                                ),
                                boxShadow: _imageShadow,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  rem(PortfolioTokens.radius),
                                ),
                                child: Image.asset(
                                  cert.imageAsset,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.medium,
                                  semanticLabel: '${cert.title} certificate',
                                  errorBuilder: (context, error, stack) =>
                                      ColoredBox(
                                        color: colors.muted,
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          color: colors.mutedForeground,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: rem(16) - rem(8),
                      right: rem(16) - rem(8),
                      child: _CloseButton(onTap: onClose),
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.border, width: 1),
                    ),
                    color: colors.card,
                  ),
                  padding: EdgeInsets.all(horizontalInset),
                  child: wide
                      ? _DesktopFooter(
                          cert: cert,
                          onOpen: (url) => _open(context, url),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _FooterText(cert: cert),
                            SizedBox(height: rem(12)), // gap-3
                            _FooterLinks(
                              cert: cert,
                              onOpen: (url) => _open(context, url),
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

/// `sm:flex-row sm:items-center justify-between gap-3`: both children are flex
/// items with `flex-shrink: 1`, so when the title + links don't fit, they
/// shrink proportionally to their natural widths (Tailwind/Flexbox behavior).
class _DesktopFooter extends StatelessWidget {
  const _DesktopFooter({required this.cert, required this.onOpen});

  final Certification cert;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final rem = context.rem;
    final gap = rem(12);
    final scaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - gap;
        final textNatural = _FooterText.naturalWidth(context, cert, scaler);
        final linksNatural = _FooterLinks.naturalWidth(
          context,
          cert,
          scaler,
          gap,
        );
        final total = textNatural + linksNatural;
        var textFlex = 1;
        var linksFlex = 1;
        if (total > available && available > 0) {
          final scale = available / total;
          textFlex = (textNatural * scale * 10).ceil().clamp(1, 1 << 20);
          linksFlex = (linksNatural * scale * 10).ceil().clamp(1, 1 << 20);
        } else if (total > 0) {
          textFlex = (textNatural * 10).round().clamp(1, 1 << 20);
          linksFlex = (linksNatural * 10).round().clamp(1, 1 << 20);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              flex: textFlex,
              fit: FlexFit.loose,
              child: _FooterText(cert: cert),
            ),
            SizedBox(width: gap),
            Flexible(
              flex: linksFlex,
              fit: FlexFit.loose,
              child: _FooterLinks(cert: cert, onOpen: onOpen),
            ),
          ],
        );
      },
    );
  }
}

class _FooterText extends StatelessWidget {
  const _FooterText({required this.cert});

  final Certification cert;

  static double naturalWidth(
    BuildContext context,
    Certification cert,
    TextScaler scaler,
  ) {
    final rem = context.rem;
    final colors = context.portfolioColors;
    final titleStyle = TextStyle(
      fontFamily: PortfolioTypography.sansFamily,
      fontFamilyFallback: PortfolioTypography.sansFallback,
      fontSize: rem(18),
      height: 28 / 18,
      fontWeight: FontWeight.w600,
      color: colors.foreground,
    );
    final subStyle = TextStyle(
      fontFamily: PortfolioTypography.sansFamily,
      fontFamilyFallback: PortfolioTypography.sansFallback,
      fontSize: rem(14),
      height: 20 / 14,
      color: colors.mutedForeground,
    );
    final title = _measure(context, cert.title, titleStyle, scaler);
    final sub = _measure(
      context,
      '${cert.issuer} • ${cert.date}',
      subStyle,
      scaler,
    );
    return title > sub ? title : sub;
  }

  static double _measure(
    BuildContext context,
    String text,
    TextStyle style,
    TextScaler scaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          cert.title,
          style: TextStyle(
            fontFamily: PortfolioTypography.sansFamily,
            fontFamilyFallback: PortfolioTypography.sansFallback,
            fontSize: rem(18),
            height: 28 / 18,
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        Text(
          '${cert.issuer} • ${cert.date}',
          style: TextStyle(
            fontFamily: PortfolioTypography.sansFamily,
            fontFamilyFallback: PortfolioTypography.sansFallback,
            fontSize: rem(14),
            height: 20 / 14,
            color: colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _FooterLinks extends StatelessWidget {
  const _FooterLinks({required this.cert, required this.onOpen});

  final Certification cert;
  final ValueChanged<String> onOpen;

  static double naturalWidth(
    BuildContext context,
    Certification cert,
    TextScaler scaler,
    double gap,
  ) {
    final rem = context.rem;
    final style = TextStyle(
      fontFamily: PortfolioTypography.sansFamily,
      fontFamilyFallback: PortfolioTypography.sansFallback,
      fontSize: rem(14),
      height: 20 / 14,
      fontWeight: FontWeight.w500,
    );
    final labels = <String>[
      'Open full size',
      if (cert.credentialUrl != null && cert.credentialUrl!.isNotEmpty)
        '✅ Verify credential',
    ];
    var width = 0.0;
    for (var i = 0; i < labels.length; i++) {
      if (i > 0) width += gap;
      final painter = TextPainter(
        text: TextSpan(text: labels[i], style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      width += painter.width;
    }
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final credentialUrl = cert.credentialUrl;
    final hasCredential = credentialUrl != null && credentialUrl.isNotEmpty;
    TextStyle linkStyle(Color color) => TextStyle(
      fontFamily: PortfolioTypography.sansFamily,
      fontFamilyFallback: PortfolioTypography.sansFallback,
      fontSize: rem(14),
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      color: color,
    );

    // `flex flex-wrap gap-3`: 12px between links both horizontally and when
    // wrapped, so each link gets its own row when the container is narrow.
    return Wrap(
      spacing: rem(12),
      runSpacing: rem(12),
      children: [
        _DialogLink(
          label: 'Open full size',
          style: linkStyle(colors.accentBlue),
          onTap: () => onOpen('${SiteInfo.baseUrl}${cert.imagePath}'),
        ),
        if (hasCredential)
          _DialogLink(
            label: '✅ Verify credential',
            style: linkStyle(colors.emerald),
            onTap: () => onOpen(credentialUrl),
          ),
      ],
    );
  }
}

class _CloseButton extends StatefulWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_CloseButton> createState() => _CloseButtonState();
}

class _CloseButtonState extends State<_CloseButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    return Semantics(
      button: true,
      label: 'Close',
      child: Tooltip(
        message: 'Close',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: Padding(
              padding: EdgeInsets.all(rem(8)),
              child: AnimatedOpacity(
                duration: PortfolioMotion.effectiveDuration(
                  context,
                  PortfolioMotion.hoverTransition,
                ),
                opacity: _hovered ? 1 : 0.7,
                child: Icon(
                  Icons.close,
                  size: rem(16),
                  color: colors.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogLink extends StatefulWidget {
  const _DialogLink({
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  State<_DialogLink> createState() => _DialogLinkState();
}

class _DialogLinkState extends State<_DialogLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.style.color;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Text(
          widget.label,
          style: widget.style.copyWith(
            decoration: _hovered ? TextDecoration.underline : null,
            decorationColor: color,
          ),
        ),
      ),
    );
  }
}
