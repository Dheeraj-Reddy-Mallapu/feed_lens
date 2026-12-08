import 'package:html/parser.dart' as html_parser;
import 'package:intl/intl.dart';
import 'package:xml/xml.dart';

class ParsedFeedItem {
  const ParsedFeedItem({
    required this.title,
    required this.link,
    required this.summaryText,
    required this.publishedAt,
    required this.readTimeMins,
    this.guid,
    this.author,
    this.contentHtml,
    this.imageUrl,
  });

  final String title;
  final String link;
  final String summaryText;
  final DateTime publishedAt;
  final int readTimeMins;
  final String? guid;
  final String? author;
  final String? contentHtml;
  final String? imageUrl;
}

class ParsedFeed {
  const ParsedFeed({
    required this.title,
    required this.items,
    this.siteUrl = '',
  });

  final String title;
  final String siteUrl;
  final List<ParsedFeedItem> items;
}

class RssParserService {
  static final _strayAmpRegex = RegExp(
    r'&(?!(amp|lt|gt|quot|apos|#\d+|#x[0-9a-fA-F]+);)',
  );

  ParsedFeed parse(
    String rawXml, {
    int maxItems = 40,
    String? sourceUrl,
  }) {
    final sanitized = _sanitizeXml(rawXml);
    final doc = XmlDocument.parse(sanitized);
    final root = doc.rootElement;
    final rootName = root.name.local.toLowerCase();

    if (rootName == 'feed') {
      return _parseAtom(root, maxItems: maxItems, sourceUrl: sourceUrl);
    }
    return _parseRssOrRdf(root, maxItems: maxItems, sourceUrl: sourceUrl);
  }

  String _sanitizeXml(String raw) {
    var cleaned = raw.trim();
    // Strip UTF-8 BOM if present
    if (cleaned.startsWith('\uFEFF')) {
      cleaned = cleaned.substring(1);
    }
    // Escape bare ampersands outside CDATA sections
    final cdataParts = cleaned.split('<![CDATA[');
    final buffer = StringBuffer();
    for (var i = 0; i < cdataParts.length; i++) {
      final part = cdataParts[i];
      if (i == 0) {
        buffer.write(part.replaceAll(_strayAmpRegex, '&amp;'));
      } else {
        final endIdx = part.indexOf(']]>');
        if (endIdx == -1) {
          buffer.write('<![CDATA[$part');
        } else {
          final insideCdata = part.substring(0, endIdx);
          final afterCdata = part.substring(endIdx + 3);
          buffer.write('<![CDATA[$insideCdata]]>');
          buffer.write(afterCdata.replaceAll(_strayAmpRegex, '&amp;'));
        }
      }
    }
    return buffer.toString();
  }

  ParsedFeed _parseRssOrRdf(
    XmlElement root, {
    int maxItems = 40,
    String? sourceUrl,
  }) {
    final channel = root.getElement('channel') ?? root;
    final feedTitle = _textOf(channel, 'title') ?? 'RSS Feed';
    final siteUrl = _textOf(channel, 'link') ?? '';
    final defaultTz = _inferDefaultTimezoneOffset(sourceUrl, siteUrl);

    final itemElements = <XmlElement>[
      ...channel.findElements('item'),
      if (channel != root) ...root.findElements('item'),
    ];

    final items = <ParsedFeedItem>[];
    for (final item in itemElements) {
      if (items.length >= maxItems) break;
      final title = _cleanPlainText(_textOf(item, 'title') ?? '');
      final link = (_textOf(item, 'link') ?? _textOf(item, 'guid') ?? '').trim();
      if (title.isEmpty || link.isEmpty) continue;

      final guid = _textOf(item, 'guid')?.trim();
      final author = _cleanPlainText(
        _textOf(item, 'creator') ?? _textOf(item, 'author') ?? '',
      );
      final encodedContent = _textOfLocal(item, 'encoded');
      final description = _textOf(item, 'description') ?? '';
      final hasEncoded = encodedContent != null && encodedContent.trim().isNotEmpty;
      final rawHtml = hasEncoded ? encodedContent : description;

      final encodedPlain = hasEncoded ? _cleanPlainText(encodedContent) : '';
      final descPlain = description.isNotEmpty ? _cleanPlainText(description) : '';
      final primaryPlain = encodedPlain.isNotEmpty ? encodedPlain : descPlain;
      final plainSummary = descPlain.isNotEmpty ? descPlain : encodedPlain;
      final contentHtml =
          _countWordsInPlain(primaryPlain) > 140 ? rawHtml.trim() : null;

      final imageUrl = _extractImageUrl(item, rawHtml);
      final pubDateRaw =
          _textOf(item, 'pubDate') ?? _textOfLocal(item, 'date') ?? '';
      final itemTz =
          defaultTz ?? _inferDefaultTimezoneOffset(link, null);
      final publishedAt =
          parseDate(pubDateRaw, defaultTimezoneOffset: itemTz);
      final wordCount = _countWordsInPlain(
        contentHtml != null ? primaryPlain : plainSummary,
      );

      items.add(
        ParsedFeedItem(
          title: title,
          link: link,
          summaryText: plainSummary.isEmpty ? title : plainSummary,
          publishedAt: publishedAt,
          readTimeMins: (wordCount / 200).ceil().clamp(1, 30),
          guid: guid,
          author: author.isEmpty ? null : author,
          contentHtml: contentHtml,
          imageUrl: imageUrl,
        ),
      );
    }

    return ParsedFeed(title: feedTitle, siteUrl: siteUrl, items: items);
  }

