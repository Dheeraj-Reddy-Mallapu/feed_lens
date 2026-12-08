import 'dart:convert';

import 'package:crypto/crypto.dart';

class UrlCanonicalizer {
  static const _trackingParams = {
    'utm_source',
    'utm_medium',
    'utm_campaign',
    'utm_term',
    'utm_content',
    'utm_id',
    'fbclid',
    'gclid',
    'mc_cid',
    'mc_eid',
    'service',
    'ref',
    'source',
  };

  static String canonicalize(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return trimmed;

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return trimmed;

    final filteredQuery = Map<String, String>.fromEntries(
      uri.queryParameters.entries.where(
        (entry) => !_trackingParams.contains(entry.key.toLowerCase()),
      ),
    );

    var normalizedPath = uri.path;
    if (normalizedPath.length > 1 && normalizedPath.endsWith('/')) {
      normalizedPath = normalizedPath.substring(0, normalizedPath.length - 1);
    }

    final scheme = uri.scheme == 'http' ? 'https' : uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();

    final rebuilt = Uri(
      scheme: scheme,
      host: host,
      port: uri.hasPort && uri.port != 80 && uri.port != 443 ? uri.port : null,
      path: normalizedPath,
      queryParameters: filteredQuery.isEmpty ? null : filteredQuery,
    );

    return rebuilt.toString();
  }

  static String contentHash({
    required String title,
    required DateTime publishedAt,
  }) {
    final normalizedTitle = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final dayBucket =
        '${publishedAt.year}-${publishedAt.month.toString().padLeft(2, '0')}-${publishedAt.day.toString().padLeft(2, '0')}';
    final digest = sha256.convert(utf8.encode('$normalizedTitle|$dayBucket'));
    return digest.toString();
  }

  static String idFromString(String seed) {
    return sha256.convert(utf8.encode(seed)).toString().substring(0, 24);
  }
}
