import 'dart:convert';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:feed_lens/core/db/app_database.dart';
import 'package:feed_lens/core/intelligence/rule_classifier.dart';
import 'package:feed_lens/core/intelligence/url_canonicalizer.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/network/readability_extractor.dart';
import 'package:feed_lens/core/network/rss_parser_service.dart';
import 'package:feed_lens/core/opml/opml_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

class SyncSummary {
  const SyncSummary({
    required this.sourcesSynced,
    required this.sourcesFailed,
    required this.articlesProcessed,
  });

  final int sourcesSynced;
  final int sourcesFailed;
  final int articlesProcessed;
}

class FeedRepository {
  FeedRepository({
    required this._db,
    required Dio dio,
    RssParserService? rssParser,
    ReadabilityExtractor? extractor,
    RuleClassifier? classifier,
    OpmlService? opmlService,
  })  : _dio = dio,
        _rssParser = rssParser ?? RssParserService(),
        _extractor = extractor ?? ReadabilityExtractor(dio),
        _classifier = classifier ?? RuleClassifier(),
        _opmlService = opmlService ?? OpmlService(),
        _useIsolateParser = rssParser == null && classifier == null;

  final AppDatabase _db;
  final Dio _dio;
  final RssParserService _rssParser;
  final ReadabilityExtractor _extractor;
  final RuleClassifier _classifier;
  final OpmlService _opmlService;
  final bool _useIsolateParser;
  DateTime? _lastCachePruneAt;

  Future<void> seedStarterPackIfNeeded() async {
    final rawJson = await rootBundle
        .loadString('assets/starter_packs/default_exam_feeds.json');
    final data = jsonDecode(rawJson) as Map<String, dynamic>;

    final existingExams = await _db.select(_db.exams).get();
    final existingExamIds = {for (final e in existingExams) e.id: e};

    final examsList = data['exams'] as List<dynamic>;
    for (final rawExam in examsList) {
      final map = rawExam as Map<String, dynamic>;
      final id = map['id'] as String;
      final existing = existingExamIds[id];
      await _db.upsertExam(
        ExamsCompanion(
          id: Value(id),
          name: Value(map['name'] as String),
          shortName: Value(map['shortName'] as String),
          tagline: Value(map['tagline'] as String? ?? ''),
          accentColorHex: Value(map['accentColorHex'] as int),
          isSelected: Value(existing?.isSelected ?? false),
          sortOrder: Value(map['sortOrder'] as int? ?? 0),
        ),
      );
    }

    final existingSources = await _db.select(_db.sources).get();
    final existingById = {for (final s in existingSources) s.id: s};
    final sourcesList = data['sources'] as List<dynamic>;

    // Upgrade or remove deprecated starter sources without overwriting user choices
    if (existingSources.isNotEmpty) {
      final brokenBs = existingById['business_standard_economy'];
      if (brokenBs != null &&
          brokenBs.feedUrl.contains('business-standard.com/rss/economy-102.rss')) {
        await _db.deleteSource('business_standard_economy');
      }
      if (existingById.containsKey('pib_main_releases')) {
        await _db.deleteSource('pib_main_releases');
      }
      if (existingById.containsKey('pib_features')) {
        await _db.deleteSource('pib_features');
      }
      await _db.pruneOrphanedArticles();

      for (final rawSource in sourcesList) {
        final map = rawSource as Map<String, dynamic>;
        final sourceId = map['id'] as String;
        final existing = existingById[sourceId];
        final needsUrlMigration = existing != null &&
            sourceId == 'economic_times_economy' &&
            existing.feedUrl.contains('1377338068.cms');

        if (needsUrlMigration || existing == null) {
          await _upsertStarterSource(map);
        } else {
          // Ensure new exam links (e.g., state_pcs, defence_exams, citizen_india) are attached
          final existingLinks = await _db.getExamLinksForSource(sourceId);
          final existingExamIds = existingLinks.map((l) => l.examId).toSet();
          final exams = map['exams'] as List<dynamic>? ?? const [];
          for (final rawExam in exams) {
            final eMap = rawExam as Map<String, dynamic>;
            final examId = eMap['examId'] as String;
            if (!existingExamIds.contains(examId)) {
              final tags = (eMap['tags'] as List<dynamic>? ?? const [])
                  .map((t) => t.toString())
                  .toList();
              await _db.setSourceExamLink(
                sourceId: sourceId,
                examId: examId,
                linked: true,
                priorityWeight: eMap['priority'] as int? ?? 70,
                defaultTags: tags,
              );
            }
          }
        }
      }
      return;
    }

    for (final rawSource in sourcesList) {
      await _upsertStarterSource(rawSource as Map<String, dynamic>);
    }
  }

