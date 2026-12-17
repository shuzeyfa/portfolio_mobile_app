import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Raised for non-2xx responses or bodies that aren't JSON.
class JsonClientException implements Exception {
  JsonClientException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The HTTP seam: tests inject a fake instead of hitting the network.
typedef JsonFetcher = Future<Object?> Function(Uri uri);

/// Minimal JSON GET client built on `dart:io` — no package dependency.
///
/// The app talks to the deployed Next.js API routes
/// (`/api/github|codeforces|leetcode`), which return normalized JSON.
class JsonClient {
  JsonClient({
    JsonFetcher? fetcher,
    this.timeout = const Duration(seconds: 15),
  }) : _fetcher = fetcher ?? _httpGet;

  final JsonFetcher _fetcher;
  final Duration timeout;

  Future<Object?> get(String url) async {
    final uri = Uri.parse(url);
    try {
      return await _fetcher(uri).timeout(timeout);
    } on TimeoutException {
      throw JsonClientException('The request timed out.');
    } on JsonClientException {
      rethrow;
    } catch (error) {
      throw JsonClientException('Network error: $error');
    }
  }

  static Future<Object?> _httpGet(Uri uri) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10)
      ..idleTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      final decoded = body.isEmpty ? null : jsonDecode(body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map && decoded['error'] != null
            ? decoded['error'].toString()
            : 'Request failed (${response.statusCode})';
        throw JsonClientException(message);
      }
      return decoded;
    } on FormatException {
      throw JsonClientException('Unexpected response format.');
    } finally {
      client.close(force: true);
    }
  }
}
