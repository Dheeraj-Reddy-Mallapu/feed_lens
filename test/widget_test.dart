import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/core/db/app_database.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/network/dio_client.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:feed_lens/features/feed/bloc/feed_bloc.dart';
import 'package:feed_lens/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockFeedRepository extends Mock implements FeedRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(FeedReadFilter.all);
  });

  group('FeedBloc', () {
    late _MockFeedRepository repo;

    setUp(() {
      repo = _MockFeedRepository();
      when(
        () => repo.watchExamFeed(
          examId: any(named: 'examId'),
          readFilter: any(named: 'readFilter'),
          unreadOnly: any(named: 'unreadOnly'),
          hideNoise: any(named: 'hideNoise'),
          syllabusTag: any(named: 'syllabusTag'),
          sourceId: any(named: 'sourceId'),
          sortByRelevance: any(named: 'sortByRelevance'),
          publishedOnDate: any(named: 'publishedOnDate'),
        ),
      ).thenAnswer(
        (_) => Stream.value([
          ExamFeedArticle(
            id: 'a1',
            canonicalUrl: 'https://example.com/1',
            title: 'RBI MPC Policy Decision',
            rssSummary: 'Summary text',
            publishedAt: DateTime(2026, 12, 2),
            readTimeMins: 3,
            isRead: false,
            isBookmarked: false,
            readingProgress: 0,
            fullContentStatus: FullContentStatus.summaryOnly,
            examId: 'bank_exams',
            relevanceScore: 90,
            syllabusTags: const ['Economy & RBI'],
            isNoiseDemoted: false,
            sourceTitle: 'RBI Releases',
            sourcePublisher: 'RBI',
            isOfficialGov: true,
            otherExamShortNames: const ['UPSC'],
          ),
        ]),
      );
      when(() => repo.watchDailyBriefStats(any())).thenAnswer(
        (_) => Stream.value(
          const DailyBriefStats(
            totalToday: 1,
            readToday: 0,
            highYieldUnread: 1,
            estimatedMinutesLeft: 3,
          ),
        ),
      );
      when(() => repo.syncFeeds(examIds: any(named: 'examIds'))).thenAnswer(
        (_) async => const SyncSummary(
          sourcesSynced: 3,
          sourcesFailed: 0,
          articlesProcessed: 12,
        ),
      );
      when(() => repo.watchSources()).thenAnswer(
        (_) => const Stream.empty(),
      );
    });

    blocTest<FeedBloc, FeedState>(
      'loads articles for selected exam and toggles triage mode',
      build: () => FeedBloc(repository: repo),
      act: (bloc) async {
        bloc.add(const FeedExamChanged('bank_exams'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const FeedTriageModeToggled());
      },
      expect: () => [
        isA<FeedState>()
            .having((s) => s.examId, 'examId', 'bank_exams')
            .having((s) => s.isLoading, 'isLoading', true),
        isA<FeedState>()
            .having((s) => s.articles.length, 'articles.length', 1)
            .having((s) => s.availableTags, 'tags', ['Economy & RBI'])
            .having((s) => s.isLoading, 'isLoading', false),
        isA<FeedState>().having((s) => s.stats.totalToday, 'totalToday', 1),
        isA<FeedState>().having((s) => s.isTriageMode, 'isTriageMode', true),
      ],
    );

    blocTest<FeedBloc, FeedState>(
      'silent refresh syncs without emitting snackbar syncMessage',
      build: () => FeedBloc(repository: repo),
      act: (bloc) async {
        bloc.add(const FeedExamChanged('bank_exams'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(
          const FeedRefreshRequested(syncAllSelected: true, silent: true),
        );
      },
      expect: () => [
        isA<FeedState>().having((s) => s.examId, 'examId', 'bank_exams'),
        isA<FeedState>().having((s) => s.articles.length, 'articles.length', 1),
        isA<FeedState>().having((s) => s.stats.totalToday, 'totalToday', 1),
        isA<FeedState>().having((s) => s.isSyncing, 'isSyncing', true),
        isA<FeedState>()
            .having((s) => s.isSyncing, 'isSyncing', false)
            .having((s) => s.syncMessage, 'syncMessage', isNull),
      ],
    );
  });

  group('FeedLensApp Onboarding Smoke Test', () {
    testWidgets('shows onboarding exam picker and selects multiple exams',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      late AppDatabase db;
      late AppCubit appCubit;
      late FeedRepository repo;

      await tester.runAsync(() async {
        final prefs = await SharedPreferences.getInstance();
        db = AppDatabase(NativeDatabase.memory());
        final settings = SettingsService(prefs);
        repo = FeedRepository(db: db, dio: DioClient.create());
        appCubit = AppCubit(repository: repo, settings: settings);
        await appCubit.initialize();
      });

      await tester.pumpWidget(
        FeedLensApp(repository: repo, appCubit: appCubit),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('Choose how you want to read'),
        findsOneWidget,
      );
      expect(find.text('Exam Focus'), findsOneWidget);
      expect(find.text('Casual News'), findsOneWidget);
      expect(find.text('UPSC CSE'), findsOneWidget);
      expect(find.text('Banking & RBI'), findsOneWidget);
      expect(find.text('SSC Exams'), findsOneWidget);

      await tester.ensureVisible(find.text('Banking & RBI'));
      await tester.pump();
      await tester.tap(find.text('Banking & RBI'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Start Exam Focus (2 selected)'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Casual News'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Informed Citizen Pack'), findsOneWidget);
      expect(find.text('Start Casual Reading'), findsOneWidget);

      // Unmount widget tree before closing streams and DB
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.runAsync(() async {
        await appCubit.close();
        await db.close();
      });
    });

    testWidgets('completing onboarding activates feed subscription immediately',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = _MockFeedRepository();
      final exams = [
        const ExamModel(
          id: 'upsc_cse',
          name: 'UPSC CSE',
          shortName: 'UPSC',
          tagline: 'Prelims & Mains',
          accentColorHex: 0xFF3F51B5,
          isSelected: false,
          sortOrder: 0,
        ),
      ];

      var currentExams = [
        ExamModel(
          id: exams.first.id,
          name: exams.first.name,
          shortName: exams.first.shortName,
          tagline: exams.first.tagline,
          accentColorHex: exams.first.accentColorHex,
          isSelected: false,
          sortOrder: 0,
        ),
      ];

      final prefs = await SharedPreferences.getInstance();
      final appCubit = AppCubit(
        repository: repo,
        settings: SettingsService(prefs),
      );
      when(() => repo.seedStarterPackIfNeeded()).thenAnswer((_) async {});
      when(() => repo.watchAllExams())
          .thenAnswer((_) => Stream.value(currentExams));
      when(() => repo.saveSelectedExams(any())).thenAnswer((_) async {
        currentExams = [
          ExamModel(
            id: exams.first.id,
            name: exams.first.name,
            shortName: exams.first.shortName,
            tagline: exams.first.tagline,
            accentColorHex: exams.first.accentColorHex,
            isSelected: true,
            sortOrder: 0,
          ),
        ];
      });
      when(
        () => repo.watchExamFeed(
          examId: any(named: 'examId'),
          readFilter: any(named: 'readFilter'),
          unreadOnly: any(named: 'unreadOnly'),
          hideNoise: any(named: 'hideNoise'),
          syllabusTag: any(named: 'syllabusTag'),
          sourceId: any(named: 'sourceId'),
          sortByRelevance: any(named: 'sortByRelevance'),
          publishedOnDate: any(named: 'publishedOnDate'),
        ),
      ).thenAnswer(
        (_) => Stream.value([
          ExamFeedArticle(
            id: 'art_onboard_1',
            canonicalUrl: 'https://example.com/onboard-1',
            title: 'Post-Onboarding Article Ready',
            rssSummary: 'Summary ready right after onboarding.',
            publishedAt: DateTime(2026, 12, 10, 9, 0),
            readTimeMins: 2,
            isRead: false,
            isBookmarked: false,
            readingProgress: 0,
            fullContentStatus: FullContentStatus.summaryOnly,
            examId: 'upsc_cse',
            relevanceScore: 95,
            syllabusTags: const ['Polity & Law'],
            isNoiseDemoted: false,
            sourceTitle: 'The Hindu',
            sourcePublisher: 'The Hindu',
            isOfficialGov: false,
            otherExamShortNames: const [],
          ),
        ]),
      );
      when(() => repo.watchDailyBriefStats(any())).thenAnswer(
        (_) => Stream.value(
          const DailyBriefStats(
            totalToday: 1,
            readToday: 0,
            highYieldUnread: 1,
            estimatedMinutesLeft: 2,
          ),
        ),
      );
      when(() => repo.watchSources()).thenAnswer((_) => Stream.value(const []));
      when(() => repo.syncFeeds(examIds: any(named: 'examIds'))).thenAnswer(
        (_) async => const SyncSummary(
          sourcesSynced: 1,
          sourcesFailed: 0,
          articlesProcessed: 1,
        ),
      );

      await appCubit.initialize();

      await tester.pumpWidget(
        FeedLensApp(repository: repo, appCubit: appCubit),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Choose how you want to read'), findsOneWidget);
      await appCubit.completeOnboarding({'upsc_cse'});
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Post-Onboarding Article Ready'), findsOneWidget);

      await appCubit.setThemeMode(AppThemeMode.dark);
      expect(
        appCubit.state.readerPreferences.surfaceTheme,
        ReaderSurfaceTheme.dark,
      );
      await appCubit.setThemeMode(AppThemeMode.light);
      expect(
        appCubit.state.readerPreferences.surfaceTheme,
        ReaderSurfaceTheme.light,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.runAsync(() async {
        await appCubit.close();
      });
    });
  });
}