  Future<void> _upsertStarterSource(Map<String, dynamic> map) async {
    final sourceId = map['id'] as String;
    final exams = map['exams'] as List<dynamic>? ?? const [];
    final isDefaultEnabled = map['isDefaultEnabled'] as bool? ?? true;

    await _db.upsertSourceWithExams(
      source: SourcesCompanion.insert(
        id: sourceId,
        title: map['title'] as String,
        feedUrl: map['feedUrl'] as String,
        siteUrl: Value(map['siteUrl'] as String? ?? ''),
        publisher: Value(map['publisher'] as String? ?? ''),
        category: Value(map['category'] as String? ?? 'General'),
        isOfficialGov: Value(map['isOfficialGov'] as bool? ?? false),
        isEnabled: Value(isDefaultEnabled),
      ),
      examLinks: exams.map((e) {
        final eMap = e as Map<String, dynamic>;
        final tags = (eMap['tags'] as List<dynamic>? ?? const [])
            .map((t) => t.toString())
            .toList();
        return ExamSourcesCompanion.insert(
          examId: eMap['examId'] as String,
          sourceId: sourceId,
          priorityWeight: Value(eMap['priority'] as int? ?? 70),
          defaultTagsJson: Value(jsonEncode(tags)),
        );
      }).toList(),
    );
  }

  Stream<List<ExamModel>> watchAllExams() =>
      _db.watchAllExamsWithUnreadCounts();

  Future<void> saveSelectedExams(Set<String> examIds) =>
      _db.setSelectedExams(examIds);

  Stream<List<ExamFeedArticle>> watchExamFeed({
    required String examId,
    FeedReadFilter readFilter = FeedReadFilter.all,
    bool unreadOnly = false,
    bool hideNoise = false,
    String? syllabusTag,
    String? sourceId,
    bool sortByRelevance = false,
    DateTime? publishedOnDate,
  }) {
    return _db.watchArticlesForExam(
      examId: examId,
      readFilter: readFilter,
      unreadOnly: unreadOnly,
      hideNoise: hideNoise,
      syllabusTag: syllabusTag,
      sourceId: sourceId,
      sortByRelevance: sortByRelevance,
      publishedOnDate: publishedOnDate,
    );
  }

  Stream<ExamFeedArticle?> watchArticle({
    required String articleId,
    required String examId,
  }) {
    return _db.watchArticleById(articleId: articleId, examId: examId);
  }

  Stream<DailyBriefStats> watchDailyBriefStats(String examId) =>
      _db.watchDailyBriefStats(examId);

  Stream<List<ExamFeedArticle>> watchBookmarks({
    String? examId,
    String? tag,
  }) =>
      _db.watchBookmarkedArticles(examId: examId, tag: tag);

  Future<void> setArticleUserTags(String articleId, List<String> tags) =>
      _db.setArticleUserTags(articleId: articleId, tags: tags);

  Future<void> removeUserTagGlobally(String tag) =>
      _db.removeUserTagFromAllArticles(tag);

  Stream<List<SourceWithExamLinks>> watchSources() =>
      _db.watchAllSourcesWithExamLinks();

