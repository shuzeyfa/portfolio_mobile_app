import 'package:portfolio/core/network/json_client.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';

/// Repository whose requests fail immediately — used by tests that pump the
/// whole app so no test ever reaches the network.
ActivityRepository offlineRepository() => ActivityRepository(
  client: JsonClient(
    fetcher: (uri) async => throw JsonClientException('offline'),
  ),
);

/// Repository serving canned activity payloads keyed by endpoint path.
ActivityRepository fakeRepository({
  Map<String, Object?>? responses,
  void Function(Uri uri)? onRequest,
}) {
  return ActivityRepository(
    client: JsonClient(
      fetcher: (uri) async {
        onRequest?.call(uri);
        final body = responses?[uri.path];
        if (body == null) throw JsonClientException('missing ${uri.path}');
        return body;
      },
    ),
  );
}

/// A minimal valid day list for a heatmap.
List<Map<String, Object?>> sampleDays({int days = 7}) {
  final start = DateTime.utc(2026, 1, 1);
  return [
    for (var i = 0; i < days; i++)
      {
        'date': start.add(Duration(days: i)).toIso8601String().substring(0, 10),
        'count': i % 3,
        'level': i % 5,
      },
  ];
}

Map<String, Object?> githubPayload() => {
  'total': 1234,
  'streak': 7,
  'days': sampleDays(),
};

Map<String, Object?> codeforcesPayload() => {
  'solved': 640,
  'streak': 3,
  'rating': 1300,
  'peakRating': 1310,
  'rank': 'Pupil',
  'difficulty': {'easy': 392, 'medium': 156, 'hard': 72},
  'progress': [
    {'year': '2024', 'problems': 225},
    {'year': '2025', 'problems': 496},
    {'year': '2026', 'problems': 640},
  ],
  'days': sampleDays(),
};

Map<String, Object?> leetcodePayload() => {
  'solved': 345,
  'streak': 5,
  'ranking': 123456,
  'difficulty': {'easy': 100, 'medium': 213, 'hard': 25},
  'days': sampleDays(),
};

Map<String, Map<String, Object?>> allActivity() => {
  '/api/github': githubPayload(),
  '/api/codeforces': codeforcesPayload(),
  '/api/leetcode': leetcodePayload(),
};

/// Builds heatmap days from [sampleDays] without going through the parser.
List<HeatDay> parseDays(List<Map<String, Object?>> raw) => [
  for (final day in raw)
    HeatDay(
      date: day['date']! as String,
      count: day['count']! as int,
      level: day['level']! as int,
    ),
];
