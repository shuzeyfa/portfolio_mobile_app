import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_colors.dart';
import 'package:portfolio/core/theme/portfolio_tokens.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';

/// Contribution calendar from `components/sections/heatmap.tsx`: 53 Sunday-
/// aligned week columns of 12px cells with 3px gaps, a single-hue blue ramp, a
/// Less/More legend, and a hover/tap tooltip.
class ContributionHeatmap extends StatefulWidget {
  const ContributionHeatmap({
    super.key,
    required this.days,
    this.unit = 'contribution',
  });

  final List<HeatDay> days;

  /// Singular noun for tooltips and the accessibility label.
  final String unit;

  @override
  State<ContributionHeatmap> createState() => _ContributionHeatmapState();
}

const double _cellSize = 12;
const double _cellGap = 3;
const double _cellStride = _cellSize + _cellGap;

class _HoveredCell {
  const _HoveredCell({
    required this.week,
    required this.day,
    required this.entry,
  });

  final int week;
  final int day;
  final HeatDay entry;
}

class _ContributionHeatmapState extends State<ContributionHeatmap> {
  _HoveredCell? _hovered;

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weeks = _buildWeeks(widget.days);
    final total = widget.days.fold<int>(0, (sum, day) => sum + day.count);

    return Semantics(
      label: '$total ${widget.unit}s in the last year',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var weekIndex = 0;
                        weekIndex < weeks.length;
                        weekIndex++)
                      Padding(
                        padding: EdgeInsets.only(
                          right: weekIndex == weeks.length - 1 ? 0 : _cellGap,
                        ),
                        child: Column(
                          children: [
                            for (var dayIndex = 0;
                                dayIndex < weeks[weekIndex].length;
                                dayIndex++)
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: dayIndex == 6 ? 0 : _cellGap,
                                ),
                                child: _cell(
                                  context,
                                  colors,
                                  isDark,
                                  weeks[weekIndex][dayIndex],
                                  weekIndex,
                                  dayIndex,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (_hovered != null)
                  Positioned(
                    left: _hovered!.week * _cellStride + _cellSize / 2,
                    top: _hovered!.day * _cellStride,
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, -1.35),
                      child: _Tooltip(
                        unit: widget.unit,
                        entry: _hovered!.entry,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: PortfolioTokens.space3),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Less', style: _legendStyle(colors)),
              const SizedBox(width: 4),
              for (var level = 0; level <= 4; level++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Container(
                    width: _cellSize,
                    height: _cellSize,
                    decoration: BoxDecoration(
                      color: _levelColor(level, colors, isDark),
                      borderRadius: PortfolioTokens.heatmapCellBorderRadius,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              Text('More', style: _legendStyle(colors)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(
    BuildContext context,
    PortfolioColors colors,
    bool isDark,
    HeatDay? day,
    int weekIndex,
    int dayIndex,
  ) {
    final isHovered =
        _hovered?.week == weekIndex && _hovered?.day == dayIndex;

    if (day == null) {
      return const SizedBox(width: _cellSize, height: _cellSize);
    }

    return MouseRegion(
      onEnter: (_) => _show(weekIndex, dayIndex, day),
      onExit: (_) => _hide(),
      cursor: SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => isHovered
            ? _hide()
            : _show(weekIndex, dayIndex, day),
        child: AnimatedScale(
          scale: isHovered ? 1.35 : 1,
          duration: const Duration(milliseconds: 150),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: _cellSize,
            height: _cellSize,
            decoration: BoxDecoration(
              color: _levelColor(day.level, colors, isDark),
              borderRadius: PortfolioTokens.heatmapCellBorderRadius,
              border: isHovered
                  ? Border.all(
                      color: PortfolioPalette.blue500.withValues(alpha: 0.5),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  void _show(int week, int day, HeatDay entry) {
    setState(() => _hovered = _HoveredCell(week: week, day: day, entry: entry));
  }

  void _hide() {
    if (_hovered == null) return;
    setState(() => _hovered = null);
  }

  static TextStyle _legendStyle(PortfolioColors colors) => TextStyle(
    fontSize: 12,
    height: 16 / 12,
    color: colors.mutedForeground,
  );
}

Color _levelColor(int level, PortfolioColors colors, bool isDark) {
  return switch (level) {
    0 => colors.muted,
    1 => isDark ? PortfolioPalette.blue900 : PortfolioPalette.blue200,
    2 => isDark ? PortfolioPalette.blue700 : PortfolioPalette.blue300,
    3 => isDark ? PortfolioPalette.blue600 : PortfolioPalette.blue400,
    _ => isDark ? PortfolioPalette.blue400 : PortfolioPalette.blue600,
  };
}

/// Sunday-aligned weeks from a chronological day list, padded with nulls.
List<List<HeatDay?>> _buildWeeks(List<HeatDay> days) {
  final weeks = <List<HeatDay?>>[];
  var current = <HeatDay?>[];

  for (var i = 0; i < days.length; i++) {
    if (i == 0) {
      // Dart: Monday=1 … Sunday=7; JS getUTCDay: Sunday=0 … Saturday=6.
      final weekday = days[i].utcDate.weekday % 7;
      current = List<HeatDay?>.filled(weekday, null, growable: true);
    }
    current.add(days[i]);
    if (current.length == 7) {
      weeks.add(current);
      current = <HeatDay?>[];
    }
  }

  if (current.isNotEmpty) {
    while (current.length < 7) {
      current.add(null);
    }
    weeks.add(current);
  }
  return weeks;
}

class _Tooltip extends StatelessWidget {
  const _Tooltip({required this.unit, required this.entry});

  final String unit;
  final HeatDay entry;

  static const List<String> _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.portfolioColors;
    final date = entry.utcDate;
    final label =
        '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} '
        '${date.day}, ${date.year}';
    final count = entry.count == 0
        ? 'No ${unit}s'
        : '${entry.count} $unit${entry.count == 1 ? '' : 's'}';

    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: colors.popover,
          borderRadius: PortfolioTokens.borderRadius,
          border: Border.all(color: colors.border),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              offset: Offset(0, 4),
              blurRadius: 6,
              spreadRadius: -1,
            ),
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              offset: Offset(0, 2),
              blurRadius: 4,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w500,
                color: colors.popoverForeground,
              ),
            ),
            Text(
              ' · $label',
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                color: colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
