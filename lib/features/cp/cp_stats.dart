import 'package:portfolio/features/hero/activity/activity_models.dart';

/// One row of the "Problems by Difficulty" bar chart.
class CpDifficultyRow {
  const CpDifficultyRow({
    required this.name,
    required this.codeforces,
    required this.leetcode,
  });

  final String name;
  final int codeforces;
  final int leetcode;
}

/// Merged competitive-programming stats — the Flutter equivalent of
/// `useCpStats()` + `CP_FALLBACK` in `hooks/use-coding-stats.ts`.
class CpStats {
  const CpStats({
    required this.cfSolved,
    required this.lcSolved,
    required this.totalSolved,
    required this.cfRank,
    required this.cfPeakRating,
    required this.difficulty,
    required this.progress,
    required this.live,
  });

  final int cfSolved;
  final int lcSolved;
  final int totalSolved;
  final String cfRank;
  final int? cfPeakRating;
  final List<CpDifficultyRow> difficulty;
  final List<YearProgress> progress;

  /// True once both real datasets have loaded.
  final bool live;

  /// `CP_FALLBACK` from `hooks/use-coding-stats.ts` (last refreshed
  /// 2026-10-02).
  static const CpStats fallback = CpStats(
    cfSolved: 620,
    lcSolved: 338,
    totalSolved: 958,
    cfRank: 'Pupil',
    cfPeakRating: 1254,
    difficulty: [
      CpDifficultyRow(name: 'Easy', codeforces: 392, leetcode: 100),
      CpDifficultyRow(name: 'Medium', codeforces: 156, leetcode: 213),
      CpDifficultyRow(name: 'Hard', codeforces: 72, leetcode: 25),
    ],
    progress: [
      YearProgress(year: '2024', problems: 225),
      YearProgress(year: '2025', problems: 496),
      YearProgress(year: '2026', problems: 620),
    ],
    live: false,
  );

  /// Merges each platform independently so one API being down still shows the
  /// other's real numbers — mirrors `useCpStats`.
  factory CpStats.merge({
    PlatformActivity? codeforces,
    PlatformActivity? leetcode,
  }) {
    if (codeforces == null && leetcode == null) return fallback;

    final cfSolved = codeforces?.solved ?? fallback.cfSolved;
    final lcSolved = leetcode?.solved ?? fallback.lcSolved;
    final cfDiff = codeforces?.difficulty;
    final lcDiff = leetcode?.difficulty;
    final [fallbackEasy, fallbackMedium, fallbackHard] = fallback.difficulty;

    return CpStats(
      cfSolved: cfSolved,
      lcSolved: lcSolved,
      totalSolved: cfSolved + lcSolved,
      cfRank: codeforces?.rank ?? fallback.cfRank,
      cfPeakRating: codeforces != null
          ? codeforces.peakRating
          : fallback.cfPeakRating,
      difficulty: [
        CpDifficultyRow(
          name: 'Easy',
          codeforces: cfDiff?.easy ?? fallbackEasy.codeforces,
          leetcode: lcDiff?.easy ?? fallbackEasy.leetcode,
        ),
        CpDifficultyRow(
          name: 'Medium',
          codeforces: cfDiff?.medium ?? fallbackMedium.codeforces,
          leetcode: lcDiff?.medium ?? fallbackMedium.leetcode,
        ),
        CpDifficultyRow(
          name: 'Hard',
          codeforces: cfDiff?.hard ?? fallbackHard.codeforces,
          leetcode: lcDiff?.hard ?? fallbackHard.leetcode,
        ),
      ],
      progress: (codeforces?.progress?.isNotEmpty ?? false)
          ? codeforces!.progress!
          : fallback.progress,
      live: codeforces != null && leetcode != null,
    );
  }
}
