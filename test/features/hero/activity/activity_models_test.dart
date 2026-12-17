import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';

import '../../../support/fakes.dart';

void main() {
  test('parses GitHub activity', () {
    final activity = parsePlatformActivity(
      ActivityPlatform.github,
      githubPayload(),
    );

    expect(activity.total, 1234);
    expect(activity.streak, 7);
    expect(activity.days, hasLength(7));
    expect(activity.days.first.date, '2026-01-01');
    expect(activity.days.first.count, 0);
  });

  test('parses Codeforces activity with peak rating', () {
    final activity = parsePlatformActivity(
      ActivityPlatform.codeforces,
      codeforcesPayload(),
    );

    expect(activity.solved, 640);
    expect(activity.rating, 1300);
    expect(activity.peakRating, 1310);
    expect(activity.total, isNull);
  });

  test('parses LeetCode activity with ranking', () {
    final activity = parsePlatformActivity(
      ActivityPlatform.leetcode,
      leetcodePayload(),
    );

    expect(activity.solved, 345);
    expect(activity.ranking, 123456);
    expect(activity.streak, 5);
  });

  test('clamps levels and drops malformed days', () {
    final activity = parsePlatformActivity(ActivityPlatform.github, {
      'total': 1,
      'streak': 1,
      'days': [
        {'date': '2026-01-01', 'count': 3, 'level': 9},
        {'date': '2026-01-02', 'count': 1, 'level': -2},
        {'missing': 'fields'},
        'not-a-map',
      ],
    });

    expect(activity.days, hasLength(2));
    expect(activity.days[0].level, 4);
    expect(activity.days[1].level, 0);
  });

  test('rejects payloads without a days list', () {
    expect(
      () => parsePlatformActivity(ActivityPlatform.github, {'total': 1}),
      throwsA(isA<ActivityFormatException>()),
    );
    expect(
      () => parsePlatformActivity(ActivityPlatform.github, 'nope'),
      throwsA(isA<ActivityFormatException>()),
    );
  });
}
