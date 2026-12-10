import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:feed_lens/core/db/app_database.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/network/dio_client.dart';
import 'package:feed_lens/core/network/readability_extractor.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/backup_service.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:feed_lens/features/bookmarks/bloc/bookmarks_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.upsertExam(
      ExamsCompanion.insert(
        id: 'upsc_cse',
        name: 'UPSC CSE',
        shortName: 'UPSC',
        accentColorHex: 0xFF3F51B5,
        isSelected: const Value(true),
        sortOrder: const Value(0),
      ),
    );
    await db.upsertExam(
      ExamsCompanion.insert(
        id: 'bank_exams',
        name: 'Banking & RBI',
        shortName: 'Bank',
        accentColorHex: 0xFF00796B,
        isSelected: const Value(true),
        sortOrder: const Value(1),
      ),
    );
    await db.upsertSourceWithExams(
      source: SourcesCompanion.insert(
        id: 'the_hindu_editorial',
        title: 'The Hindu — Editorial',
        feedUrl: 'https://www.thehindu.com/opinion/editorial/feeder/default.rss',
      ),
      examLinks: [
        ExamSourcesCompanion.insert(
          examId: 'upsc_cse',
          sourceId: 'the_hindu_editorial',
        ),
        ExamSourcesCompanion.insert(
          examId: 'bank_exams',
          sourceId: 'the_hindu_editorial',
        ),
      ],
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('deduplicates cross-exam articles and syncs read state globally', () async {
    await db.upsertArticleFromFeed(
      candidateId: 'art_1',
      canonicalUrl: 'https://www.thehindu.com/opinion/editorial/rbi-cbdc',
      contentHash: 'hash_1',
      title: 'Digital Rupee and Monetary Transmission',
      author: 'Editorial Desk',
      rssSummary: 'RBI evaluates CBDC wholesale and retail pilots.',
      fullContentHtml: '<p>RBI Digital Rupee full analysis.</p>',
      fullContentStatus: FullContentStatus.extracted,
      imageUrl: null,
      publishedAt: DateTime(2026, 12, 2, 8, 0),
      readTimeMins: 4,
      sourceId: 'the_hindu_editorial',
      guid: 'guid_1',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_1',
          examId: 'upsc_cse',
          relevanceScore: const Value(92),
          syllabusTagsJson: Value(jsonEncode(['Economy & RBI'])),
        ),
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_1',
          examId: 'bank_exams',
          relevanceScore: const Value(95),
          syllabusTagsJson: Value(jsonEncode(['Banking & Fintech'])),
        ),
      ],
    );

    final upscBefore = await db.watchArticlesForExam(examId: 'upsc_cse').first;
    final bankBefore = await db.watchArticlesForExam(examId: 'bank_exams').first;
    expect(upscBefore, hasLength(1));
    expect(bankBefore, hasLength(1));
    expect(upscBefore.single.isRead, isFalse);
    expect(bankBefore.single.isRead, isFalse);
    expect(upscBefore.single.otherExamShortNames, contains('Bank'));

    // Mark read from UPSC view
    await db.setArticleRead(articleId: 'art_1', isRead: true);

    final upscAfter = await db.watchArticlesForExam(examId: 'upsc_cse').first;
    final bankAfter = await db.watchArticlesForExam(examId: 'bank_exams').first;
    expect(upscAfter.single.isRead, isTrue);
    expect(bankAfter.single.isRead, isTrue);

    // Unread counts should drop to 0 in both exams
    final exams = await db.watchAllExamsWithUnreadCounts().first;
    expect(exams.every((e) => e.unreadCount == 0), isTrue);
  });

  test('FTS5 search finds articles by full content text', () async {
    await db.upsertArticleFromFeed(
      candidateId: 'art_fts',
      canonicalUrl: 'https://pib.gov.in/rel/1',
      contentHash: 'hash_fts',
      title: 'Cabinet Decision Update',
      author: null,
      rssSummary: 'Summary of cabinet meeting.',
      fullContentHtml: '<p>Cabinet approves Semicon India incentive framework.</p>',
      fullContentStatus: FullContentStatus.extracted,
      imageUrl: null,
      publishedAt: DateTime(2026, 12, 2, 10, 0),
      readTimeMins: 2,
      sourceId: 'the_hindu_editorial',
      guid: 'guid_fts',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_fts',
          examId: 'upsc_cse',
        ),
      ],
    );

    final hits = await db.searchArticles(query: 'Semicon');
    expect(hits, hasLength(1));
    expect(hits.single.id, 'art_fts');

    // Verify watchSearchArticles reactively emits bookmark & read changes.
    final stream = db.watchSearchArticles(query: 'Semicon');
    final initial = await stream.first;
    expect(initial.single.isBookmarked, isFalse);
    expect(initial.single.isRead, isFalse);

    final updates = <List<ExamFeedArticle>>[];
    final sub = stream.listen(updates.add);
    await db.setArticleBookmark(articleId: 'art_fts', isBookmarked: true);
    await db.setArticleRead(articleId: 'art_fts', isRead: true);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();

    expect(updates.last.single.isBookmarked, isTrue);
    expect(updates.last.single.isRead, isTrue);
  });

  test('persists TTS segment progress across article reads', () async {
    await db.upsertArticleFromFeed(
      candidateId: 'art_tts',
      canonicalUrl: 'https://rbi.org.in/rel/1',
      contentHash: 'hash_tts',
      title: 'RBI Press Release',
      author: null,
      rssSummary: 'Summary.',
      fullContentHtml: '<p>One. Two. Three.</p>',
      fullContentStatus: FullContentStatus.extracted,
      imageUrl: null,
      publishedAt: DateTime(2026, 12, 3, 9, 0),
      readTimeMins: 1,
      sourceId: 'the_hindu_editorial',
      guid: 'guid_tts',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_tts',
          examId: 'upsc_cse',
        ),
      ],
    );

    await db.updateTtsProgress(
      articleId: 'art_tts',
      segmentIndex: 2,
      totalSegments: 4,
    );

    final loaded = await db
        .watchArticleById(articleId: 'art_tts', examId: 'upsc_cse')
        .first;
    expect(loaded, isNotNull);
    expect(loaded!.ttsSegmentIndex, 2);
    expect(loaded.ttsTotalSegments, 4);
  });

  test('filters articles strictly by local calendar day when publishedOnDate is set',
      () async {
    await db.upsertArticleFromFeed(
      candidateId: 'art_day1',
      canonicalUrl: 'https://example.com/day1',
      contentHash: 'h1',
      title: 'Day 1 Brief',
      author: null,
      rssSummary: 'S1',
      fullContentHtml: null,
      fullContentStatus: FullContentStatus.summaryOnly,
      imageUrl: null,
      publishedAt: DateTime(2026, 12, 6, 22, 0),
      readTimeMins: 2,
      sourceId: 'the_hindu_editorial',
      guid: 'g1',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_day1',
          examId: 'upsc_cse',
        ),
      ],
    );
    await db.upsertArticleFromFeed(
      candidateId: 'art_day2',
      canonicalUrl: 'https://example.com/day2',
      contentHash: 'h2',
      title: 'Day 2 Brief',
      author: null,
      rssSummary: 'S2',
      fullContentHtml: null,
      fullContentStatus: FullContentStatus.summaryOnly,
      imageUrl: null,
      publishedAt: DateTime(2026, 12, 7, 9, 0),
      readTimeMins: 2,
      sourceId: 'the_hindu_editorial',
      guid: 'g2',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_day2',
          examId: 'upsc_cse',
        ),
      ],
    );

    final day2Only = await db
        .watchArticlesForExam(
          examId: 'upsc_cse',
          publishedOnDate: DateTime(2026, 12, 7),
        )
        .first;
    expect(day2Only.map((e) => e.id).toList(), ['art_day2']);
  });

  test('BackupService exports and restores full articles, history, and settings in single file',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefsA = await SharedPreferences.getInstance();
    final settingsA = SettingsService(prefsA);
    await settingsA.setOnboardingCompleted(true);
    await settingsA.setDarkMode(true);
    await settingsA.setPreferredAiApp('perplexity');
    await settingsA.addSearchQuery('monetary policy');
    await settingsA.setActiveExamId('upsc_cse');

    await db.upsertArticleFromFeed(
      candidateId: 'art_bak',
      canonicalUrl: 'https://example.com/bak',
      contentHash: 'hash_bak',
      title: 'Backup Roundtrip Article',
      author: 'Editorial',
      rssSummary: 'Full backup summary.',
      fullContentHtml: '<p>Full extracted HTML content for offline backup.</p>',
      fullContentStatus: FullContentStatus.extracted,
      imageUrl: null,
      publishedAt: DateTime(2026, 12, 7, 10, 0),
      readTimeMins: 3,
      sourceId: 'the_hindu_editorial',
      guid: 'guid_bak',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_bak',
          examId: 'upsc_cse',
        ),
      ],
    );
    await db.setArticleBookmark(articleId: 'art_bak', isBookmarked: true);
    await db.updateTtsProgress(
      articleId: 'art_bak',
      segmentIndex: 1,
      totalSegments: 2,
    );

    final repoA = FeedRepository(db: db, dio: DioClient.create());
    final backupBytes = await BackupService.buildFullBackupBytes(
      repository: repoA,
      settings: settingsA,
    );

    // Ensure full extracted HTML is excluded from the backup payload itself.
    final decodedPayload = BackupService.decodeBackupPayload(backupBytes);
    final exportedArticles =
        (decodedPayload['database'] as Map)['articles'] as List<dynamic>;
    final exportedArticle =
        Map<String, dynamic>.from(exportedArticles.single as Map);
    expect(exportedArticle.containsKey('fullContentHtml'), isFalse);
    expect(
      exportedArticle['fullContentStatus'],
      FullContentStatus.summaryOnly.code,
    );

    // Restore into a completely fresh DB + empty preferences.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dbB = AppDatabase(NativeDatabase.memory());
    addTearDown(dbB.close);
    SharedPreferences.setMockInitialValues({});
    final prefsB = await SharedPreferences.getInstance();
    final settingsB = SettingsService(prefsB);
    final countingExtractor = _CountingReadabilityExtractor();
    final repoB = FeedRepository(
      db: dbB,
      dio: DioClient.create(),
      extractor: countingExtractor,
    );

    final summary = await BackupService.restoreFromBackupBytes(
      bytes: backupBytes,
      repository: repoB,
      settings: settingsB,
      replaceExisting: true,
    );

    expect(summary.articlesRestored, 1);
    expect(settingsB.isDarkMode, isTrue);
    expect(settingsB.preferredAiApp, 'perplexity');
    expect(settingsB.getSearchHistory(), ['monetary policy']);

    final restored = await dbB
        .watchArticleById(articleId: 'art_bak', examId: 'upsc_cse')
        .first;
    expect(restored, isNotNull);
    expect(restored!.title, 'Backup Roundtrip Article');
    expect(restored.isBookmarked, isTrue);
    expect(restored.ttsSegmentIndex, 1);
    expect(restored.fullContentHtml, isNull);
    expect(restored.fullContentStatus, FullContentStatus.summaryOnly);

    // Restored articles automatically trigger on-demand extraction when opened.
    await repoB.ensureFullContentLoaded(restored);
    expect(countingExtractor.calls, 1);

    // FTS5 index is rebuilt automatically from headline/summary after restore.
    final hits = await dbB.searchArticles(query: 'backup summary');
    expect(hits.map((e) => e.id), ['art_bak']);
  });

  test(
      'pruneOldCachedHtml clears old non-bookmarked HTML cache without deleting searchable articles',
      () async {
    final now = DateTime.now();
    await db.upsertArticleFromFeed(
      candidateId: 'art_old_unbookmarked',
      canonicalUrl: 'https://example.com/old-1',
      contentHash: 'oh1',
      title: 'Old Monetary Policy Brief',
      author: 'Desk',
      rssSummary: 'Important inflation review.',
      fullContentHtml: '<p>Old cached HTML body.</p>',
      fullContentStatus: FullContentStatus.extracted,
      imageUrl: null,
      publishedAt: now.subtract(const Duration(days: 45)),
      readTimeMins: 3,
      sourceId: 'the_hindu_editorial',
      guid: 'og1',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_old_unbookmarked',
          examId: 'upsc_cse',
        ),
      ],
    );
    await db.setArticleRead(articleId: 'art_old_unbookmarked', isRead: true);

    await db.upsertArticleFromFeed(
      candidateId: 'art_old_bookmarked',
      canonicalUrl: 'https://example.com/old-2',
      contentHash: 'oh2',
      title: 'Saved Fiscal Consolidation Brief',
      author: 'Desk',
      rssSummary: 'Saved for mains revision.',
      fullContentHtml: '<p>Bookmarked HTML body stays offline.</p>',
      fullContentStatus: FullContentStatus.extracted,
      imageUrl: null,
      publishedAt: now.subtract(const Duration(days: 45)),
      readTimeMins: 4,
      sourceId: 'the_hindu_editorial',
      guid: 'og2',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_old_bookmarked',
          examId: 'upsc_cse',
        ),
      ],
    );
    await db.setArticleBookmark(articleId: 'art_old_bookmarked', isBookmarked: true);

    await db.upsertArticleFromFeed(
      candidateId: 'art_recent',
      canonicalUrl: 'https://example.com/recent-1',
      contentHash: 'rh1',
      title: 'Recent Summit Coverage',
      author: 'Desk',
      rssSummary: 'Today summary.',
      fullContentHtml: '<p>Fresh HTML body stays cached.</p>',
      fullContentStatus: FullContentStatus.extracted,
      imageUrl: null,
      publishedAt: now.subtract(const Duration(days: 2)),
      readTimeMins: 2,
      sourceId: 'the_hindu_editorial',
      guid: 'rg1',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_recent',
          examId: 'upsc_cse',
        ),
      ],
    );

    final prunedCount = await db.pruneOldCachedHtml(olderThanDays: 30);
    expect(prunedCount, 1);

    final oldUnbookmarked = await db
        .watchArticleById(articleId: 'art_old_unbookmarked', examId: 'upsc_cse')
        .first;
    expect(oldUnbookmarked, isNotNull);
    expect(oldUnbookmarked!.fullContentHtml, isNull);
    expect(oldUnbookmarked.fullContentStatus, FullContentStatus.summaryOnly);
    expect(oldUnbookmarked.isRead, isTrue);

    // Article remains searchable forever by title and summary.
    final searchHits = await db.searchArticles(query: 'inflation review');
    expect(searchHits.map((e) => e.id), ['art_old_unbookmarked']);

    final oldBookmarked = await db
        .watchArticleById(articleId: 'art_old_bookmarked', examId: 'upsc_cse')
        .first;
    expect(
      oldBookmarked!.fullContentHtml,
      '<p>Bookmarked HTML body stays offline.</p>',
    );
    expect(oldBookmarked.fullContentStatus, FullContentStatus.extracted);

    final recent = await db
        .watchArticleById(articleId: 'art_recent', examId: 'upsc_cse')
        .first;
    expect(recent!.fullContentHtml, '<p>Fresh HTML body stays cached.</p>');
    expect(recent.fullContentStatus, FullContentStatus.extracted);
  });

  test(
      'batchUpsertArticlesFromFeed projects light list rows and hydrates cached HTML without network',
      () async {
    final now = DateTime(2026, 12, 8, 9, 0);
    final inserted = await db.batchUpsertArticlesFromFeed([
      FeedArticleUpsertItem(
        candidateId: 'art_batch_1',
        canonicalUrl: 'https://example.com/batch-1',
        contentHash: 'batch_hash_1',
        title: 'Batch Cached Article',
        author: 'Desk',
        rssSummary: 'Concise summary.',
        fullContentHtml: '<p>Full cached body paragraph.</p>',
        fullContentStatus: FullContentStatus.extracted,
        imageUrl: 'https://example.com/img.jpg',
        publishedAt: now,
        readTimeMins: 2,
        sourceId: 'the_hindu_editorial',
        guid: 'g_batch_1',
        examRelevances: [
          ArticleExamRelevanceCompanion.insert(
            articleId: 'art_batch_1',
            examId: 'upsc_cse',
          ),
        ],
      ),
      FeedArticleUpsertItem(
        candidateId: 'art_batch_dup',
        canonicalUrl: 'https://example.com/batch-1',
        contentHash: 'batch_hash_1',
        title: 'Batch Cached Article Duplicate',
        author: 'Desk',
        rssSummary: 'Concise summary.',
        fullContentHtml: null,
        fullContentStatus: FullContentStatus.summaryOnly,
        imageUrl: null,
        publishedAt: now,
        readTimeMins: 2,
        sourceId: 'the_hindu_editorial',
        guid: 'g_batch_dup',
        examRelevances: [
          ArticleExamRelevanceCompanion.insert(
            articleId: 'art_batch_dup',
            examId: 'upsc_cse',
          ),
        ],
      ),
    ]);
    expect(inserted, 2);

    final listProjection =
        await db.watchArticlesForExam(examId: 'upsc_cse').first;
    expect(listProjection.length, 1);
    expect(listProjection.single.id, 'art_batch_1');
    expect(listProjection.single.fullContentStatus, FullContentStatus.extracted);
    expect(listProjection.single.fullContentHtml, isNull);

    final extractor = _CountingReadabilityExtractor();
    final repo = FeedRepository(
      db: db,
      dio: DioClient.create(),
      extractor: extractor,
    );

    final hydrated = await repo.ensureFullContentLoaded(listProjection.single);
    expect(extractor.calls, 0);
    expect(hydrated.status, FullContentStatus.extracted);
    expect(hydrated.html, '<p>Full cached body paragraph.</p>');
  });

  test(
      'watchArticlesForExam excludes disabled sources and unlinked exam sources immediately',
      () async {
    await db.upsertArticleFromFeed(
      candidateId: 'art_src_filter',
      canonicalUrl: 'https://example.com/src-filter',
      contentHash: 'srcf1',
      title: 'Filtered By Source Link',
      author: null,
      rssSummary: 'Summary.',
      fullContentHtml: null,
      fullContentStatus: FullContentStatus.summaryOnly,
      imageUrl: null,
      publishedAt: DateTime(2026, 12, 10, 9, 0),
      readTimeMins: 2,
      sourceId: 'the_hindu_editorial',
      guid: 'g_srcf1',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_src_filter',
          examId: 'upsc_cse',
        ),
      ],
    );

    expect(
      await db.watchArticlesForExam(examId: 'upsc_cse').first,
      hasLength(1),
    );

    await db.setSourceEnabled('the_hindu_editorial', false);
    expect(
      await db.watchArticlesForExam(examId: 'upsc_cse').first,
      isEmpty,
    );

    await db.setSourceEnabled('the_hindu_editorial', true);
    expect(
      await db.watchArticlesForExam(examId: 'upsc_cse').first,
      hasLength(1),
    );

    await db.setSourceExamLink(
      sourceId: 'the_hindu_editorial',
      examId: 'upsc_cse',
      linked: false,
    );
    expect(
      await db.watchArticlesForExam(examId: 'upsc_cse').first,
      isEmpty,
    );
  });

  test('BookmarksCubit creates custom tags, assigns to saved articles, and filters by tag',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    final repo = FeedRepository(db: db, dio: DioClient.create());

    await db.upsertArticleFromFeed(
      candidateId: 'art_tag_1',
      canonicalUrl: 'https://example.com/tag-1',
      contentHash: 'th1',
      title: 'RBI Liquidity Framework',
      author: null,
      rssSummary: 'Monetary policy summary.',
      fullContentHtml: null,
      fullContentStatus: FullContentStatus.summaryOnly,
      imageUrl: null,
      publishedAt: DateTime(2026, 12, 10, 10, 0),
      readTimeMins: 2,
      sourceId: 'the_hindu_editorial',
      guid: 'gt1',
      examRelevances: [
        ArticleExamRelevanceCompanion.insert(
          articleId: 'art_tag_1',
          examId: 'upsc_cse',
          syllabusTagsJson: Value(jsonEncode(['Monetary Policy'])),
        ),
      ],
    );
    await db.setArticleBookmark(articleId: 'art_tag_1', isBookmarked: true);

    final cubit = BookmarksCubit(repository: repo, settings: settings);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    await cubit.assignUserTags('art_tag_1', ['Budget 2026', 'Mains Quotes']);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(cubit.state.customTags, ['Budget 2026', 'Mains Quotes']);
    expect(cubit.state.articles.single.userTags, ['Budget 2026', 'Mains Quotes']);

    cubit.setTagFilter('Budget 2026');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(cubit.state.articles, hasLength(1));

    cubit.setTagFilter('Monetary Policy');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(cubit.state.articles, hasLength(1));

    await cubit.deleteCustomTag('Budget 2026');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(cubit.state.customTags, ['Mains Quotes']);

    await cubit.close();
  });
}

class _CountingReadabilityExtractor extends ReadabilityExtractor {
  _CountingReadabilityExtractor() : super(DioClient.create());

  int calls = 0;

  @override
  Future<ExtractedArticleResult> extract(String url) async {
    calls++;
    return const ExtractedArticleResult(
      status: FullContentStatus.failed,
      readTimeMins: 1,
    );
  }
}
