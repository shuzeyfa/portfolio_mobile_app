/// Models for the coding-activity endpoints, mirroring `lib/coding-stats.ts`
/// and `lib/heatmap.ts` in the Next.js repo.
library;

enum ActivityPlatform { github, codeforces, leetcode }

/// One calendar day in a contribution graph.
class HeatDay {
  const HeatDay({
    required this.date,
    required this.count,
    required this.level,
  });

  /// `YYYY-MM-DD` in UTC, as returned by the API.
  final String date;
  final int count;

  /// 0–4 intensity bucket, already computed by the API.
  final int level;

  DateTime get utcDate => DateTime.parse('${date}T00:00:00Z');
}

/// Problems solved by difficulty, per platform (`Difficulty` in
/// `lib/coding-stats.ts`).
class DifficultyBreakdown {
  const DifficultyBreakdown({
    required this.easy,
    required this.medium,
    required this.hard,
  });

  final int easy;
  final int medium;
  final int hard;
}

/// One point of the cumulative Codeforces progress chart.
class YearProgress {
  const YearProgress({required this.year, required this.problems});

  final String year;
  final int problems;
}

/// Normalized payload for one platform.
class PlatformActivity {
  const PlatformActivity({
    required this.days,
    required this.streak,
    this.total,
    this.solved,
    this.ranking,
    this.rating,
    this.peakRating,
    this.rank,
    this.difficulty,
    this.progress,
  });

  final List<HeatDay> days;
  final int streak;

  /// GitHub contribution total.
  final int? total;

  /// Problems solved (Codeforces / LeetCode).
  final int? solved;
  final int? ranking;

  /// Current Codeforces rating.
  final int? rating;

  /// Best-ever Codeforces rating (the hero's "Peak CF Rating").
  final int? peakRating;

  /// Peak rank title-cased (Codeforces), e.g. "Pupil".
  final String? rank;

  /// Codeforces maps problems to easy/medium/hard by rating; LeetCode by its
  /// own labels.
  final DifficultyBreakdown? difficulty;

  /// Cumulative Codeforces problems solved, by ascending year.
  final List<YearProgress>? progress;
}

class ActivityFormatException implements Exception {
  ActivityFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

int _readInt(Object? value) {
  final parsed = value is num ? value.toInt() : int.tryParse('$value');
  if (parsed == null || parsed < 0) {
    throw ActivityFormatException('Unexpected count in activity payload.');
  }
  return parsed;
}

int? _readOptionalInt(Object? value) {
  if (value == null) return null;
  final parsed = value is num ? value.toInt() : int.tryParse('$value');
  return parsed == null || parsed < 0 ? null : parsed;
}

DifficultyBreakdown? _readDifficulty(Object? value) {
  if (value is! Map) return null;
  return DifficultyBreakdown(
    easy: _readOptionalInt(value['easy']) ?? 0,
    medium: _readOptionalInt(value['medium']) ?? 0,
    hard: _readOptionalInt(value['hard']) ?? 0,
  );
}

List<YearProgress>? _readProgress(Object? value) {
  if (value is! List) return null;
  final entries = <YearProgress>[];
  for (final entry in value) {
    if (entry is! Map) continue;
    final year = entry['year'];
    final problems = entry['problems'];
    if (year is! String || problems is! num) continue;
    entries.add(YearProgress(year: year, problems: problems.toInt()));
  }
  return entries;
}

List<HeatDay> _readDays(Object? value) {
  if (value is! List) {
    throw ActivityFormatException('Activity payload is missing its days list.');
  }
  return value.flatMap<HeatDay>((entry) {
    if (entry is! Map) return const [];
    final date = entry['date'];
    if (date is! String) return const [];
    final count = entry['count'];
    if (count is! num) return const [];
    final level = entry['level'];
    return [
      HeatDay(
        date: date,
        count: count.toInt(),
        level: level is num ? level.toInt().clamp(0, 4) : 0,
      ),
    ];
  }).toList(growable: false);
}

/// Validates and parses one platform's JSON into [PlatformActivity].
PlatformActivity parsePlatformActivity(
  ActivityPlatform platform,
  Object? payload,
) {
  if (payload is! Map) {
    throw ActivityFormatException('Unexpected activity response.');
  }

  final days = _readDays(payload['days']);

  switch (platform) {
    case ActivityPlatform.github:
      return PlatformActivity(
        days: days,
        streak: _readInt(payload['streak']),
        total: _readInt(payload['total']),
      );
    case ActivityPlatform.codeforces:
      return PlatformActivity(
        days: days,
        streak: _readInt(payload['streak']),
        solved: _readInt(payload['solved']),
        rating: _readOptionalInt(payload['rating']),
        peakRating: _readOptionalInt(payload['peakRating']),
        rank: payload['rank'] is String ? payload['rank'] as String : null,
        difficulty: _readDifficulty(payload['difficulty']),
        progress: _readProgress(payload['progress']),
      );
    case ActivityPlatform.leetcode:
      return PlatformActivity(
        days: days,
        streak: _readInt(payload['streak']),
        solved: _readInt(payload['solved']),
        ranking: _readOptionalInt(payload['ranking']),
        difficulty: _readDifficulty(payload['difficulty']),
      );
  }
}

extension _FlatMap<T> on List<T> {
  List<R> flatMap<R>(Iterable<R> Function(T value) transform) {
    return [for (final value in this) ...transform(value)];
  }
}