  Future<SyncSummary> syncFeeds({List<String> examIds = const []}) async {
    final sources = await _db.getEnabledSourcesForExams(examIds);
    var synced = 0;
    var failed = 0;
    var processed = 0;

    // Fetch RSS/Atom XML only; full article extraction is strictly on-demand
    const batchSize = 3;
    for (var i = 0; i < sources.length; i += batchSize) {
      final batch = sources.skip(i).take(batchSize);
      final results = await Future.wait(batch.map(_syncSingleSource));
      for (final count in results) {
        if (count == null) {
          failed++;
        } else {
          synced++;
          processed += count;
        }
      }
    }

    await _pruneOldCachedHtmlIfDue();

    return SyncSummary(
      sourcesSynced: synced,
      sourcesFailed: failed,
      articlesProcessed: processed,
    );
  }

  Future<int> pruneOldCachedHtml({int olderThanDays = 30}) =>
      _db.pruneOldCachedHtml(olderThanDays: olderThanDays);

  Future<void> _pruneOldCachedHtmlIfDue() async {
    final now = DateTime.now();
    final last = _lastCachePruneAt;
    if (last != null && now.difference(last) < const Duration(hours: 12)) {
      return;
    }
    _lastCachePruneAt = now;
    try {
      await _db.pruneOldCachedHtml(olderThanDays: 30);
    } catch (_) {
      // Non-critical cache maintenance should never fail a feed sync.
    }
  }

