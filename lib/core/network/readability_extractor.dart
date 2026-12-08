import 'package:dio/dio.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/network/html_table_sanitizer.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

class ExtractedArticleResult {
  const ExtractedArticleResult({
    required this.status,
    required this.readTimeMins,
    this.html,
    this.imageUrl,
  });

  final FullContentStatus status;
  final String? html;
  final String? imageUrl;
  final int readTimeMins;
}

class ReadabilityExtractor {
  ReadabilityExtractor(this._dio);

  final Dio _dio;

  static final _paywallIndicators = [
    RegExp(r'subscribe\s+to\s+(continue\s+)?read', caseSensitive: false),
    RegExp(r'already\s+a\s+subscriber', caseSensitive: false),
    RegExp(r'this\s+article\s+is\s+(only\s+)?for\s+subscribers', caseSensitive: false),
    RegExp(r'unlock\s+this\s+story', caseSensitive: false),
    RegExp(r'become\s+a\s+(digital\s+)?member', caseSensitive: false),
    RegExp(r'epaper\s*/?\s*subscription\s+required', caseSensitive: false),
  ];

  Future<ExtractedArticleResult> extract(String articleUrl) async {
    try {
      final response = await _dio.get<String>(
        articleUrl,
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 10),
          validateStatus: (code) => code != null && code < 500,
        ),
      );

      final code = response.statusCode ?? 500;
      if (code == 401 || code == 402 || code == 403) {
        return const ExtractedArticleResult(
          status: FullContentStatus.paywalled,
          readTimeMins: 1,
        );
      }
      if (code >= 400 || response.data == null || response.data!.isEmpty) {
        return const ExtractedArticleResult(
          status: FullContentStatus.failed,
          readTimeMins: 1,
        );
      }

