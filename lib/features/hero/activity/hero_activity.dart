import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_density.dart';
import 'package:portfolio/core/theme/portfolio_motion.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/core/theme/portfolio_typography.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';
import 'package:portfolio/features/hero/activity/activity_tabs.dart';

/// Below-the-fold "Recent activity" block: the mono eyebrow with its drawn-in
/// rule, then the GitHub / Codeforces / LeetCode tabs.
class HeroActivity extends StatelessWidget {
  const HeroActivity({super.key, required this.repository});

  final ActivityRepository repository;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final rem = context.rem;
    final width = MediaQuery.sizeOf(context).width;

    final horizontalPadding = width >= PortfolioTokens.bpLarge
        ? rem(32)
        : width >= PortfolioTokens.bpSmall
        ? rem(24)
        : rem(16);

    return Padding(
      padding: EdgeInsets.only(
        left: horizontalPadding,
        right: horizontalPadding,
        bottom: rem(96), // pb-24
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: rem(PortfolioTokens.maxWidth3xl)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'RECENT ACTIVITY',
                    style: PortfolioTypography.dividerLabel(colors),
                  ),
                  SizedBox(width: rem(PortfolioTokens.space4)),
                  Expanded(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: PortfolioMotion.effectiveDuration(
                        context,
                        const Duration(milliseconds: 900),
                      ),
                      curve: PortfolioMotion.heroRiseCurve,
                      builder: (context, t, _) => Transform.scale(
                        alignment: Alignment.centerLeft,
                        scaleX: t,
                        child: Container(height: 1, color: colors.border),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: rem(PortfolioTokens.space4)),
              ActivityTabs(repository: repository),
            ],
          ),
        ),
      ),
    );
  }
}