  ParsedFeed _parseAtom(
    XmlElement feed, {
    int maxItems = 40,
    String? sourceUrl,
  }) {
    final feedTitle = _cleanPlainText(_textOf(feed, 'title') ?? 'Atom Feed');
    String siteUrl = '';
    for (final linkEl in feed.findElements('link')) {
      final rel = linkEl.getAttribute('rel') ?? 'alternate';
      if (rel == 'alternate') {
        siteUrl = linkEl.getAttribute('href')?.trim() ?? '';
        break;
      }
    }
    final defaultTz = _inferDefaultTimezoneOffset(sourceUrl, siteUrl);

    final items = <ParsedFeedItem>[];
    for (final entry in feed.findElements('entry')) {
      if (items.length >= maxItems) break;
      final title = _cleanPlainText(_textOf(entry, 'title') ?? '');
      String link = '';
      for (final linkEl in entry.findElements('link')) {
        final rel = linkEl.getAttribute('rel') ?? 'alternate';
        if (rel == 'alternate') {
          link = linkEl.getAttribute('href')?.trim() ?? '';
          break;
        }
      }
      if (link.isEmpty) {
        link = entry.getElement('link')?.getAttribute('href')?.trim() ?? '';
      }
      if (title.isEmpty || link.isEmpty) continue;

      final guid = _textOf(entry, 'id')?.trim();
      final authorEl = entry.getElement('author');
      final author = _cleanPlainText(_textOf(authorEl, 'name') ?? '');
      final contentRaw = _textOf(entry, 'content') ?? '';
      final summaryRaw = _textOf(entry, 'summary') ?? '';
      final rawHtml = contentRaw.isNotEmpty ? contentRaw : summaryRaw;

      final contentPlain = contentRaw.isNotEmpty ? _cleanPlainText(contentRaw) : '';
      final summaryPlain = summaryRaw.isNotEmpty ? _cleanPlainText(summaryRaw) : '';
      final primaryPlain = contentPlain.isNotEmpty ? contentPlain : summaryPlain;
      final plainSummary = summaryPlain.isNotEmpty ? summaryPlain : contentPlain;
      final contentHtml =
          _countWordsInPlain(primaryPlain) > 140 ? rawHtml.trim() : null;
      final imageUrl = _extractImageUrl(entry, rawHtml);
      final dateRaw =
          _textOf(entry, 'published') ?? _textOf(entry, 'updated') ?? '';
      final entryTz = defaultTz ?? _inferDefaultTimezoneOffset(link, null);
      final publishedAt = parseDate(dateRaw, defaultTimezoneOffset: entryTz);
      final wordCount = _countWordsInPlain(
        contentHtml != null ? primaryPlain : plainSummary,
      );

      items.add(
        ParsedFeedItem(
          title: title,
          link: link,
          summaryText: plainSummary.isEmpty ? title : plainSummary,
          publishedAt: publishedAt,
          readTimeMins: (wordCount / 200).ceil().clamp(1, 30),
          guid: guid,
          author: author.isEmpty ? null : author,
          contentHtml: contentHtml,
          imageUrl: imageUrl,
        ),
      );
    }

    return ParsedFeed(title: feedTitle, siteUrl: siteUrl, items: items);
  }

  int _countWordsInPlain(String plain) {
    if (plain.isEmpty) return 0;
    return plain.split(RegExp(r'\s+')).length;
  }

  String? _extractImageUrl(XmlElement item, String htmlSnippet) {
    // 1. media:content / media:thumbnail
    for (final child in item.descendants.whereType<XmlElement>()) {
      final local = child.name.local.toLowerCase();
      if (local == 'content' || local == 'thumbnail') {
        final url = child.getAttribute('url')?.trim();
        final medium = child.getAttribute('medium')?.toLowerCase();
        final type = child.getAttribute('type')?.toLowerCase() ?? '';
        if (url != null &&
            url.startsWith('http') &&
            (local == 'thumbnail' ||
                medium == 'image' ||
                type.startsWith('image/'))) {
          return url;
        }
      }
      if (local == 'enclosure') {
        final url = child.getAttribute('url')?.trim();
        final type = child.getAttribute('type')?.toLowerCase() ?? '';
        if (url != null &&
            url.startsWith('http') &&
            type.startsWith('image/')) {
          return url;
        }
      }
    }

    // 2. First <img> tag in snippet
    if (htmlSnippet.isNotEmpty) {
      final doc = html_parser.parseFragment(htmlSnippet);
      final img = doc.querySelector('img');
      final src = img?.attributes['src']?.trim();
      if (src != null && src.startsWith('http')) {
        return src;
      }
    }
    return null;
  }

