import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/data/site_info.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';
import 'package:portfolio/features/hero/activity/contribution_heatmap.dart';
import 'package:portfolio/shared/widgets/dashed_card.dart';
import 'package:url_launcher/url_launcher.dart';

/// One tab's card: platform header, @handle link, and the contribution graph
/// with loading / error / empty states — ported from the three
/// `*-activity.tsx` components.
class ActivityPanel extends StatefulWidget {
  const ActivityPanel({
    super.key,
    required this.platform,
    required this.repository,
  });

  final ActivityPlatform platform;
  final ActivityRepository repository;

  @override
  State<ActivityPanel> createState() => _ActivityPanelState();
}

class _ActivityPanelState extends State<ActivityPanel> {
  PlatformActivity? _data;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    final cached = widget.repository.cached(widget.platform);
    if (cached != null) {
      _data = cached;
      _loading = false;
    } else {
      _fetch();
    }
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final data = await widget.repository.load(widget.platform);
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  String get _title => switch (widget.platform) {
    ActivityPlatform.github => 'GitHub',
    ActivityPlatform.codeforces => 'Codeforces',
    ActivityPlatform.leetcode => 'LeetCode',
  };

  String get _handle => switch (widget.platform) {
    ActivityPlatform.github => SiteInfo.githubHandle,
    ActivityPlatform.codeforces => SiteInfo.codeforcesHandle,
    ActivityPlatform.leetcode => SiteInfo.leetcodeHandle,
  };

  String get _profileUrl => switch (widget.platform) {
    ActivityPlatform.github => SiteInfo.githubProfile,
    ActivityPlatform.codeforces => SiteInfo.codeforcesProfile,
    ActivityPlatform.leetcode => SiteInfo.leetcodeProfile,
  };

  String get _unit =>
      widget.platform == ActivityPlatform.github ? 'contribution' : 'submission';

  String get _subtitle {
    final data = _data;
    if (_loading) {
      return switch (widget.platform) {
        ActivityPlatform.github => 'Loading activity…',
        _ => 'Loading submissions…',
      };
    }
    if (_error || data == null) {
      return switch (widget.platform) {
        ActivityPlatform.github => 'Live graph unavailable right now',
        _ => 'Unavailable right now',
      };
    }
    return switch (widget.platform) {
      ActivityPlatform.github =>
        '${formatCount(data.total ?? 0)} contributions · ${data.streak}-day streak',
      ActivityPlatform.leetcode =>
        '${formatCount(data.solved ?? 0)} solved · ${data.streak}-day streak'
            ' · rank ${formatCount(data.ranking ?? 0)}',
      ActivityPlatform.codeforces =>
        '${formatCount(data.solved ?? 0)} solved · ${data.streak}-day streak'
            '${data.rating != null ? ' · rating ${data.rating}' : ''}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;

    return DashedCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PortfolioTokens.space4,
              vertical: PortfolioTokens.space3,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _title,
                        style: TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w500,
                          color: colors.foreground,
                        ),
                      ),
                      Text(
                        _subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                _ProfileLink(
                  handle: _handle,
                  url: _profileUrl,
                  color: colors.mutedForeground,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.border),
          Padding(
            padding: const EdgeInsets.all(PortfolioTokens.space4),
            child: _body(context),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final colors = context.portfolioColors;
    if (_loading) return const _Skeleton();
    if (_error || _data == null) {
      final (String message, String action) = widget.platform ==
              ActivityPlatform.github
          ? ("Couldn't load the graph —", 'view it on GitHub')
          : ("Couldn't load —", 'view profile');
      return Semantics(
        button: true,
        label: 'Open $_title profile',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openProfile,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: PortfolioTokens.space6,
            ),
            child: Text.rich(
              TextSpan(
                text: '$message ',
                style: TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: colors.mutedForeground,
                ),
                children: [
                  TextSpan(
                    text: action,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: colors.accentBlue,
                      decoration: TextDecoration.underline,
                      decorationColor: colors.accentBlue.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return ContributionHeatmap(days: _data!.days, unit: _unit);
  }

  Future<void> _openProfile() async {
    await launchUrl(Uri.parse(_profileUrl), mode: LaunchMode.externalApplication);
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    required this.handle,
    required this.url,
    required this.color,
  });

  final String handle;
  final String url;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Semantics(
          label: 'Open $handle profile',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '@$handle',
                style: PortfolioTypography.mono(color: color, fontSize: 12),
              ),
              const SizedBox(width: 2),
              Icon(Icons.arrow_outward, size: 14, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatefulWidget {
  const _Skeleton();

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (PortfolioMotion.reduceMotion(context)) {
      _pulse.value = 0.5;
    } else {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    return FadeTransition(
      opacity: Tween(begin: 0.5, end: 1.0).animate(_pulse),
      child: Container(
        height: 122,
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.muted.withValues(alpha: 0.5),
          borderRadius: PortfolioTokens.borderRadius,
        ),
      ),
    );
  }
}

/// `toLocaleString()`-style grouping for the header counts.
String formatCount(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
