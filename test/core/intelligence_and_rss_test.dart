import 'package:feed_lens/core/intelligence/rule_classifier.dart';
import 'package:feed_lens/core/intelligence/url_canonicalizer.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/network/dio_client.dart';
import 'package:feed_lens/core/network/html_table_sanitizer.dart';
import 'package:feed_lens/core/network/readability_extractor.dart';
import 'package:feed_lens/core/network/rss_parser_service.dart';
import 'package:feed_lens/core/opml/opml_service.dart';
import 'package:feed_lens/features/tts/services/tts_text_segmenter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html_parser;

void main() {
  group('UrlCanonicalizer', () {
    test('strips tracking parameters and preserves meaningful query params', () {
      const raw =
          'http://pib.gov.in/PressReleasePage.aspx/?PRID=12345&utm_source=rss&fbclid=abc&service=rss';
      final canonical = UrlCanonicalizer.canonicalize(raw);
      expect(canonical, 'https://pib.gov.in/PressReleasePage.aspx?PRID=12345');
    });
  });

  group('RuleClassifier', () {
    final classifier = RuleClassifier();

    test('boosts RBI/MPC articles for bank_exams and tags Economy & RBI', () {
      final result = classifier.classify(
        examId: 'bank_exams',
        title: 'RBI MPC keeps repo rate unchanged at 6.5%, monitors inflation',
        summary: 'Reserve Bank of India updates UPI and NBFC guidelines.',
        sourcePriorityWeight: 95,
        sourceDefaultTags: const ['Banking'],
      );
      expect(result.isNoiseDemoted, isFalse);
      expect(result.relevanceScore, greaterThanOrEqualTo(80));
      expect(result.syllabusTags, contains('Economy & RBI'));
    });

    test('demotes stock-ticker intraday noise', () {
      final result = classifier.classify(
        examId: 'upsc_cse',
        title: 'Sensex rallies 600 points as Q2 net profit lifts multibagger picks',
        summary: 'Intraday target price alert for Nifty traders.',
        sourcePriorityWeight: 80,
        sourceDefaultTags: const ['Economy'],
      );
      expect(result.isNoiseDemoted, isTrue);
      expect(result.relevanceScore, lessThan(50));
    });
  });

  group('RssParserService', () {
    final parser = RssParserService();

    test('sanitizes unescaped ampersands and parses RSS 2.0 + IST dates', () {
      const xml = '''
      <rss version="2.0" xmlns:media="http://search.yahoo.com/mrss/">
        <channel>
          <title>PIB & Ministry Releases</title>
          <link>https://pib.gov.in</link>
          <item>
            <title>Cabinet approves Green Hydrogen & Solar Mission</title>
            <link>https://pib.gov.in/rel?id=99&utm_source=rss</link>
            <description>Ministry of New & Renewable Energy announces phase 2.</description>
            <pubDate>Tue, 02 Dec 2026 09:30:00 IST</pubDate>
            <media:content url="https://pib.gov.in/img.jpg" medium="image" />
          </item>
        </channel>
      </rss>
      ''';

      final parsed = parser.parse(xml);
      expect(parsed.title, 'PIB & Ministry Releases');
      expect(parsed.items, hasLength(1));
      expect(parsed.items.first.imageUrl, 'https://pib.gov.in/img.jpg');
      expect(parsed.items.first.publishedAt.year, 2026);
      expect(
        parsed.items.first.publishedAt.toUtc(),
        DateTime.utc(2026, 12, 2, 4, 0, 0),
      );
    });

    test('accurately applies +0530, IST, and GMT RFC-822 offsets', () {
      expect(
        parser.parseDate('Thu, 03 Dec 2026 11:10:00 +0530').toUtc(),
        DateTime.utc(2026, 12, 3, 5, 40, 0),
      );
      expect(
        parser.parseDate('Thu, 03 Dec 2026 11:10:00 IST').toUtc(),
        DateTime.utc(2026, 12, 3, 5, 40, 0),
      );
      expect(
        parser.parseDate('Thu, 03 Dec 2026 05:40:00 GMT').toUtc(),
        DateTime.utc(2026, 12, 3, 5, 40, 0),
      );
    });

    test('treats timezone-less RBI/.in feed timestamps as IST (+05:30)', () {
      const rbiRss = '''
      <rss version="2.0">
        <channel>
          <title>RBI Press Releases</title>
          <link>https://www.rbi.org.in/</link>
          <item>
            <title>State Government Securities - Full Auction Result</title>
            <link>https://www.rbi.org.in/scripts/BS_PressReleaseDisplay.aspx?prid=64151</link>
            <pubDate>Tue, 08 Dec 2026 16:30:00</pubDate>
          </item>
        </channel>
      </rss>
      ''';

      final parsed = parser.parse(
        rbiRss,
        sourceUrl: 'https://rbi.org.in/pressreleases_rss.xml',
      );
      expect(parsed.items, hasLength(1));
      // 16:30:00 IST == 11:00:00 UTC (never 16:30 UTC / 22:00 IST).
      expect(
        parsed.items.single.publishedAt.toUtc(),
        DateTime.utc(2026, 12, 8, 11, 0, 0),
      );
    });

    test('parses Atom feeds cleanly', () {
      const atom = '''
      <feed xmlns="http://www.w3.org/2005/Atom">
        <title>PRS India</title>
        <entry>
          <title>Banking Laws Amendment Bill Summary</title>
          <link rel="alternate" href="https://prsindia.org/bill/banking-amendment"/>
          <id>urn:prs:1</id>
          <updated>2026-12-01T10:00:00Z</updated>
          <summary>Analysis of cooperative bank governance changes.</summary>
        </entry>
      </feed>
      ''';

      final parsed = parser.parse(atom);
      expect(parsed.title, 'PRS India');
      expect(parsed.items.single.title, 'Banking Laws Amendment Bill Summary');
      expect(
        parsed.items.single.link,
        'https://prsindia.org/bill/banking-amendment',
      );
    });
  });

  group('ReadabilityExtractor', () {
    final extractor = ReadabilityExtractor(DioClient.create());

    test('extracts clean article body and strips nav/scripts', () {
      final html = '''
      <html>
        <head><meta property="og:image" content="/hero.jpg"/></head>
        <body>
          <nav>Home | Politics | Subscribe</nav>
          <article>
            <h1>Supreme Court clarifies cooperative federalism principles</h1>
            <p>${'Constitutional bench examined fiscal powers and state autonomy in detail. ' * 8}</p>
            <div class="advertisement">Buy now!</div>
            <script>alert("noise");</script>
          </article>
        </body>
      </html>
      ''';

      final res = extractor.extractFromHtmlString(
        html,
        baseUrl: 'https://example.com/news/federalism',
      );
      expect(res.status, FullContentStatus.extracted);
      expect(res.imageUrl, 'https://example.com/hero.jpg');
      expect(res.html, contains('cooperative federalism'));
      expect(res.html, isNot(contains('Buy now!')));
      expect(res.html, isNot(contains('alert')));
    });

    test('detects paywall-gated truncated articles', () {
      const html = '''
      <html>
        <body>
          <article>
            <p>This editorial examines India's trade balance.</p>
            <p>Subscribe to continue reading this exclusive article. Already a subscriber? Sign in.</p>
          </article>
        </body>
      </html>
      ''';

      final res = extractor.extractFromHtmlString(
        html,
        baseUrl: 'https://example.com/editorial',
      );
      expect(res.status, FullContentStatus.paywalled);
    });
  });

  group('OpmlService', () {
    test('round-trips sources via OPML 2.0 XML', () {
      final service = OpmlService();
      const sources = [
        SourceWithExamLinks(
          id: 'src1',
          title: 'The Hindu Editorial',
          feedUrl: 'https://www.thehindu.com/opinion/editorial/feeder/default.rss',
          siteUrl: 'https://www.thehindu.com/',
          publisher: 'The Hindu',
          category: 'Editorial',
          isOfficialGov: false,
          isEnabled: true,
          examIds: ['upsc_cse', 'bank_exams'],
        ),
      ];

      final xml = service.exportOpml(sources);
      final parsed = service.parseOpml(xml);
      expect(parsed, hasLength(1));
      expect(parsed.first.title, 'The Hindu Editorial');
      expect(
        parsed.first.feedUrl,
        'https://www.thehindu.com/opinion/editorial/feeder/default.rss',
      );
      expect(parsed.first.category, 'Editorial');
    });
  });

  group('HtmlTableSanitizer & nested tables', () {
    const rbiLayoutHtml = '''
      <table class="td" width="100%">
        <tr>
          <td>
            <p>The result of the auction of State Government Securities held today is as under:</p>
            <table class="tablebg">
              <tr><th>State</th><th>Notified Amount</th><th>Cut-off Yield</th></tr>
              <tr><td>ASSAM SGS 2037</td><td>1000</td><td>8.00%</td></tr>
              <tr><td>BIHAR SGS 2044</td><td>2000</td><td>8.06%</td></tr>
            </table>
            <p>Note: Partial allotment applies to select states.</p>
          </td>
        </tr>
      </table>
    ''';

    test('unwraps outer layout table while preserving inner data table intact',
        () {
      final clean = HtmlTableSanitizer.unwrapLayoutTablesInHtml(rbiLayoutHtml);
      final doc = html_parser.parseFragment(clean);
      final tables = doc.querySelectorAll('table');
      expect(tables, hasLength(1));

      final parsed = HtmlTableSanitizer.parseDirectTable(tables.single);
      expect(parsed.rows, hasLength(3));
      expect(parsed.maxCols, 3);
      expect(parsed.rows.first.isHeader, isTrue);
      expect(clean, contains('The result of the auction'));
      expect(clean, contains('Note: Partial allotment applies'));
    });

    test('TtsTextSegmenter reads prose around nested table and skips only inner data table',
        () {
      final article = ExamFeedArticle(
        id: 'art_rbi',
        canonicalUrl: 'https://rbi.org.in/pr1',
        title: 'State Government Securities Auction',
        rssSummary: 'Summary.',
        fullContentHtml: rbiLayoutHtml,
        fullContentStatus: FullContentStatus.extracted,
        publishedAt: DateTime(2026, 12, 8, 18, 0),
        readTimeMins: 2,
        isRead: false,
        isBookmarked: false,
        readingProgress: 0.0,
        sourceTitle: 'RBI Press Releases',
        sourcePublisher: 'Reserve Bank of India',
        isOfficialGov: true,
        otherExamShortNames: const [],
        examId: 'bank_exams',
        relevanceScore: 95,
        syllabusTags: const ['RBI'],
        isNoiseDemoted: false,
      );

      final segments = TtsTextSegmenter.buildSegments(article);
      final speechTexts =
          segments.where((s) => s.isSpeech).map((s) => s.text).join(' ');
      final skipped = segments.where((s) => s.isSkipped).toList();

      expect(speechTexts, contains('The result of the auction'));
      expect(speechTexts, contains('Partial allotment'));
      expect(skipped, hasLength(1));
      expect(skipped.single.text, contains('3 rows × 3 cols'));
    });
  });
}