  static final _tzTokenRegex = RegExp(
    r'\s+([+-]\d{2}:?\d{2}|Z|IST|GMT|UTC|EST|EDT|CST|CDT|PST|PDT)$',
    caseSensitive: false,
  );
  static final _isoHasTzRegex = RegExp(
    r'(?:Z|[+-]\d{2}:?\d{2})$',
    caseSensitive: false,
  );

  Duration? _inferDefaultTimezoneOffset(String? sourceUrl, String? siteUrl) {
    for (final raw in [sourceUrl, siteUrl]) {
      if (raw == null || raw.isEmpty) continue;
      final host = Uri.tryParse(raw.trim())?.host.toLowerCase() ?? '';
      // Indian institutional RSS feeds (e.g., RBI) often emit IST wall-clock
      // times without an explicit +0530/IST suffix.
      if (host.endsWith('.in') || host == 'in') {
        return const Duration(hours: 5, minutes: 30);
      }
    }
    return null;
  }

  DateTime parseDate(String raw, {Duration? defaultTimezoneOffset}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return DateTime.now();

    final iso = DateTime.tryParse(trimmed);
    if (iso != null) {
      if (!_isoHasTzRegex.hasMatch(trimmed) && defaultTimezoneOffset != null) {
        final wallUtc = DateTime.utc(
          iso.year,
          iso.month,
          iso.day,
          iso.hour,
          iso.minute,
          iso.second,
          iso.millisecond,
          iso.microsecond,
        );
        return wallUtc.subtract(defaultTimezoneOffset).toLocal();
      }
      return iso.toLocal();
    }

    Duration? tzOffset;
    var datePart = trimmed;

    final tzMatch = _tzTokenRegex.firstMatch(trimmed);
    if (tzMatch != null) {
      final token = tzMatch.group(1)!.toUpperCase();
      datePart = trimmed.substring(0, tzMatch.start).trim();
      tzOffset = _parseTimezoneOffset(token);
    } else {
      tzOffset = defaultTimezoneOffset;
    }

    const patterns = [
      'EEE, dd MMM yyyy HH:mm:ss',
      'EEE, d MMM yyyy HH:mm:ss',
      'dd MMM yyyy HH:mm:ss',
      'd MMM yyyy HH:mm:ss',
      'EEE, dd MMM yyyy HH:mm',
      'dd-MM-yyyy HH:mm:ss',
      'yyyy-MM-dd HH:mm:ss',
      'dd MMM yyyy',
    ];

    final effectiveOffset = tzOffset ?? Duration.zero;
    for (final pattern in patterns) {
      try {
        final wallUtc = DateFormat(pattern, 'en_US').parseUtc(datePart);
        final actualUtc = wallUtc.subtract(effectiveOffset);
        return actualUtc.toLocal();
      } catch (_) {
        // try next pattern
      }
    }

    return DateTime.now();
  }

  Duration _parseTimezoneOffset(String token) {
    switch (token) {
      case 'IST':
        return const Duration(hours: 5, minutes: 30);
      case 'GMT':
      case 'UTC':
      case 'Z':
        return Duration.zero;
      case 'EST':
      case 'CDT':
        return const Duration(hours: -5);
      case 'EDT':
        return const Duration(hours: -4);
      case 'CST':
        return const Duration(hours: -6);
      case 'PST':
        return const Duration(hours: -8);
      case 'PDT':
        return const Duration(hours: -7);
    }

    final clean = token.replaceAll(':', '');
    if (clean.length == 5 && (clean.startsWith('+') || clean.startsWith('-'))) {
      final sign = clean.startsWith('-') ? -1 : 1;
      final hours = int.tryParse(clean.substring(1, 3)) ?? 0;
      final mins = int.tryParse(clean.substring(3, 5)) ?? 0;
      return Duration(hours: hours * sign, minutes: mins * sign);
    }
    return Duration.zero;
  }

  String? _textOf(XmlElement? parent, String name) {
    if (parent == null) return null;
    return parent.getElement(name)?.innerText;
  }

  String? _textOfLocal(XmlElement parent, String localName) {
    for (final child in parent.childElements) {
      if (child.name.local == localName) {
        return child.innerText;
      }
    }
    return null;
  }

  String _cleanPlainText(String htmlOrText) {
    final trimmed = htmlOrText.trim();
    if (trimmed.isEmpty) return '';
    if (!trimmed.contains('<') && !trimmed.contains('&')) {
      return trimmed.replaceAll(RegExp(r'\s+'), ' ');
    }
    final doc = html_parser.parseFragment(trimmed);
    return (doc.text ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