      return extractFromHtmlString(response.data!, baseUrl: articleUrl);
    } catch (_) {
      return const ExtractedArticleResult(
        status: FullContentStatus.failed,
        readTimeMins: 1,
      );
    }
  }

  ExtractedArticleResult extractFromHtmlString(
    String rawHtml, {
    required String baseUrl,
  }) {
    final doc = html_parser.parse(rawHtml);
    final baseUri = Uri.tryParse(baseUrl);

    final ogImage = doc
        .querySelector('meta[property="og:image"]')
        ?.attributes['content']
        ?.trim();

    // Remove non-content blocks cleanly before scoring
    for (final el in doc.querySelectorAll(
      'script, style, noscript, iframe, nav, footer, header, aside, form, button, svg',
    )) {
      el.remove();
    }

    final pageText = doc.body?.text ?? '';
    final candidate = _pickMainContentElement(doc);
    if (candidate == null) {
      final hasPaywall = _paywallIndicators.any((rx) => rx.hasMatch(pageText));
      return ExtractedArticleResult(
        status: hasPaywall
            ? FullContentStatus.paywalled
            : FullContentStatus.failed,
        imageUrl: _resolveUrl(ogImage, baseUri),
        readTimeMins: 1,
      );
    }

    // Keep meaningful editorial elements and resolve relative images
    _sanitizeNode(candidate, baseUri);
    final extractedText = candidate.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final wordCount =
        extractedText.isEmpty ? 0 : extractedText.split(' ').length;

    final hasPaywall =
        _paywallIndicators.any((rx) => rx.hasMatch(extractedText)) ||
            (_paywallIndicators.any((rx) => rx.hasMatch(pageText)) &&
                wordCount < 160);

    if (hasPaywall && wordCount < 220) {
      return ExtractedArticleResult(
        status: FullContentStatus.paywalled,
        html: candidate.innerHtml.trim().isEmpty
            ? null
            : candidate.innerHtml.trim(),
        imageUrl: _resolveUrl(ogImage, baseUri),
        readTimeMins: (wordCount / 200).ceil().clamp(1, 30),
      );
    }

    if (wordCount < 45) {
      return ExtractedArticleResult(
        status: FullContentStatus.failed,
        imageUrl: _resolveUrl(ogImage, baseUri),
        readTimeMins: 1,
      );
    }

    return ExtractedArticleResult(
      status: FullContentStatus.extracted,
      html: candidate.innerHtml.trim(),
      imageUrl: _resolveUrl(ogImage, baseUri),
      readTimeMins: (wordCount / 200).ceil().clamp(1, 30),
    );
  }

  Future<List<String>> discoverFeedUrls(String websiteUrl) async {
    try {
      final response = await _dio.get<String>(
        websiteUrl,
        options: Options(responseType: ResponseType.plain),
      );
      final html = response.data;
      if (html == null || html.isEmpty) return const [];

      final doc = html_parser.parse(html);
      final baseUri = Uri.tryParse(websiteUrl);
      final found = <String>[];

      for (final link in doc.querySelectorAll('link[rel~="alternate"]')) {
        final type = (link.attributes['type'] ?? '').toLowerCase();
        if (type.contains('rss') ||
            type.contains('atom') ||
            type.contains('xml')) {
          final href = _resolveUrl(link.attributes['href'], baseUri);
          if (href != null && href.isNotEmpty) {
            found.add(href);
          }
        }
      }
      return found.toSet().toList();
    } catch (_) {
      return const [];
    }
  }

  dom.Element? _pickMainContentElement(dom.Document doc) {
    const preferredSelectors = [
      'article',
      '[itemprop="articleBody"]',
      '.articlebodycontent',
      '.story-details',
      '.full-details',
      '.entry-content',
      '.post-content',
      'main',
    ];

    dom.Element? bestElement;
    var bestScore = 0;

    for (final selector in preferredSelectors) {
      for (final el in doc.querySelectorAll(selector)) {
        final score = _scoreElement(el);
        if (score > bestScore) {
          bestScore = score;
          bestElement = el;
        }
      }
    }

    if (bestScore >= 180 && bestElement != null) {
      return bestElement;
    }

    // Fallback: density check across <p> parents
    final parentScores = <dom.Element, int>{};
    for (final p in doc.querySelectorAll('p')) {
      final parent = p.parent;
      if (parent == null) continue;
      final textLen = p.text.trim().length;
      if (textLen < 35) continue;
      parentScores[parent] = (parentScores[parent] ?? 0) + textLen;
    }

    for (final entry in parentScores.entries) {
      if (entry.value > bestScore) {
        bestScore = entry.value;
        bestElement = entry.key;
      }
    }

    return bestElement;
  }

  int _scoreElement(dom.Element el) {
    var score = 0;
    for (final p in el.querySelectorAll('p')) {
      final len = p.text.trim().length;
      if (len >= 30) {
        score += len;
      }
    }
    return score;
  }

  void _sanitizeNode(dom.Element root, Uri? baseUri) {
    final noisySelectors = [
      '.advertisement',
      '.ads',
      '.ad-slot',
      '.related-articles',
      '.social-share',
      '.share-buttons',
      '.comments',
      '.newsletter',
      '[class*="promo"]',
      '[class*="subscribe"]',
    ];
    for (final sel in noisySelectors) {
      for (final node in root.querySelectorAll(sel)) {
        node.remove();
      }
    }

    for (final img in root.querySelectorAll('img')) {
      final src = img.attributes['data-src'] ??
          img.attributes['src'] ??
          img.attributes['data-lazy-src'];
      final resolved = _resolveUrl(src, baseUri);
      if (resolved != null) {
        img.attributes['src'] = resolved;
      }
    }

    // Unwrap legacy layout wrapper tables (e.g. gov portals) while keeping real data tables intact.
    HtmlTableSanitizer.unwrapLayoutTables(root);
  }

  String? _resolveUrl(String? raw, Uri? baseUri) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (baseUri == null) return null;
    return baseUri.resolve(trimmed).toString();
  }
}