  Future<int?> _syncSingleSource(SourceWithExamLinks source) async {
    try {
      final headers = <String, dynamic>{
        if (source.etag != null) 'If-None-Match': source.etag,
        if (source.lastModified != null)
          'If-Modified-Since': source.lastModified,
      };

      final response = await _dio.get<String>(
        source.feedUrl,
        options: Options(
          responseType: ResponseType.plain,
          headers: headers,
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 10),
          validateStatus: (status) =>
              status != null && (status == 304 || (status >= 200 && status < 300)),
        ),
      );

      if (response.statusCode == 304) {
        await _db.updateSourceSyncState(
          sourceId: source.id,
          lastSyncedAt: DateTime.now(),
          lastError: null,
        );
        return 0;
      }

      final xmlBody = response.data;
      if (xmlBody == null || xmlBody.trim().isEmpty) {
        throw const FormatException('Empty feed response');
      }

      final examLinks = await _db.getExamLinksForSource(source.id);
      final linkSpecs = examLinks
          .map(
            (link) => _ExamLinkSpec(
              examId: link.examId,
              defaultTagsJson: link.defaultTagsJson,
              priorityWeight: link.priorityWeight,
            ),
          )
          .toList(growable: false);

      final parsedPayloads = !kIsWeb && _useIsolateParser
          ? await Isolate.run(
              () => _parseAndClassifyFeed(
                xmlBody: xmlBody,
                sourceUrl: source.feedUrl,
                linkSpecs: linkSpecs,
              ),
            )
          : _parseAndClassifyFeed(
              xmlBody: xmlBody,
              sourceUrl: source.feedUrl,
              linkSpecs: linkSpecs,
              parser: _rssParser,
              classifier: _classifier,
            );

      final batchItems = parsedPayloads
          .map(
            (payload) => FeedArticleUpsertItem(
              candidateId: payload.candidateId,
              canonicalUrl: payload.canonicalUrl,
              contentHash: payload.contentHash,
              title: payload.title,
              author: payload.author,
              rssSummary: payload.rssSummary,
              fullContentHtml: payload.fullContentHtml,
              fullContentStatus: payload.fullContentStatus,
              imageUrl: payload.imageUrl,
              publishedAt: payload.publishedAt,
              readTimeMins: payload.readTimeMins,
              sourceId: source.id,
              guid: payload.guid,
              examRelevances: payload.relevances
                  .map(
                    (rel) => ArticleExamRelevanceCompanion.insert(
                      articleId: payload.candidateId,
                      examId: rel.examId,
                      relevanceScore: Value(rel.relevanceScore),
                      syllabusTagsJson: Value(jsonEncode(rel.syllabusTags)),
                      isNoiseDemoted: Value(rel.isNoiseDemoted),
                    ),
                  )
                  .toList(growable: false),
            ),
          )
          .toList(growable: false);

      final ingested = await _db.batchUpsertArticlesFromFeed(batchItems);

      await _db.updateSourceSyncState(
        sourceId: source.id,
        etag: response.headers.value('etag'),
        lastModified: response.headers.value('last-modified'),
        lastSyncedAt: DateTime.now(),
        lastError: null,
      );

      return ingested;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final detail = code != null
          ? 'HTTP $code (${e.response?.statusMessage ?? 'Error'})'
          : (e.message ?? e.type.name);
      await _db.updateSourceSyncState(
        sourceId: source.id,
        lastSyncedAt: DateTime.now(),
        lastError: detail,
      );
      return null;
    } catch (e) {
      await _db.updateSourceSyncState(
        sourceId: source.id,
        lastSyncedAt: DateTime.now(),
        lastError: e.toString(),
      );
      return null;
    }
  }

  Future<ExtractedArticleResult> ensureFullContentLoaded(
    ExamFeedArticle article, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        article.fullContentStatus == FullContentStatus.extracted) {
      if (article.fullContentHtml != null) {
        return ExtractedArticleResult(
          status: FullContentStatus.extracted,
          html: article.fullContentHtml,
          imageUrl: article.imageUrl,
          readTimeMins: article.readTimeMins,
        );
      }

      // Feed list queries omit fullContentHtml to keep memory bounded; hydrate
      // cached extracted HTML from the DB before making any network request.
      final cached = await _db
          .watchArticleById(articleId: article.id, examId: article.examId)
          .first;
      if (cached?.fullContentHtml != null) {
        return ExtractedArticleResult(
          status: FullContentStatus.extracted,
          html: cached!.fullContentHtml,
          imageUrl: cached.imageUrl ?? article.imageUrl,
          readTimeMins: cached.readTimeMins,
        );
      }
    }

    final result = await _extractor.extract(article.canonicalUrl);
    await _db.saveExtractedContent(
      articleId: article.id,
      fullContentHtml: result.html,
      status: result.status,
      readTimeMins: result.readTimeMins,
      imageUrl: result.imageUrl,
    );
    return result;
  }

  Future<void> markRead(String articleId, {required bool isRead}) =>
      _db.setArticleRead(articleId: articleId, isRead: isRead);

  Future<void> toggleBookmark(String articleId, {required bool isBookmarked}) =>
      _db.setArticleBookmark(articleId: articleId, isBookmarked: isBookmarked);

  Future<void> markAllReadForExam(String examId) =>
      _db.markAllReadForExam(examId);

  Future<void> updateReadingProgress(String articleId, double progress) =>
      _db.updateArticleReadingProgress(articleId, progress);

  Future<void> saveTtsProgress({
    required String articleId,
    required int segmentIndex,
    required int totalSegments,
  }) =>
      _db.updateTtsProgress(
        articleId: articleId,
        segmentIndex: segmentIndex,
        totalSegments: totalSegments,
      );

  Future<List<ExamFeedArticle>> findRelatedReadArticles(
    ExamFeedArticle article,
  ) {
    return _db.findRelatedReadArticles(
      excludeArticleId: article.id,
      examId: article.examId,
      tags: article.syllabusTags,
    );
  }

  Future<List<ExamFeedArticle>> findFreeOfficialAlternatives(
    ExamFeedArticle article,
  ) {
    return _db.findFreeOfficialAlternatives(
      excludeArticleId: article.id,
      examId: article.examId,
      tags: article.syllabusTags,
    );
  }

  Future<List<ExamFeedArticle>> searchArticles({
    required String query,
    String? examId,
  }) =>
      _db.searchArticles(query: query, examId: examId);

  Stream<List<ExamFeedArticle>> watchSearchArticles({
    required String query,
    String? examId,
  }) =>
      _db.watchSearchArticles(query: query, examId: examId);

  Future<void> addCustomSource({
    required String urlOrSite,
    required List<String> examIds,
    String? customTitle,
    String category = 'Custom',
  }) async {
    var feedUrl = urlOrSite.trim();
    if (!feedUrl.startsWith('http://') && !feedUrl.startsWith('https://')) {
      feedUrl = 'https://$feedUrl';
    }

    // Attempt direct parse first; if HTML page, try feed auto-discovery
    final response = await _dio.get<String>(
      feedUrl,
      options: Options(responseType: ResponseType.plain),
    );
    final body = response.data ?? '';

    var resolvedFeedUrl = feedUrl;
    ParsedFeed? parsed;
    try {
      parsed = _rssParser.parse(body);
    } catch (_) {
      final discovered = await _extractor.discoverFeedUrls(feedUrl);
      if (discovered.isEmpty) {
        throw const FormatException(
          'Could not find a valid RSS or Atom feed at that URL.',
        );
      }
      resolvedFeedUrl = discovered.first;
      final feedRes = await _dio.get<String>(
        resolvedFeedUrl,
        options: Options(responseType: ResponseType.plain),
      );
      parsed = _rssParser.parse(feedRes.data ?? '');
    }

    final finalTitle = (customTitle != null && customTitle.trim().isNotEmpty)
        ? customTitle.trim()
        : parsed.title;
    final sourceId = UrlCanonicalizer.idFromString(resolvedFeedUrl);
    final host = Uri.tryParse(resolvedFeedUrl)?.host ?? '';

    await _db.upsertSourceWithExams(
      source: SourcesCompanion.insert(
        id: sourceId,
        title: finalTitle,
        feedUrl: resolvedFeedUrl,
        siteUrl: Value(parsed.siteUrl.isNotEmpty ? parsed.siteUrl : feedUrl),
        publisher: Value(host),
        category: Value(category),
      ),
      examLinks: examIds
          .map(
            (examId) => ExamSourcesCompanion.insert(
              examId: examId,
              sourceId: sourceId,
              priorityWeight: const Value(75),
              defaultTagsJson: Value(jsonEncode([category])),
            ),
          )
          .toList(),
    );

    final addedSources = await _db.getEnabledSourcesForExams(examIds);
    final added = addedSources.where((s) => s.id == sourceId).firstOrNull;
    if (added != null) {
      await _syncSingleSource(added);
    }
  }

  Future<void> setSourceEnabled(String sourceId, bool enabled) =>
      _db.setSourceEnabled(sourceId, enabled);

  Future<void> setSourceExamLink({
    required String sourceId,
    required String examId,
    required bool linked,
  }) =>
      _db.setSourceExamLink(sourceId: sourceId, examId: examId, linked: linked);

  Future<void> deleteSource(String sourceId) => _db.deleteSource(sourceId);

  Future<int> importOpml({
    required String opmlXml,
    required List<String> targetExamIds,
  }) async {
    final entries = _opmlService.parseOpml(opmlXml);
    var count = 0;
    for (final entry in entries) {
      final sourceId = UrlCanonicalizer.idFromString(entry.feedUrl);
      await _db.upsertSourceWithExams(
        source: SourcesCompanion.insert(
          id: sourceId,
          title: entry.title,
          feedUrl: entry.feedUrl,
          siteUrl: Value(entry.siteUrl),
          category: Value(entry.category),
        ),
        examLinks: targetExamIds
            .map(
              (examId) => ExamSourcesCompanion.insert(
                examId: examId,
                sourceId: sourceId,
                priorityWeight: const Value(70),
                defaultTagsJson: Value(jsonEncode([entry.category])),
              ),
            )
            .toList(),
      );
      count++;
    }
    return count;
  }

  Future<String> exportOpml() async {
    final sources = await _db.watchAllSourcesWithExamLinks().first;
    return _opmlService.exportOpml(sources);
  }

  Future<Map<String, dynamic>> exportBackupSnapshot() =>
      _db.exportBackupSnapshot();

  Future<({int sourcesRestored, int articlesRestored})> importBackupSnapshot(
    Map<String, dynamic> snapshot, {
    bool replaceExisting = false,
  }) =>
      _db.importBackupSnapshot(snapshot, replaceExisting: replaceExisting);
}

