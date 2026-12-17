import 'package:portfolio/core/data/site_info.dart';
import 'package:portfolio/core/network/json_client.dart';
import 'package:portfolio/features/hero/activity/activity_models.dart';

/// Loads the coding-activity endpoints, deduplicating in-flight requests and
/// caching settled values — the Flutter equivalent of the `loadOnce` map in
/// `hooks/use-coding-stats.ts`, so the hero stats and the activity panels share
/// one fetch per platform.
class ActivityRepository {
  ActivityRepository({JsonClient? client}) : _client = client ?? JsonClient();

  final JsonClient _client;
  final Map<ActivityPlatform, Future<PlatformActivity>> _inflight = {};
  final Map<ActivityPlatform, PlatformActivity> _settled = {};

  static const Map<ActivityPlatform, String> _paths = {
    ActivityPlatform.github: '/api/github',
    ActivityPlatform.codeforces: '/api/codeforces',
    ActivityPlatform.leetcode: '/api/leetcode',
  };

  /// A previously loaded payload, if any (renders without a skeleton).
  PlatformActivity? cached(ActivityPlatform platform) => _settled[platform];

  Future<PlatformActivity> load(ActivityPlatform platform) {
    final settled = _settled[platform];
    if (settled != null) return Future.value(settled);

    final inflight = _inflight[platform];
    if (inflight != null) return inflight;

    final request = _fetch(platform);
    _inflight[platform] = request;
    return request.whenComplete(() => _inflight.remove(platform));
  }

  Future<PlatformActivity> _fetch(ActivityPlatform platform) async {
    final url = '${SiteInfo.baseUrl}${_paths[platform]}';
    final payload = await _client.get(url);
    final parsed = parsePlatformActivity(platform, payload);
    _settled[platform] = parsed;
    return parsed;
  }
}
