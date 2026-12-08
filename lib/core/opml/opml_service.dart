import 'package:feed_lens/core/models/feed_models.dart';
import 'package:xml/xml.dart';

class OpmlFeedEntry {
  const OpmlFeedEntry({
    required this.title,
    required this.feedUrl,
    this.siteUrl = '',
    this.category = 'Imported',
  });

  final String title;
  final String feedUrl;
  final String siteUrl;
  final String category;
}

class OpmlService {
  List<OpmlFeedEntry> parseOpml(String xmlContent) {
    final doc = XmlDocument.parse(xmlContent);
    final entries = <OpmlFeedEntry>[];

    void walkOutlines(XmlElement parent, String currentCategory) {
      for (final outline in parent.findElements('outline')) {
        final xmlUrl = outline.getAttribute('xmlUrl')?.trim();
        final text = (outline.getAttribute('title') ??
                outline.getAttribute('text') ??
                'Custom Feed')
            .trim();
        final htmlUrl = outline.getAttribute('htmlUrl')?.trim() ?? '';

        if (xmlUrl != null && xmlUrl.isNotEmpty) {
          entries.add(
            OpmlFeedEntry(
              title: text.isEmpty ? xmlUrl : text,
              feedUrl: xmlUrl,
              siteUrl: htmlUrl,
              category: currentCategory,
            ),
          );
        } else {
          final nextCat = text.isNotEmpty ? text : currentCategory;
          walkOutlines(outline, nextCat);
        }
      }
    }

    final body = doc.rootElement.getElement('body');
    if (body != null) {
      walkOutlines(body, 'Imported');
    }
    return entries;
  }

  String exportOpml(List<SourceWithExamLinks> sources) {
    final builder = XmlBuilder();
    builder.processing('xml', 'version="1.0" encoding="UTF-8"');
    builder.element('opml', attributes: {'version': '2.0'}, nest: () {
      builder.element('head', nest: () {
        builder.element('title', nest: 'FeedLens Exam Subscriptions');
      });
      builder.element('body', nest: () {
        final grouped = <String, List<SourceWithExamLinks>>{};
        for (final s in sources) {
          grouped.putIfAbsent(s.category, () => []).add(s);
        }

        for (final entry in grouped.entries) {
          builder.element(
            'outline',
            attributes: {'text': entry.key, 'title': entry.key},
            nest: () {
              for (final src in entry.value) {
                builder.element(
                  'outline',
                  attributes: {
                    'type': 'rss',
                    'text': src.title,
                    'title': src.title,
                    'xmlUrl': src.feedUrl,
                    if (src.siteUrl.isNotEmpty) 'htmlUrl': src.siteUrl,
                  },
                );
              }
            },
          );
        }
      });
    });

    return builder.buildDocument().toXmlString(pretty: true);
  }
}