class _ExamLinkSpec {
  const _ExamLinkSpec({
    required this.examId,
    required this.defaultTagsJson,
    required this.priorityWeight,
  });

  final String examId;
  final String defaultTagsJson;
  final int priorityWeight;
}

class _ParsedRelevancePayload {
  const _ParsedRelevancePayload({
    required this.examId,
    required this.relevanceScore,
    required this.syllabusTags,
    required this.isNoiseDemoted,
  });

  final String examId;
  final int relevanceScore;
  final List<String> syllabusTags;
  final bool isNoiseDemoted;
}

class _ParsedUpsertPayload {
  const _ParsedUpsertPayload({
    required this.candidateId,
    required this.canonicalUrl,
    required this.contentHash,
    required this.title,
    required this.author,
    required this.rssSummary,
    required this.fullContentHtml,
    required this.fullContentStatus,
    required this.imageUrl,
    required this.publishedAt,
    required this.readTimeMins,
    required this.guid,
    required this.relevances,
  });

  final String candidateId;
  final String canonicalUrl;
  final String contentHash;
  final String title;
  final String? author;
  final String rssSummary;
  final String? fullContentHtml;
  final FullContentStatus fullContentStatus;
  final String? imageUrl;
  final DateTime publishedAt;
  final int readTimeMins;
  final String? guid;
  final List<_ParsedRelevancePayload> relevances;
}

