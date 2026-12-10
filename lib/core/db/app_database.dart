import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:feed_lens/core/db/tables/feed_tables.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'feed_lens.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

class FeedArticleUpsertItem {
  const FeedArticleUpsertItem({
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
    required this.sourceId,
    required this.guid,
    required this.examRelevances,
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
  final String sourceId;
  final String? guid;
  final List<ArticleExamRelevanceCompanion> examRelevances;
}

@DriftDatabase(
  tables: [
    Exams,
    Sources,
    ExamSources,
    Articles,
    ArticleSources,
    ArticleExamRelevance,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_articles_published '
            'ON articles (published_at DESC);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_articles_read '
            'ON articles (is_read, published_at DESC);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_relevance_exam '
            'ON article_exam_relevance (exam_id, is_noise_demoted, relevance_score DESC);',
          );
          await customStatement(
            'CREATE VIRTUAL TABLE IF NOT EXISTS articles_fts USING fts5('
            'article_id UNINDEXED, '
            'title, '
            'rss_summary, '
            'full_text, '
            'author'
            ');',
          );
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(articles, articles.ttsSegmentIndex);
            await m.addColumn(articles, articles.ttsTotalSegments);
          }
          if (from < 3) {
            // Clear cached ETags once so existing articles re-sync corrected timestamps
            await customStatement(
              'UPDATE sources SET etag = NULL, last_modified = NULL;',
            );
          }
          if (from < 4) {
            await m.addColumn(articles, articles.userTagsJson);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  // ---------------------------------------------------------------------------
  // Exams
  // ---------------------------------------------------------------------------

  Future<void> upsertExam(ExamsCompanion entry) async {
    await into(exams).insertOnConflictUpdate(entry);
  }

  Future<void> setSelectedExams(Set<String> selectedIds) async {
    await transaction(() async {
      final allExams = await select(exams).get();
      for (final exam in allExams) {
        final shouldSelect = selectedIds.contains(exam.id);
        if (exam.isSelected != shouldSelect) {
          await (update(exams)..where((e) => e.id.equals(exam.id))).write(
            ExamsCompanion(isSelected: Value(shouldSelect)),
          );
        }
      }
    });
  }

  Stream<List<ExamModel>> watchAllExamsWithUnreadCounts() {
    const sql = '''
      SELECT
        e.id,
        e.name,
        e.short_name,
        e.tagline,
        e.accent_color_hex,
        e.is_selected,
        e.sort_order,
        COUNT(DISTINCT CASE WHEN a.is_read = 0 AND aer.is_noise_demoted = 0 THEN a.id END) AS unread_count
      FROM exams e
      LEFT JOIN article_exam_relevance aer ON aer.exam_id = e.id
      LEFT JOIN articles a ON a.id = aer.article_id
      GROUP BY e.id
      ORDER BY e.sort_order ASC
    ''';

    return customSelect(
      sql,
      readsFrom: {exams, articleExamRelevance, articles},
    ).watch().map((rows) {
      return rows.map((row) {
        return ExamModel(
          id: row.read<String>('id'),
          name: row.read<String>('name'),
          shortName: row.read<String>('short_name'),
          tagline: row.read<String>('tagline'),
          accentColorHex: row.read<int>('accent_color_hex'),
          isSelected: row.read<bool>('is_selected'),
          sortOrder: row.read<int>('sort_order'),
          unreadCount: row.read<int>('unread_count'),
        );
      }).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Sources
  // ---------------------------------------------------------------------------

  Future<void> upsertSourceWithExams({
    required SourcesCompanion source,
    required List<ExamSourcesCompanion> examLinks,
  }) async {
    await transaction(() async {
      final existingByUrl = await (select(sources)
            ..where((s) => s.feedUrl.equals(source.feedUrl.value)))
          .getSingleOrNull();

      final String sourceId;
      if (existingByUrl != null) {
        sourceId = existingByUrl.id;
        await (update(sources)..where((s) => s.id.equals(sourceId))).write(
          source.copyWith(id: const Value.absent()),
        );
      } else {
        sourceId = source.id.value;
        await into(sources).insertOnConflictUpdate(source);
      }

      for (final link in examLinks) {
        await into(examSources).insertOnConflictUpdate(
          link.copyWith(sourceId: Value(sourceId)),
        );
      }
    });
  }

  Future<void> setSourceEnabled(String sourceId, bool enabled) async {
    await (update(sources)..where((s) => s.id.equals(sourceId)))
        .write(SourcesCompanion(isEnabled: Value(enabled)));
  }

  Future<void> setSourceExamLink({
    required String sourceId,
    required String examId,
    required bool linked,
    int priorityWeight = 75,
    List<String> defaultTags = const [],
  }) async {
    if (linked) {
      await into(examSources).insertOnConflictUpdate(
        ExamSourcesCompanion.insert(
          examId: examId,
          sourceId: sourceId,
          priorityWeight: Value(priorityWeight),
          defaultTagsJson: Value(jsonEncode(defaultTags)),
        ),
      );
    } else {
      await (delete(examSources)
            ..where((es) => es.examId.equals(examId) & es.sourceId.equals(sourceId)))
          .go();
    }
  }

  Future<void> deleteSource(String sourceId) async {
    await (delete(sources)..where((s) => s.id.equals(sourceId))).go();
  }

  /// Removes orphaned articles left without any backing feed source (e.g.
  /// after removing deprecated starter feeds) along with their FTS entries.
  Future<int> pruneOrphanedArticles() async {
    await customStatement(
      '''
      DELETE FROM articles_fts
      WHERE article_id NOT IN (SELECT DISTINCT article_id FROM article_sources)
      ''',
    );
    return customUpdate(
      '''
      DELETE FROM articles
      WHERE id NOT IN (SELECT DISTINCT article_id FROM article_sources)
      ''',
      updates: {articles},
    );
  }

  Future<void> updateSourceSyncState({
    required String sourceId,
    String? etag,
    String? lastModified,
    DateTime? lastSyncedAt,
    String? lastError,
  }) async {
    await (update(sources)..where((s) => s.id.equals(sourceId))).write(
      SourcesCompanion(
        etag: etag != null ? Value(etag) : const Value.absent(),
        lastModified:
            lastModified != null ? Value(lastModified) : const Value.absent(),
        lastSyncedAt: Value(lastSyncedAt ?? DateTime.now()),
        lastError: Value(lastError),
      ),
    );
  }

  Future<List<SourceWithExamLinks>> getEnabledSourcesForExams(
    List<String> examIds,
  ) async {
    final allSources =
        await (select(sources)..where((s) => s.isEnabled.equals(true))).get();
    final links = await select(examSources).get();

    final examMap = <String, List<String>>{};
    for (final link in links) {
      examMap.putIfAbsent(link.sourceId, () => []).add(link.examId);
    }

    return allSources
        .map((s) => SourceWithExamLinks(
              id: s.id,
              title: s.title,
              feedUrl: s.feedUrl,
              siteUrl: s.siteUrl,
              publisher: s.publisher,
              category: s.category,
              isOfficialGov: s.isOfficialGov,
              isEnabled: s.isEnabled,
              examIds: examMap[s.id] ?? const [],
              etag: s.etag,
              lastModified: s.lastModified,
              lastSyncedAt: s.lastSyncedAt,
              lastError: s.lastError,
            ))
        .where((s) =>
            examIds.isEmpty || s.examIds.any((id) => examIds.contains(id)))
        .toList();
  }

  Stream<List<SourceWithExamLinks>> watchAllSourcesWithExamLinks() {
    return select(sources).watch().asyncMap((sourceRows) async {
      final links = await select(examSources).get();
      final examMap = <String, List<String>>{};
      for (final link in links) {
        examMap.putIfAbsent(link.sourceId, () => []).add(link.examId);
      }
      return sourceRows
          .map((s) => SourceWithExamLinks(
                id: s.id,
                title: s.title,
                feedUrl: s.feedUrl,
                siteUrl: s.siteUrl,
                publisher: s.publisher,
                category: s.category,
                isOfficialGov: s.isOfficialGov,
                isEnabled: s.isEnabled,
                examIds: examMap[s.id] ?? const [],
                etag: s.etag,
                lastModified: s.lastModified,
                lastSyncedAt: s.lastSyncedAt,
                lastError: s.lastError,
              ))
          .toList();
    });
  }

  Future<List<ExamSource>> getExamLinksForSource(String sourceId) {
    return (select(examSources)..where((es) => es.sourceId.equals(sourceId)))
        .get();
  }

  // ---------------------------------------------------------------------------
  // Articles & Cross-Exam Deduplication
  // ---------------------------------------------------------------------------

  static const String _articleListColumns = '''
    a.id, a.canonical_url, a.title, a.author, a.rss_summary,
    NULL AS full_content_html, a.full_content_status, a.image_url,
    a.published_at, a.read_time_mins, a.is_read, a.read_at,
    a.is_bookmarked, a.bookmarked_at, a.reading_progress,
    a.tts_segment_index, a.tts_total_segments, a.user_tags_json
  ''';

  Future<String> upsertArticleFromFeed({
    required String candidateId,
    required String canonicalUrl,
    required String contentHash,
    required String title,
    required String? author,
    required String rssSummary,
    required String? fullContentHtml,
    required FullContentStatus fullContentStatus,
    required String? imageUrl,
    required DateTime publishedAt,
    required int readTimeMins,
    required String sourceId,
    required String? guid,
    required List<ArticleExamRelevanceCompanion> examRelevances,
  }) async {
    return transaction(() async {
      return _upsertSingleFeedItemInTx(
        FeedArticleUpsertItem(
          candidateId: candidateId,
          canonicalUrl: canonicalUrl,
          contentHash: contentHash,
          title: title,
          author: author,
          rssSummary: rssSummary,
          fullContentHtml: fullContentHtml,
          fullContentStatus: fullContentStatus,
          imageUrl: imageUrl,
          publishedAt: publishedAt,
          readTimeMins: readTimeMins,
          sourceId: sourceId,
          guid: guid,
          examRelevances: examRelevances,
        ),
      );
    });
  }

  Future<int> batchUpsertArticlesFromFeed(
    List<FeedArticleUpsertItem> items,
  ) async {
    if (items.isEmpty) return 0;
    return transaction(() async {
      for (final item in items) {
        await _upsertSingleFeedItemInTx(item);
      }
      return items.length;
    });
  }

  Future<String> _upsertSingleFeedItemInTx(FeedArticleUpsertItem item) async {
    Article? existing = await (select(articles)
          ..where((a) => a.canonicalUrl.equals(item.canonicalUrl)))
        .getSingleOrNull();

    existing ??= await (select(articles)
          ..where((a) => a.contentHash.equals(item.contentHash))
          ..limit(1))
        .getSingleOrNull();

    late final String articleId;
    if (existing != null) {
      articleId = existing.id;
      final shouldUpgradeContent = existing.fullContentHtml == null &&
          item.fullContentHtml != null &&
          item.fullContentHtml!.isNotEmpty;
      final shouldAddImage =
          existing.imageUrl == null && item.imageUrl != null;
      final shouldFixTimestamp =
          existing.publishedAt.difference(item.publishedAt).inMinutes.abs() > 5;
      if (shouldUpgradeContent || shouldAddImage || shouldFixTimestamp) {
        await (update(articles)..where((a) => a.id.equals(articleId))).write(
          ArticlesCompanion(
            publishedAt: shouldFixTimestamp
                ? Value(item.publishedAt)
                : const Value.absent(),
            imageUrl:
                shouldAddImage ? Value(item.imageUrl) : const Value.absent(),
            fullContentHtml: shouldUpgradeContent
                ? Value(item.fullContentHtml)
                : const Value.absent(),
            fullContentStatus: shouldUpgradeContent
                ? Value(item.fullContentStatus.code)
                : const Value.absent(),
            readTimeMins: shouldUpgradeContent
                ? Value(item.readTimeMins)
                : const Value.absent(),
          ),
        );
      }
    } else {
      articleId = item.candidateId;
      await into(articles).insert(
        ArticlesCompanion.insert(
          id: articleId,
          canonicalUrl: item.canonicalUrl,
          contentHash: item.contentHash,
          title: item.title,
          author: Value(item.author),
          rssSummary: Value(item.rssSummary),
          fullContentHtml: Value(item.fullContentHtml),
          fullContentStatus: Value(item.fullContentStatus.code),
          imageUrl: Value(item.imageUrl),
          publishedAt: item.publishedAt,
          readTimeMins: Value(item.readTimeMins),
        ),
      );
      await _syncFtsRow(
        articleId: articleId,
        title: item.title,
        rssSummary: item.rssSummary,
        fullText:
            _stripHtmlForFts(item.fullContentHtml ?? item.rssSummary),
        author: item.author ?? '',
      );
    }

    await into(articleSources).insert(
      ArticleSourcesCompanion.insert(
        articleId: articleId,
        sourceId: item.sourceId,
        guid: Value(item.guid),
        fetchedAt: DateTime.now(),
      ),
      mode: InsertMode.insertOrIgnore,
    );

    for (final rel in item.examRelevances) {
      await into(articleExamRelevance).insert(
        rel.copyWith(articleId: Value(articleId)),
        mode: InsertMode.insertOrIgnore,
      );
    }

    return articleId;
  }

  Future<void> _syncFtsRow({
    required String articleId,
    required String title,
    required String rssSummary,
    required String fullText,
    required String author,
  }) async {
    await customStatement(
      'DELETE FROM articles_fts WHERE article_id = ?',
      [articleId],
    );
    await customStatement(
      'INSERT INTO articles_fts (article_id, title, rss_summary, full_text, author) '
      'VALUES (?, ?, ?, ?, ?)',
      [articleId, title, rssSummary, fullText, author],
    );
  }

  Stream<List<ExamFeedArticle>> watchArticlesForExam({
    required String examId,
    FeedReadFilter readFilter = FeedReadFilter.all,
    bool unreadOnly = false,
    bool hideNoise = false,
    String? syllabusTag,
    String? sourceId,
    bool sortByRelevance = false,
    DateTime? publishedOnDate,
    int limit = 150,
  }) {
    final effectiveReadFilter =
        unreadOnly ? FeedReadFilter.unread : readFilter;
    final whereClauses = <String>[
      'aer.exam_id = ?',
      's.is_enabled = 1',
    ];
    final vars = <Variable<Object>>[Variable.withString(examId)];

    switch (effectiveReadFilter) {
      case FeedReadFilter.all:
        break;
      case FeedReadFilter.unread:
        whereClauses.add('a.is_read = 0');
      case FeedReadFilter.read:
        whereClauses.add('a.is_read = 1');
    }
    if (hideNoise) {
      whereClauses.add('aer.is_noise_demoted = 0');
    }
    if (sourceId != null && sourceId.isNotEmpty) {
      whereClauses.add('s.id = ?');
      vars.add(Variable.withString(sourceId));
    }
    if (syllabusTag != null && syllabusTag.isNotEmpty) {
      whereClauses.add('aer.syllabus_tags_json LIKE ?');
      vars.add(Variable.withString('%"$syllabusTag"%'));
    }
    if (publishedOnDate != null) {
      final start = DateTime(
        publishedOnDate.year,
        publishedOnDate.month,
        publishedOnDate.day,
      );
      final end = start.add(const Duration(days: 1));
      whereClauses.add('a.published_at >= ? AND a.published_at < ?');
      vars.add(Variable.withInt(start.millisecondsSinceEpoch ~/ 1000));
      vars.add(Variable.withInt(end.millisecondsSinceEpoch ~/ 1000));
    }

    final orderBy = sortByRelevance
        ? 'aer.relevance_score DESC, a.published_at DESC'
        : 'a.published_at DESC, aer.relevance_score DESC';

    vars.add(Variable.withInt(limit));

    final sql = '''
      SELECT
        $_articleListColumns,
        aer.exam_id AS ctx_exam_id,
        aer.relevance_score,
        aer.syllabus_tags_json,
        aer.is_noise_demoted,
        MIN(s.title) AS source_title,
        MIN(s.publisher) AS source_publisher,
        MAX(s.is_official_gov) AS is_official_gov,
        (
          SELECT GROUP_CONCAT(e2.short_name, '|')
          FROM article_exam_relevance aer2
          INNER JOIN exams e2 ON e2.id = aer2.exam_id
          WHERE aer2.article_id = a.id
            AND aer2.exam_id != aer.exam_id
            AND aer2.is_noise_demoted = 0
            AND e2.is_selected = 1
        ) AS other_exam_short_names
      FROM articles a
      INNER JOIN article_exam_relevance aer ON aer.article_id = a.id
      INNER JOIN article_sources asrc ON asrc.article_id = a.id
      INNER JOIN sources s ON s.id = asrc.source_id
      INNER JOIN exam_sources es ON es.source_id = s.id AND es.exam_id = aer.exam_id
      WHERE ${whereClauses.join(' AND ')}
      GROUP BY a.id
      ORDER BY $orderBy
      LIMIT ?
    ''';

    return customSelect(
      sql,
      variables: vars,
      readsFrom: {
        articles,
        articleExamRelevance,
        articleSources,
        sources,
        examSources,
        exams,
      },
    ).watch().map((rows) => rows.map(_mapRowToExamFeedArticle).toList());
  }

  Stream<ExamFeedArticle?> watchArticleById({
    required String articleId,
    required String examId,
  }) {
    const sql = '''
      SELECT
        a.*,
        COALESCE(aer.exam_id, ?) AS ctx_exam_id,
        COALESCE(aer.relevance_score, 50) AS relevance_score,
        COALESCE(aer.syllabus_tags_json, '[]') AS syllabus_tags_json,
        COALESCE(aer.is_noise_demoted, 0) AS is_noise_demoted,
        COALESCE(MIN(s.title), 'RSS Source') AS source_title,
        COALESCE(MIN(s.publisher), '') AS source_publisher,
        COALESCE(MAX(s.is_official_gov), 0) AS is_official_gov,
        (
          SELECT GROUP_CONCAT(e2.short_name, '|')
          FROM article_exam_relevance aer2
          INNER JOIN exams e2 ON e2.id = aer2.exam_id
          WHERE aer2.article_id = a.id
            AND aer2.exam_id != ?
            AND aer2.is_noise_demoted = 0
        ) AS other_exam_short_names
      FROM articles a
      LEFT JOIN article_exam_relevance aer
        ON aer.article_id = a.id AND aer.exam_id = ?
      LEFT JOIN article_sources asrc ON asrc.article_id = a.id
      LEFT JOIN sources s ON s.id = asrc.source_id
      WHERE a.id = ?
      GROUP BY a.id
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withString(examId),
        Variable.withString(examId),
        Variable.withString(examId),
        Variable.withString(articleId),
      ],
      readsFrom: {articles, articleExamRelevance, articleSources, sources, exams},
    ).watchSingleOrNull().map(
          (row) => row == null ? null : _mapRowToExamFeedArticle(row),
        );
  }

  Stream<List<ExamFeedArticle>> watchBookmarkedArticles({
    String? examId,
    String? tag,
  }) {
    final clauses = <String>['a.is_bookmarked = 1'];
    final vars = <Variable<Object>>[];
    if (examId != null) {
      clauses.add('aer.exam_id = ?');
      vars.add(Variable.withString(examId));
    }
    if (tag != null && tag.isNotEmpty) {
      clauses.add('(a.user_tags_json LIKE ? OR aer.syllabus_tags_json LIKE ?)');
      final pattern = Variable.withString('%"$tag"%');
      vars.add(pattern);
      vars.add(pattern);
    }

    final sql = '''
      SELECT
        $_articleListColumns,
        COALESCE(MIN(aer.exam_id), 'upsc_cse') AS ctx_exam_id,
        COALESCE(MAX(aer.relevance_score), 50) AS relevance_score,
        COALESCE(MAX(aer.syllabus_tags_json), '[]') AS syllabus_tags_json,
        0 AS is_noise_demoted,
        COALESCE(MIN(s.title), 'RSS Source') AS source_title,
        COALESCE(MIN(s.publisher), '') AS source_publisher,
        COALESCE(MAX(s.is_official_gov), 0) AS is_official_gov,
        '' AS other_exam_short_names
      FROM articles a
      LEFT JOIN article_exam_relevance aer ON aer.article_id = a.id
      LEFT JOIN article_sources asrc ON asrc.article_id = a.id
      LEFT JOIN sources s ON s.id = asrc.source_id
      WHERE ${clauses.join(' AND ')}
      GROUP BY a.id
      ORDER BY a.bookmarked_at DESC, a.published_at DESC
    ''';

    return customSelect(
      sql,
      variables: vars,
      readsFrom: {articles, articleExamRelevance, articleSources, sources},
    ).watch().map((rows) => rows.map(_mapRowToExamFeedArticle).toList());
  }

  Future<void> setArticleUserTags({
    required String articleId,
    required List<String> tags,
  }) async {
    final cleaned = <String>[];
    final seen = <String>{};
    for (final raw in tags) {
      final norm = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (norm.isEmpty) continue;
      if (seen.add(norm.toLowerCase())) {
        cleaned.add(norm);
      }
    }
    await (update(articles)..where((a) => a.id.equals(articleId))).write(
      ArticlesCompanion(userTagsJson: Value(jsonEncode(cleaned))),
    );
  }

  Stream<DailyBriefStats> watchDailyBriefStats(String examId) {
    final startOfDay = DateTime.now().copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
    final startEpoch = startOfDay.millisecondsSinceEpoch ~/ 1000;

    const sql = '''
      SELECT
        COUNT(DISTINCT CASE WHEN a.published_at >= ? THEN a.id END) AS total_today,
        COUNT(DISTINCT CASE WHEN a.published_at >= ? AND a.is_read = 1 THEN a.id END) AS read_today,
        COUNT(DISTINCT CASE WHEN a.is_read = 0 AND aer.relevance_score >= 75 THEN a.id END) AS high_yield_unread,
        COALESCE(SUM(CASE WHEN a.published_at >= ? AND a.is_read = 0 THEN a.read_time_mins ELSE 0 END), 0) AS mins_left
      FROM articles a
      INNER JOIN article_exam_relevance aer ON aer.article_id = a.id
      INNER JOIN article_sources asrc ON asrc.article_id = a.id
      INNER JOIN sources s ON s.id = asrc.source_id
      INNER JOIN exam_sources es ON es.source_id = s.id AND es.exam_id = aer.exam_id
      WHERE aer.exam_id = ? AND s.is_enabled = 1
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withInt(startEpoch),
        Variable.withInt(startEpoch),
        Variable.withInt(startEpoch),
        Variable.withString(examId),
      ],
      readsFrom: {
        articles,
        articleExamRelevance,
        articleSources,
        sources,
        examSources,
      },
    ).watchSingle().map((row) {
      return DailyBriefStats(
        totalToday: row.read<int>('total_today'),
        readToday: row.read<int>('read_today'),
        highYieldUnread: row.read<int>('high_yield_unread'),
        estimatedMinutesLeft: row.read<int>('mins_left'),
      );
    });
  }

  // Global Read & Bookmark Mutations (Cross-Exam Sync!)
  Future<void> setArticleRead({
    required String articleId,
    required bool isRead,
  }) async {
    await (update(articles)..where((a) => a.id.equals(articleId))).write(
      ArticlesCompanion(
        isRead: Value(isRead),
        readAt: Value(isRead ? DateTime.now() : null),
      ),
    );
  }

  Future<void> setArticleBookmark({
    required String articleId,
    required bool isBookmarked,
  }) async {
    await (update(articles)..where((a) => a.id.equals(articleId))).write(
      ArticlesCompanion(
        isBookmarked: Value(isBookmarked),
        bookmarkedAt: Value(isBookmarked ? DateTime.now() : null),
      ),
    );
  }

  Future<void> markAllReadForExam(String examId) async {
    await customStatement(
      '''
      UPDATE articles
      SET is_read = 1, read_at = COALESCE(read_at, strftime('%s', 'now'))
      WHERE is_read = 0
        AND id IN (
          SELECT article_id FROM article_exam_relevance WHERE exam_id = ?
        )
      ''',
      [examId],
    );
  }

  Future<void> updateArticleReadingProgress(
    String articleId,
    double progress,
  ) async {
    final clamped = progress.clamp(0.0, 1.0);
    await (update(articles)..where((a) => a.id.equals(articleId))).write(
      ArticlesCompanion(readingProgress: Value(clamped)),
    );
  }

  Future<void> updateTtsProgress({
    required String articleId,
    required int segmentIndex,
    required int totalSegments,
  }) async {
    await (update(articles)..where((a) => a.id.equals(articleId))).write(
      ArticlesCompanion(
        ttsSegmentIndex: Value(segmentIndex.clamp(0, totalSegments)),
        ttsTotalSegments: Value(totalSegments),
      ),
    );
  }

  Future<List<ExamFeedArticle>> getUnreadHighYieldSince({
    required int sinceEpoch,
    required List<String> examIds,
    int limit = 10,
  }) async {
    if (examIds.isEmpty) return const [];
    final placeholders = List.filled(examIds.length, '?').join(', ');
    final vars = <Variable<Object>>[
      Variable.withInt(sinceEpoch),
      ...examIds.map(Variable.withString),
      Variable.withInt(limit),
    ];

    final sql = '''
      SELECT
        a.*,
        MIN(aer.exam_id) AS ctx_exam_id,
        MAX(aer.relevance_score) AS relevance_score,
        MAX(aer.syllabus_tags_json) AS syllabus_tags_json,
        0 AS is_noise_demoted,
        COALESCE(MIN(s.title), 'RSS Source') AS source_title,
        COALESCE(MIN(s.publisher), '') AS source_publisher,
        COALESCE(MAX(s.is_official_gov), 0) AS is_official_gov,
        '' AS other_exam_short_names
      FROM articles a
      INNER JOIN article_exam_relevance aer ON aer.article_id = a.id
      LEFT JOIN article_sources asrc ON asrc.article_id = a.id
      LEFT JOIN sources s ON s.id = asrc.source_id
      WHERE a.is_read = 0
        AND aer.is_noise_demoted = 0
        AND a.published_at > ?
        AND aer.exam_id IN ($placeholders)
      GROUP BY a.id
      ORDER BY MAX(aer.relevance_score) DESC, a.published_at DESC
      LIMIT ?
    ''';

    final rows = await customSelect(sql, variables: vars).get();
    return rows.map(_mapRowToExamFeedArticle).toList();
  }

  Future<void> saveExtractedContent({
    required String articleId,
    required String? fullContentHtml,
    required FullContentStatus status,
    required int readTimeMins,
    String? imageUrl,
  }) async {
    final existing = await (select(articles)
          ..where((a) => a.id.equals(articleId)))
        .getSingleOrNull();
    if (existing == null) return;

    await (update(articles)..where((a) => a.id.equals(articleId))).write(
      ArticlesCompanion(
        fullContentHtml: fullContentHtml != null
            ? Value(fullContentHtml)
            : const Value.absent(),
        fullContentStatus: Value(status.code),
        readTimeMins: Value(readTimeMins),
        imageUrl: existing.imageUrl == null && imageUrl != null
            ? Value(imageUrl)
            : const Value.absent(),
      ),
    );

    if (fullContentHtml != null && fullContentHtml.isNotEmpty) {
      await _syncFtsRow(
        articleId: articleId,
        title: existing.title,
        rssSummary: existing.rssSummary,
        fullText: _stripHtmlForFts(fullContentHtml),
        author: existing.author ?? '',
      );
    }
  }

  Future<List<ExamFeedArticle>> findRelatedReadArticles({
    required String excludeArticleId,
    required String examId,
    required List<String> tags,
    int limit = 3,
  }) async {
    if (tags.isEmpty) return const [];
    final tagConditions = tags
        .take(3)
        .map((_) => 'aer.syllabus_tags_json LIKE ?')
        .join(' OR ');

    final vars = <Variable<Object>>[
      Variable.withString(examId),
      Variable.withString(excludeArticleId),
      ...tags.take(3).map((t) => Variable.withString('%"$t"%')),
      Variable.withInt(limit),
    ];

    final sql = '''
      SELECT
        $_articleListColumns,
        aer.exam_id AS ctx_exam_id,
        aer.relevance_score,
        aer.syllabus_tags_json,
        aer.is_noise_demoted,
        MIN(s.title) AS source_title,
        MIN(s.publisher) AS source_publisher,
        MAX(s.is_official_gov) AS is_official_gov,
        '' AS other_exam_short_names
      FROM articles a
      INNER JOIN article_exam_relevance aer ON aer.article_id = a.id
      INNER JOIN article_sources asrc ON asrc.article_id = a.id
      INNER JOIN sources s ON s.id = asrc.source_id
      WHERE aer.exam_id = ?
        AND a.id != ?
        AND a.is_read = 1
        AND ($tagConditions)
      GROUP BY a.id
      ORDER BY a.read_at DESC, a.published_at DESC
      LIMIT ?
    ''';

    final rows = await customSelect(sql, variables: vars).get();
    return rows.map(_mapRowToExamFeedArticle).toList();
  }

  Future<List<ExamFeedArticle>> findFreeOfficialAlternatives({
    required String excludeArticleId,
    required String examId,
    required List<String> tags,
    int limit = 3,
  }) async {
    if (tags.isEmpty) return const [];
    final tagConditions = tags
        .take(2)
        .map((_) => 'aer.syllabus_tags_json LIKE ?')
        .join(' OR ');

    final vars = <Variable<Object>>[
      Variable.withString(examId),
      Variable.withString(excludeArticleId),
      ...tags.take(2).map((t) => Variable.withString('%"$t"%')),
      Variable.withInt(limit),
    ];

    final sql = '''
      SELECT
        $_articleListColumns,
        aer.exam_id AS ctx_exam_id,
        aer.relevance_score,
        aer.syllabus_tags_json,
        aer.is_noise_demoted,
        MIN(s.title) AS source_title,
        MIN(s.publisher) AS source_publisher,
        MAX(s.is_official_gov) AS is_official_gov,
        '' AS other_exam_short_names
      FROM articles a
      INNER JOIN article_exam_relevance aer ON aer.article_id = a.id
      INNER JOIN article_sources asrc ON asrc.article_id = a.id
      INNER JOIN sources s ON s.id = asrc.source_id
      WHERE aer.exam_id = ?
        AND a.id != ?
        AND s.is_official_gov = 1
        AND ($tagConditions)
      GROUP BY a.id
      ORDER BY a.published_at DESC
      LIMIT ?
    ''';

    final rows = await customSelect(sql, variables: vars).get();
    return rows.map(_mapRowToExamFeedArticle).toList();
  }

  // ---------------------------------------------------------------------------
  // Offline FTS5 Search
  // ---------------------------------------------------------------------------

  Future<List<ExamFeedArticle>> searchArticles({
    required String query,
    String? examId,
    int limit = 50,
  }) async {
    final selectable = _buildSearchSelectable(
      query: query,
      examId: examId,
      limit: limit,
    );
    if (selectable == null) return const [];
    return selectable.get();
  }

  Stream<List<ExamFeedArticle>> watchSearchArticles({
    required String query,
    String? examId,
    int limit = 50,
  }) {
    final selectable = _buildSearchSelectable(
      query: query,
      examId: examId,
      limit: limit,
    );
    if (selectable == null) return Stream.value(const []);
    return selectable.watch();
  }

  Selectable<ExamFeedArticle>? _buildSearchSelectable({
    required String query,
    String? examId,
    int limit = 50,
  }) {
    final cleaned = query.trim();
    if (cleaned.isEmpty) return null;

    // Sanitize FTS5 query tokens safely
    final tokens = cleaned
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .map((t) => '$t*')
        .toList();

    if (tokens.isEmpty) return null;
    final ftsQuery = tokens.join(' ');

    final examJoinFilter = examId != null ? 'AND aer.exam_id = ?' : '';
    final vars = <Variable<Object>>[
      Variable.withString(ftsQuery),
      Variable.withInt(limit),
      if (examId != null) Variable.withString(examId),
    ];

    final sql = '''
      SELECT
        $_articleListColumns,
        COALESCE(MIN(aer.exam_id), 'upsc_cse') AS ctx_exam_id,
        COALESCE(MAX(aer.relevance_score), 50) AS relevance_score,
        COALESCE(MAX(aer.syllabus_tags_json), '[]') AS syllabus_tags_json,
        0 AS is_noise_demoted,
        COALESCE(MIN(s.title), 'RSS Source') AS source_title,
        COALESCE(MIN(s.publisher), '') AS source_publisher,
        COALESCE(MAX(s.is_official_gov), 0) AS is_official_gov,
        '' AS other_exam_short_names
      FROM (
        SELECT article_id, rank AS fts_rank
        FROM articles_fts
        WHERE articles_fts MATCH ?
        ORDER BY rank
        LIMIT ?
      ) m
      INNER JOIN articles a ON a.id = m.article_id
      LEFT JOIN article_exam_relevance aer ON aer.article_id = a.id
      LEFT JOIN article_sources asrc ON asrc.article_id = a.id
      LEFT JOIN sources s ON s.id = asrc.source_id
      WHERE (s.id IS NULL OR s.is_enabled = 1) $examJoinFilter
      GROUP BY a.id
      ORDER BY MIN(m.fts_rank), a.published_at DESC
    ''';

    return customSelect(
      sql,
      variables: vars,
      readsFrom: {articles, articleExamRelevance, articleSources, sources},
    ).map(_mapRowToExamFeedArticle);
  }

  /// Clears cached full-article HTML for non-bookmarked articles older than
  /// [olderThanDays] while keeping headlines, summaries, metadata, and search
  /// index entries intact so historical articles remain searchable.
  Future<int> pruneOldCachedHtml({int olderThanDays = 30}) async {
    final cutoff = DateTime.now().subtract(Duration(days: olderThanDays));
    final cutoffEpoch = cutoff.millisecondsSinceEpoch ~/ 1000;
    final targets = await customSelect(
      '''
      SELECT id, title, rss_summary, author
      FROM articles
      WHERE is_bookmarked = 0
        AND published_at < ?
        AND (full_content_html IS NOT NULL OR full_content_status = ?)
      ''',
      variables: [
        Variable.withInt(cutoffEpoch),
        Variable.withInt(FullContentStatus.extracted.code),
      ],
    ).get();
    if (targets.isEmpty) return 0;

    return transaction(() async {
      final updated = await customUpdate(
        '''
        UPDATE articles
        SET full_content_html = NULL,
            full_content_status = ?
        WHERE is_bookmarked = 0
          AND published_at < ?
          AND (full_content_html IS NOT NULL OR full_content_status = ?)
        ''',
        variables: [
          Variable.withInt(FullContentStatus.summaryOnly.code),
          Variable.withInt(cutoffEpoch),
          Variable.withInt(FullContentStatus.extracted.code),
        ],
        updates: {articles},
      );

      for (final row in targets) {
        await _syncFtsRow(
          articleId: row.read<String>('id'),
          title: row.read<String>('title'),
          rssSummary: row.read<String>('rss_summary'),
          fullText: '',
          author: row.readNullable<String>('author') ?? '',
        );
      }

      return updated;
    });
  }

  ExamFeedArticle _mapRowToExamFeedArticle(QueryRow row) {
    final tagsRaw = row.read<String>('syllabus_tags_json');
    List<String> tags;
    try {
      tags = (jsonDecode(tagsRaw) as List<dynamic>)
          .map((e) => e.toString())
          .toList();
    } catch (_) {
      tags = const [];
    }

    final userTagsRaw = row.readNullable<String>('user_tags_json') ?? '[]';
    List<String> userTags;
    try {
      userTags = (jsonDecode(userTagsRaw) as List<dynamic>)
          .map((e) => e.toString())
          .toList();
    } catch (_) {
      userTags = const [];
    }

    final otherExamsRaw = row.readNullable<String>('other_exam_short_names');
    final otherExams = (otherExamsRaw == null || otherExamsRaw.isEmpty)
        ? const <String>[]
        : otherExamsRaw
            .split('|')
            .where((e) => e.trim().isNotEmpty)
            .toSet()
            .toList();

    return ExamFeedArticle(
      id: row.read<String>('id'),
      canonicalUrl: row.read<String>('canonical_url'),
      title: row.read<String>('title'),
      author: row.readNullable<String>('author'),
      rssSummary: row.read<String>('rss_summary'),
      fullContentHtml: row.readNullable<String>('full_content_html'),
      fullContentStatus: FullContentStatus.fromCode(
        row.read<int>('full_content_status'),
      ),
      imageUrl: row.readNullable<String>('image_url'),
      publishedAt: row.read<DateTime>('published_at'),
      readTimeMins: row.read<int>('read_time_mins'),
      isRead: row.read<bool>('is_read'),
      readAt: row.readNullable<DateTime>('read_at'),
      isBookmarked: row.read<bool>('is_bookmarked'),
      bookmarkedAt: row.readNullable<DateTime>('bookmarked_at'),
      readingProgress: row.read<double>('reading_progress'),
      ttsSegmentIndex: row.read<int>('tts_segment_index'),
      ttsTotalSegments: row.read<int>('tts_total_segments'),
      examId: row.read<String>('ctx_exam_id'),
      relevanceScore: row.read<int>('relevance_score'),
      syllabusTags: tags,
      userTags: userTags,
      isNoiseDemoted: row.read<bool>('is_noise_demoted'),
      sourceTitle: row.read<String>('source_title'),
      sourcePublisher: row.read<String>('source_publisher'),
      isOfficialGov: row.read<bool>('is_official_gov'),
      otherExamShortNames: otherExams,
    );
  }

  String _stripHtmlForFts(String input) {
    return input
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<Map<String, dynamic>> exportBackupSnapshot() async {
    final examRows = await select(exams).get();
    final sourceRows = await select(sources).get();
    final examSourceRows = await select(examSources).get();
    final articleRows = await select(articles).get();
    final articleSourceRows = await select(articleSources).get();
    final relevanceRows = await select(articleExamRelevance).get();

    return {
      'exams': examRows
          .map(
            (e) => {
              'id': e.id,
              'name': e.name,
              'shortName': e.shortName,
              'tagline': e.tagline,
              'accentColorHex': e.accentColorHex,
              'isSelected': e.isSelected,
              'sortOrder': e.sortOrder,
            },
          )
          .toList(),
      'sources': sourceRows
          .map(
            (s) => {
              'id': s.id,
              'title': s.title,
              'feedUrl': s.feedUrl,
              'siteUrl': s.siteUrl,
              'publisher': s.publisher,
              'category': s.category,
              'isOfficialGov': s.isOfficialGov,
              'isEnabled': s.isEnabled,
              'etag': s.etag,
              'lastModified': s.lastModified,
              'lastSyncedAtMs': s.lastSyncedAt?.millisecondsSinceEpoch,
              'lastError': s.lastError,
            },
          )
          .toList(),
      'examSources': examSourceRows
          .map(
            (es) => {
              'examId': es.examId,
              'sourceId': es.sourceId,
              'priorityWeight': es.priorityWeight,
              'defaultTagsJson': es.defaultTagsJson,
            },
          )
          .toList(),
      'articles': articleRows
          .map(
            (a) => {
              'id': a.id,
              'canonicalUrl': a.canonicalUrl,
              'contentHash': a.contentHash,
              'title': a.title,
              'author': a.author,
              'rssSummary': a.rssSummary,
              // Exclude extracted article HTML from backups so full text is not
              // exported/redistributed; restored items re-fetch on demand.
              'fullContentStatus':
                  a.fullContentStatus == FullContentStatus.paywalled.code
                      ? FullContentStatus.paywalled.code
                      : FullContentStatus.summaryOnly.code,
              'imageUrl': a.imageUrl,
              'publishedAtMs': a.publishedAt.millisecondsSinceEpoch,
              'readTimeMins': a.readTimeMins,
              'isRead': a.isRead,
              'readAtMs': a.readAt?.millisecondsSinceEpoch,
              'isBookmarked': a.isBookmarked,
              'bookmarkedAtMs': a.bookmarkedAt?.millisecondsSinceEpoch,
              'readingProgress': a.readingProgress,
              'ttsSegmentIndex': a.ttsSegmentIndex,
              'ttsTotalSegments': a.ttsTotalSegments,
              'userTagsJson': a.userTagsJson,
            },
          )
          .toList(),
      'articleSources': articleSourceRows
          .map(
            (asrc) => {
              'articleId': asrc.articleId,
              'sourceId': asrc.sourceId,
              'guid': asrc.guid,
              'fetchedAtMs': asrc.fetchedAt.millisecondsSinceEpoch,
            },
          )
          .toList(),
      'articleExamRelevance': relevanceRows
          .map(
            (r) => {
              'articleId': r.articleId,
              'examId': r.examId,
              'relevanceScore': r.relevanceScore,
              'syllabusTagsJson': r.syllabusTagsJson,
              'isNoiseDemoted': r.isNoiseDemoted,
            },
          )
          .toList(),
    };
  }

  Future<({int sourcesRestored, int articlesRestored})> importBackupSnapshot(
    Map<String, dynamic> snapshot, {
    bool replaceExisting = false,
  }) async {
    return transaction(() async {
      if (replaceExisting) {
        await customStatement('DELETE FROM articles_fts;');
        await delete(articleExamRelevance).go();
        await delete(articleSources).go();
        await delete(articles).go();
        await delete(examSources).go();
        await delete(sources).go();
      }

      final examIdSet = <String>{};
      final rawExams = snapshot['exams'] as List<dynamic>? ?? const [];
      for (final raw in rawExams) {
        if (raw is! Map) continue;
        final id = raw['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        examIdSet.add(id);
        await upsertExam(
          ExamsCompanion(
            id: Value(id),
            name: Value(raw['name']?.toString() ?? id),
            shortName: Value(raw['shortName']?.toString() ?? id),
            tagline: Value(raw['tagline']?.toString() ?? ''),
            accentColorHex: Value(
              (raw['accentColorHex'] as num?)?.toInt() ?? 0xFF3F51B5,
            ),
            isSelected: Value(raw['isSelected'] as bool? ?? false),
            sortOrder: Value((raw['sortOrder'] as num?)?.toInt() ?? 0),
          ),
        );
      }

      // Ensure local known exams exist if backup omitted any.
      for (final existing in await select(exams).get()) {
        examIdSet.add(existing.id);
      }

      final sourceIdMap = <String, String>{};
      final rawSources = snapshot['sources'] as List<dynamic>? ?? const [];
      var sourcesRestored = 0;
      for (final raw in rawSources) {
        if (raw is! Map) continue;
        final id = raw['id']?.toString() ?? '';
        final feedUrl = raw['feedUrl']?.toString() ?? '';
        if (id.isEmpty || feedUrl.isEmpty) continue;

        final byUrl = await (select(sources)
              ..where((s) => s.feedUrl.equals(feedUrl)))
            .getSingleOrNull();
        final resolvedId = byUrl?.id ?? id;
        sourceIdMap[id] = resolvedId;

        await into(sources).insertOnConflictUpdate(
          SourcesCompanion(
            id: Value(resolvedId),
            title: Value(raw['title']?.toString() ?? 'RSS Source'),
            feedUrl: Value(feedUrl),
            siteUrl: Value(raw['siteUrl']?.toString() ?? ''),
            publisher: Value(raw['publisher']?.toString() ?? ''),
            category: Value(raw['category']?.toString() ?? 'General'),
            isOfficialGov: Value(raw['isOfficialGov'] as bool? ?? false),
            isEnabled: Value(raw['isEnabled'] as bool? ?? true),
            etag: Value(raw['etag']?.toString()),
            lastModified: Value(raw['lastModified']?.toString()),
            lastSyncedAt: Value(
              raw['lastSyncedAtMs'] is num
                  ? DateTime.fromMillisecondsSinceEpoch(
                      (raw['lastSyncedAtMs'] as num).toInt(),
                    )
                  : null,
            ),
            lastError: Value(raw['lastError']?.toString()),
          ),
        );
        sourcesRestored++;
      }

      final rawExamSources =
          snapshot['examSources'] as List<dynamic>? ?? const [];
      for (final raw in rawExamSources) {
        if (raw is! Map) continue;
        final examId = raw['examId']?.toString() ?? '';
        final origSourceId = raw['sourceId']?.toString() ?? '';
        final resolvedSourceId = sourceIdMap[origSourceId] ?? origSourceId;
        if (!examIdSet.contains(examId) || resolvedSourceId.isEmpty) continue;
        await into(examSources).insertOnConflictUpdate(
          ExamSourcesCompanion(
            examId: Value(examId),
            sourceId: Value(resolvedSourceId),
            priorityWeight: Value(
              (raw['priorityWeight'] as num?)?.toInt() ?? 50,
            ),
            defaultTagsJson: Value(
              raw['defaultTagsJson']?.toString() ?? '[]',
            ),
          ),
        );
      }

      final articleIdMap = <String, String>{};
      final rawArticles = snapshot['articles'] as List<dynamic>? ?? const [];
      var articlesRestored = 0;
      for (final raw in rawArticles) {
        if (raw is! Map) continue;
        final id = raw['id']?.toString() ?? '';
        final canonicalUrl = raw['canonicalUrl']?.toString() ?? '';
        final title = raw['title']?.toString() ?? '';
        if (id.isEmpty || canonicalUrl.isEmpty || title.isEmpty) continue;

        final byUrl = await (select(articles)
              ..where((a) => a.canonicalUrl.equals(canonicalUrl)))
            .getSingleOrNull();
        final resolvedId = byUrl?.id ?? id;
        articleIdMap[id] = resolvedId;

        final incomingHtml = raw['fullContentHtml']?.toString();
        final mergedHtml =
            (byUrl?.fullContentHtml != null &&
                    byUrl!.fullContentHtml!.isNotEmpty)
                ? byUrl.fullContentHtml
                : (incomingHtml != null && incomingHtml.isNotEmpty
                    ? incomingHtml
                    : null);
        final incomingStatus = (raw['fullContentStatus'] as num?)?.toInt() ?? 0;
        var mergedStatus =
            (byUrl != null && byUrl.fullContentStatus == 1)
                ? 1
                : incomingStatus;
        if ((mergedHtml == null || mergedHtml.isEmpty) &&
            mergedStatus == FullContentStatus.extracted.code) {
          mergedStatus = FullContentStatus.summaryOnly.code;
        }
        final mergedIsRead =
            (byUrl?.isRead ?? false) || (raw['isRead'] as bool? ?? false);
        final mergedIsBookmarked = (byUrl?.isBookmarked ?? false) ||
            (raw['isBookmarked'] as bool? ?? false);
        final incomingProgress =
            (raw['readingProgress'] as num?)?.toDouble() ?? 0.0;
        final mergedProgress =
            byUrl != null && byUrl.readingProgress > incomingProgress
                ? byUrl.readingProgress
                : incomingProgress;
        final incomingSeg = (raw['ttsSegmentIndex'] as num?)?.toInt() ?? 0;
        final mergedSeg =
            byUrl != null && byUrl.ttsSegmentIndex > incomingSeg
                ? byUrl.ttsSegmentIndex
                : incomingSeg;
        final incomingTotalSeg =
            (raw['ttsTotalSegments'] as num?)?.toInt() ?? 0;
        final mergedTotalSeg =
            byUrl != null && byUrl.ttsTotalSegments > incomingTotalSeg
                ? byUrl.ttsTotalSegments
                : incomingTotalSeg;
        final rssSummary = raw['rssSummary']?.toString() ?? '';
        final author = raw['author']?.toString();
        final mergedUserTags = _mergeUserTagsJson(
          byUrl?.userTagsJson,
          raw['userTagsJson']?.toString(),
        );

        await into(articles).insertOnConflictUpdate(
          ArticlesCompanion(
            id: Value(resolvedId),
            canonicalUrl: Value(canonicalUrl),
            contentHash: Value(raw['contentHash']?.toString() ?? ''),
            title: Value(title),
            author: Value(author),
            rssSummary: Value(rssSummary),
            fullContentHtml: Value(mergedHtml),
            fullContentStatus: Value(mergedStatus),
            imageUrl: Value(raw['imageUrl']?.toString() ?? byUrl?.imageUrl),
            publishedAt: Value(
              DateTime.fromMillisecondsSinceEpoch(
                (raw['publishedAtMs'] as num?)?.toInt() ??
                    DateTime.now().millisecondsSinceEpoch,
              ),
            ),
            readTimeMins: Value((raw['readTimeMins'] as num?)?.toInt() ?? 1),
            isRead: Value(mergedIsRead),
            readAt: Value(
              raw['readAtMs'] is num
                  ? DateTime.fromMillisecondsSinceEpoch(
                      (raw['readAtMs'] as num).toInt(),
                    )
                  : byUrl?.readAt,
            ),
            isBookmarked: Value(mergedIsBookmarked),
            bookmarkedAt: Value(
              raw['bookmarkedAtMs'] is num
                  ? DateTime.fromMillisecondsSinceEpoch(
                      (raw['bookmarkedAtMs'] as num).toInt(),
                    )
                  : byUrl?.bookmarkedAt,
            ),
            readingProgress: Value(mergedProgress),
            ttsSegmentIndex: Value(mergedSeg),
            ttsTotalSegments: Value(mergedTotalSeg),
            userTagsJson: Value(mergedUserTags),
          ),
        );

        await _syncFtsRow(
          articleId: resolvedId,
          title: title,
          rssSummary: rssSummary,
          fullText: mergedHtml != null ? _stripHtmlForFts(mergedHtml) : '',
          author: author ?? '',
        );
        articlesRestored++;
      }

      final rawArticleSources =
          snapshot['articleSources'] as List<dynamic>? ?? const [];
      for (final raw in rawArticleSources) {
        if (raw is! Map) continue;
        final articleId =
            articleIdMap[raw['articleId']?.toString() ?? ''] ?? '';
        final sourceId = sourceIdMap[raw['sourceId']?.toString() ?? ''] ?? '';
        if (articleId.isEmpty || sourceId.isEmpty) continue;
        await into(articleSources).insertOnConflictUpdate(
          ArticleSourcesCompanion(
            articleId: Value(articleId),
            sourceId: Value(sourceId),
            guid: Value(raw['guid']?.toString()),
            fetchedAt: Value(
              DateTime.fromMillisecondsSinceEpoch(
                (raw['fetchedAtMs'] as num?)?.toInt() ??
                    DateTime.now().millisecondsSinceEpoch,
              ),
            ),
          ),
        );
      }

      final rawRelevance =
          snapshot['articleExamRelevance'] as List<dynamic>? ?? const [];
      for (final raw in rawRelevance) {
        if (raw is! Map) continue;
        final articleId =
            articleIdMap[raw['articleId']?.toString() ?? ''] ?? '';
        final examId = raw['examId']?.toString() ?? '';
        if (articleId.isEmpty || !examIdSet.contains(examId)) continue;
        await into(articleExamRelevance).insertOnConflictUpdate(
          ArticleExamRelevanceCompanion(
            articleId: Value(articleId),
            examId: Value(examId),
            relevanceScore: Value(
              (raw['relevanceScore'] as num?)?.toInt() ?? 50,
            ),
            syllabusTagsJson: Value(
              raw['syllabusTagsJson']?.toString() ?? '[]',
            ),
            isNoiseDemoted: Value(raw['isNoiseDemoted'] as bool? ?? false),
          ),
        );
      }

      return (
        sourcesRestored: sourcesRestored,
        articlesRestored: articlesRestored,
      );
    });
  }

  /// Removes [tag] (case-insensitive) from any article's userTagsJson list.
  Future<void> removeUserTagFromAllArticles(String tag) async {
    final target = tag.trim().toLowerCase();
    if (target.isEmpty) return;
    final rows = await (select(articles)
          ..where((a) => a.userTagsJson.like('%$tag%')))
        .get();
    await transaction(() async {
      for (final row in rows) {
        List<String> existing;
        try {
          existing = (jsonDecode(row.userTagsJson) as List<dynamic>)
              .map((e) => e.toString())
              .toList();
        } catch (_) {
          continue;
        }
        final filtered = existing
            .where((t) => t.trim().toLowerCase() != target)
            .toList(growable: false);
        if (filtered.length != existing.length) {
          await (update(articles)..where((a) => a.id.equals(row.id))).write(
            ArticlesCompanion(userTagsJson: Value(jsonEncode(filtered))),
          );
        }
      }
    });
  }

  String _mergeUserTagsJson(String? existingJson, String? incomingJson) {
    final merged = <String>[];
    final seen = <String>{};
    for (final raw in [existingJson, incomingJson]) {
      if (raw == null || raw.isEmpty) continue;
      try {
        for (final item in jsonDecode(raw) as List<dynamic>) {
          final cleaned = item.toString().trim();
          if (cleaned.isEmpty) continue;
          if (seen.add(cleaned.toLowerCase())) {
            merged.add(cleaned);
          }
        }
      } catch (_) {}
    }
    return jsonEncode(merged);
  }
}
