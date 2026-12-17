import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/network/json_client.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';
import 'package:portfolio/features/hero/activity/activity_repository.dart';

import '../../../support/fakes.dart';

void main() {
  test('deduplicates in-flight loads and caches settled values', () async {
    var calls = 0;
    final repository = ActivityRepository(
      client: JsonClient(
        fetcher: (uri) async {
          calls++;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return githubPayload();
        },
      ),
    );

    final results = await Future.wait([
      repository.load(ActivityPlatform.github),
      repository.load(ActivityPlatform.github),
      repository.load(ActivityPlatform.github),
    ]);

    expect(calls, 1);
    expect(results.map((r) => r.total), everyElement(1234));

    await repository.load(ActivityPlatform.github);
    expect(calls, 1, reason: 'settled value should be reused');
    expect(repository.cached(ActivityPlatform.github)?.total, 1234);
  });

  test('drops the failed request so a retry hits the network again', () async {
    var calls = 0;
    final repository = ActivityRepository(
      client: JsonClient(
        fetcher: (uri) async {
          calls++;
          if (calls == 1) throw JsonClientException('boom');
          return githubPayload();
        },
      ),
    );

    await expectLater(
      repository.load(ActivityPlatform.github),
      throwsA(isA<JsonClientException>()),
    );

    final retried = await repository.load(ActivityPlatform.github);
    expect(retried.total, 1234);
    expect(calls, 2);
  });
}
