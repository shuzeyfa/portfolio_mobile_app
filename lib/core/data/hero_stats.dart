/// Hero stat values, kept in sync with the Next.js source.
///
/// * Project and certification counts are the lengths of the exported lists in
///   `components/sections/projects.tsx` and `components/sections/experience.tsx`.
/// * Competitive-programming numbers are `CP_FALLBACK` from
///   `hooks/use-coding-stats.ts` (last refreshed 2026-10-02). The hero replaces
///   them with live values from `/api/codeforces` and `/api/leetcode`; each
///   platform falls back independently.
abstract final class HeroStats {
  static const int projectsShipped = 8;
  static const int certifications = 5;

  static const int codeforcesSolved = 620;
  static const int leetcodeSolved = 338;
  static const int peakCodeforcesRating = 1254;
}