/// Parses raw RSS/Atom XML and classifies up to 40 items off the UI isolate.
List<_ParsedUpsertPayload> _parseAndClassifyFeed({
  required String xmlBody,
  required String sourceUrl,
  required List<_ExamLinkSpec> linkSpecs,
  RssParserService? parser,
  RuleClassifier? classifier,
}) {
  final effectiveParser = parser ?? RssParserService();
  final effectiveClassifier = classifier ?? RuleClassifier();
  final parsed = effectiveParser.parse(
    xmlBody,
    maxItems: 40,
    sourceUrl: sourceUrl,
  );

  final decodedLinks = linkSpecs.map((spec) {
    List<String> defaultTags;
    try {
      defaultTags = (jsonDecode(spec.defaultTagsJson) as List<dynamic>)
          .map((e) => e.toString())
          .toList(growable: false);
    } catch (_) {
      defaultTags = const [];
    }
    return (spec: spec, defaultTags: defaultTags);
  }).toList(growable: false);

  return parsed.items.take(40).map((item) {
    final canonicalUrl = UrlCanonicalizer.canonicalize(item.link);
    final contentHash = UrlCanonicalizer.contentHash(
      title: item.title,
      publishedAt: item.publishedAt,
    );
    final candidateId = UrlCanonicalizer.idFromString(canonicalUrl);

    final relevances = decodedLinks.map((entry) {
      final result = effectiveClassifier.classify(
        examId: entry.spec.examId,
        title: item.title,
        summary: item.summaryText,
        sourcePriorityWeight: entry.spec.priorityWeight,
        sourceDefaultTags: entry.defaultTags,
      );
      return _ParsedRelevancePayload(
        examId: entry.spec.examId,
        relevanceScore: result.relevanceScore,
        syllabusTags: result.syllabusTags,
        isNoiseDemoted: result.isNoiseDemoted,
      );
    }).toList(growable: false);

    return _ParsedUpsertPayload(
      candidateId: candidateId,
      canonicalUrl: canonicalUrl,
      contentHash: contentHash,
      title: item.title,
      author: item.author,
      rssSummary: item.summaryText,
      fullContentHtml: item.contentHtml,
      fullContentStatus: item.contentHtml != null
          ? FullContentStatus.extracted
          : FullContentStatus.summaryOnly,
      imageUrl: item.imageUrl,
      publishedAt: item.publishedAt,
      readTimeMins: item.readTimeMins,
      guid: item.guid,
      relevances: relevances,
    );
  }).toList(growable: false);
}
