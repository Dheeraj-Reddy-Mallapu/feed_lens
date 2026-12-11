import 'package:feed_lens/app/router/overlay_back_button_dispatcher.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/ask_ai_service.dart';
import 'package:feed_lens/core/services/background_sync_service.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:feed_lens/features/feed/presentation/widgets/triage_deck_view.dart';
import 'package:feed_lens/features/search/bloc/search_cubit.dart';
import 'package:feed_lens/features/sources/presentation/contact_us_page.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:feed_lens/features/tts/presentation/tts_focus_overlay.dart';
import 'package:feed_lens/features/tts/presentation/tts_mini_player_bar.dart';
import 'package:feed_lens/features/tts/services/tts_engine.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockRepo extends Mock implements FeedRepository {}

class _FakeEngine implements TtsEngine {
  @override
  Future<void> dispose() async {}

  @override
  Future<void> init({
    required VoidCallback onComplete,
    required TtsProgressCallback onProgress,
    required ValueChanged<String> onError,
  }) async {}

  @override
  Future<List<TtsVoiceOption>> getEnglishVoices() async => const [
        TtsVoiceOption(
          name: 'en-in-x-enc-network',
          locale: 'en-IN',
          label: 'India · Voice 1 (HD Online)',
          regionLabel: 'India',
          isHighQuality: true,
        ),
      ];

  @override
  Future<void> setVoice(TtsVoiceOption voice) async {}

  @override
  Future<void> setSpeechRate(double engineRate) async {}

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  final sampleArticle = ExamFeedArticle(
    id: 'art_1',
    canonicalUrl: 'https://example.com/1',
    title: 'Monetary Policy Committee Holds Repo Rate',
    rssSummary: 'RBI keeps repo rate unchanged at 6.5%.',
    fullContentHtml:
        '<p>First line of analysis. Second line on inflation. Third line outlook.</p>',
    publishedAt: DateTime(2026, 12, 3),
    readTimeMins: 3,
    isRead: false,
    isBookmarked: false,
    readingProgress: 0,
    fullContentStatus: FullContentStatus.extracted,
    examId: 'bank_exams',
    relevanceScore: 94,
    syllabusTags: const ['Economy & RBI', 'Banking & Fintech', 'Monetary Policy'],
    isNoiseDemoted: false,
    sourceTitle: 'RBI Releases',
    sourcePublisher: 'RBI',
    isOfficialGov: true,
    otherExamShortNames: const ['UPSC'],
  );

  testWidgets('TtsFocusOverlay renders active line without BoxDecoration errors',
      (tester) async {
    final repo = _MockRepo();
    when(
      () => repo.saveTtsProgress(
        articleId: any(named: 'articleId'),
        segmentIndex: any(named: 'segmentIndex'),
        totalSegments: any(named: 'totalSegments'),
      ),
    ).thenAnswer((_) async {});

    final cubit = TtsCubit(repository: repo, engine: _FakeEngine());
    await cubit.playArticle(sampleArticle);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<TtsCubit>.value(
          value: cubit,
          child: TtsFocusOverlay(
            onOpenArticle: (_, _) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('1.0x'), findsOneWidget);
    expect(find.text('Line 1 / 4'), findsOneWidget);
    expect(find.text('First line of analysis.'), findsOneWidget);

    // Tapping a different line jumps playback to it
    await tester.tap(find.text('First line of analysis.'));
    await tester.pumpAndSettle();
    expect(find.text('Line 2 / 4'), findsOneWidget);

    await cubit.close();
  });

  testWidgets('TriageDeckView separates Save from Mark Read and disables right swipe',
      (tester) async {
    var listened = false;
    var markedRead = false;
    var bookmarked = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TriageDeckView(
            unreadArticles: [sampleArticle],
            accentColor: const Color(0xFF00796B),
            onOpenArticle: (_) {},
            onListen: (_) => listened = true,
            onMarkRead: (_) => markedRead = true,
            onToggleBookmark: (_) => bookmarked = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Listen'), findsOneWidget);
    expect(find.text('Mark Read'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(find.text('Read Now'), findsNothing);
    expect(find.text('Economy & RBI'), findsOneWidget);

    // Save button is left of Listen, Mark Read is right of Listen
    final saveX = tester.getCenter(find.text('Save')).dx;
    final listenX = tester.getCenter(find.text('Listen')).dx;
    final readX = tester.getCenter(find.text('Mark Read')).dx;
    expect(saveX, lessThan(listenX));
    expect(listenX, lessThan(readX));

    // Save only bookmarks; does NOT mark read
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(bookmarked, isTrue);
    expect(markedRead, isFalse);

    await tester.tap(find.text('Listen'));
    await tester.pump();
    expect(listened, isTrue);

    await tester.tap(find.text('Mark Read'));
    await tester.pump();
    expect(markedRead, isTrue);
  });

  testWidgets('TtsFocusOverlay works inside MaterialApp.router builder',
      (tester) async {
    final repo = _MockRepo();
    when(
      () => repo.saveTtsProgress(
        articleId: any(named: 'articleId'),
        segmentIndex: any(named: 'segmentIndex'),
        totalSegments: any(named: 'totalSegments'),
      ),
    ).thenAnswer((_) async {});

    final cubit = TtsCubit(repository: repo, engine: _FakeEngine());
    late final GoRouter router;
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) {
            final isOverlayOpen = context.select<TtsCubit, bool>(
              (c) => c.state.isOverlayOpen,
            );
            return PopScope(
              canPop: !isOverlayOpen,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && context.read<TtsCubit>().state.isOverlayOpen) {
                  context.read<TtsCubit>().minimizeOverlay();
                }
              },
              child: Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => cubit.playArticle(sampleArticle),
                    child: const Text('Play'),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
    final backDispatcher = FeedLensBackButtonDispatcher(
      ttsCubit: cubit,
      router: router,
    );

    await tester.pumpWidget(
      BlocProvider<TtsCubit>.value(
        value: cubit,
        child: MaterialApp.router(
          routeInformationProvider: router.routeInformationProvider,
          routeInformationParser: router.routeInformationParser,
          routerDelegate: router.routerDelegate,
          backButtonDispatcher: backDispatcher,
          builder: (context, child) {
            return Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (_) => Stack(
                    children: [
                      child ?? const SizedBox.shrink(),
                      const Align(
                        alignment: Alignment.bottomCenter,
                        child: TtsMiniPlayerBar(),
                      ),
                      Positioned.fill(
                        child: TtsFocusOverlay(onOpenArticle: (_, _) {}),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('1.0x'), findsOneWidget);

    // System back via WidgetsBinding.handlePopRoute minimizes overlay instead of popping/quitting
    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handled, isTrue);
    expect(cubit.state.isOverlayOpen, isFalse);
    expect(find.textContaining('Tap for Focus Mode'), findsOneWidget);

    // Re-open overlay cleanly
    await tester.tap(find.textContaining('Tap for Focus Mode'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('1.0x'), findsOneWidget);

    await cubit.close();
    router.dispose();
  });

  test('SettingsService persists triage mode and background sync preferences',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);

    expect(settings.isTriageMode, isFalse);
    expect(settings.isBackgroundSyncEnabled, isTrue);
    expect(settings.preferredAiApp, 'chatgpt');

    await settings.setTriageMode(true);
    await settings.setBackgroundSyncEnabled(false);
    await settings.setPreferredAiApp('perplexity');
    await settings.setTtsVoice(name: 'en-in-x-enc', locale: 'en-IN');

    expect(settings.isTriageMode, isTrue);
    expect(settings.isBackgroundSyncEnabled, isFalse);
    expect(settings.preferredAiApp, 'perplexity');
    expect(settings.ttsVoiceName, 'en-in-x-enc');
  });

  test('AskAiService builds clean exam prompt with title, source, date and link',
      () {
    final prompt = AskAiService.buildPrompt(
      article: sampleArticle,
      examId: 'bank_exams',
      examName: 'Banking & RBI',
      preset: AskAiPreset.quiz10,
    );

    expect(prompt, contains('Banking & RBI'));
    expect(prompt, contains('Monetary Policy Committee Holds Repo Rate'));
    expect(prompt, contains('RBI Releases'));
    expect(prompt, contains('https://example.com/1'));
    expect(prompt, contains('5-option IBPS/SBI/RBI'));
    expect(prompt, isNot(contains('Second line on inflation')));
  });

  testWidgets('TtsFocusOverlay Sync to active scrolls back from far off-screen',
      (tester) async {
    final repo = _MockRepo();
    when(
      () => repo.saveTtsProgress(
        articleId: any(named: 'articleId'),
        segmentIndex: any(named: 'segmentIndex'),
        totalSegments: any(named: 'totalSegments'),
      ),
    ).thenAnswer((_) async {});

    final paragraphs = List.generate(
      24,
      (i) => '<p>Paragraph number ${i + 1} discussing policy details clearly.</p>',
    ).join();
    final longArticle = ExamFeedArticle(
      id: 'art_long',
      canonicalUrl: 'https://example.com/long',
      title: 'Long Monetary Policy Analysis',
      rssSummary: 'Summary.',
      fullContentHtml: paragraphs,
      publishedAt: DateTime(2026, 12, 3),
      readTimeMins: 5,
      isRead: false,
      isBookmarked: false,
      readingProgress: 0,
      fullContentStatus: FullContentStatus.extracted,
      examId: 'bank_exams',
      relevanceScore: 92,
      syllabusTags: const ['Economy & RBI'],
      isNoiseDemoted: false,
      sourceTitle: 'RBI Releases',
      sourcePublisher: 'RBI',
      isOfficialGov: true,
      otherExamShortNames: const [],
    );

    final cubit = TtsCubit(repository: repo, engine: _FakeEngine());
    await cubit.playArticle(longArticle);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<TtsCubit>.value(
          value: cubit,
          child: TtsFocusOverlay(onOpenArticle: (_, _) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Drag far down so line 0 (active line) scrolls off-screen and unmounts.
    final listFinder = find.byType(ListView);
    for (var i = 0; i < 6; i++) {
      await tester.drag(listFinder, const Offset(0, -500));
      await tester.pump(const Duration(milliseconds: 80));
    }
    await tester.pump();
    expect(find.text('Sync to active'), findsOneWidget);
    final listItem0 = find.descendant(
      of: listFinder,
      matching: find.text('Long Monetary Policy Analysis'),
    );
    expect(listItem0, findsNothing);

    await tester.tap(find.text('Sync to active'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(listItem0, findsOneWidget);

    await cubit.close();
  });

  test('SettingsService and SearchCubit persist search query history cleanly',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    final repo = _MockRepo();

    final searchCubit = SearchCubit(repository: repo, settings: settings);
    // Simulate typing without pressing keyboard Done and then opening articles.
    searchCubit.search('RBI repo');
    await searchCubit.saveQueryToHistory();
    searchCubit.search('ISRO launch');
    await searchCubit.saveQueryToHistory();
    searchCubit.search('rbi repo');
    await searchCubit.saveQueryToHistory();

    expect(searchCubit.state.history, ['rbi repo', 'ISRO launch']);
    expect(settings.getSearchHistory(), ['rbi repo', 'ISRO launch']);

    await searchCubit.removeHistoryItem('ISRO launch');
    expect(searchCubit.state.history, ['rbi repo']);

    await searchCubit.clearHistory();
    expect(searchCubit.state.history, isEmpty);

    await searchCubit.close();
  });

  test('BackgroundSyncService restricts notifications to 6 AM - 10 PM and omits source prefixes',
      () {
    expect(
      BackgroundSyncService.isWithinNotificationWindow(DateTime(2026, 12, 8, 5, 59)),
      isFalse,
    );
    expect(
      BackgroundSyncService.isWithinNotificationWindow(DateTime(2026, 12, 8, 6, 0)),
      isTrue,
    );
    expect(
      BackgroundSyncService.isWithinNotificationWindow(DateTime(2026, 12, 8, 21, 59)),
      isTrue,
    );
    expect(
      BackgroundSyncService.isWithinNotificationWindow(DateTime(2026, 12, 8, 22, 0)),
      isFalse,
    );
    expect(
      BackgroundSyncService.isWithinNotificationWindow(DateTime(2026, 12, 8, 1, 30)),
      isFalse,
    );

    final single = BackgroundSyncService.formatNotificationContent(
      articles: [sampleArticle],
      examLabel: 'Bank',
    );
    expect(single.title, sampleArticle.title);
    expect(single.title, isNot(contains(sampleArticle.sourceTitle)));
    expect(single.body, sampleArticle.rssSummary);

    final secondArticle = ExamFeedArticle(
      id: 'art_2',
      canonicalUrl: 'https://example.com/2',
      title: 'ISRO Launches Navigation Satellite',
      rssSummary: 'Summary two.',
      publishedAt: DateTime(2026, 12, 3),
      readTimeMins: 2,
      isRead: false,
      isBookmarked: false,
      readingProgress: 0,
      fullContentStatus: FullContentStatus.summaryOnly,
      examId: 'bank_exams',
      relevanceScore: 80,
      syllabusTags: const ['Sci-Tech'],
      isNoiseDemoted: false,
      sourceTitle: 'The Hindu National',
      sourcePublisher: 'The Hindu',
      isOfficialGov: false,
      otherExamShortNames: const [],
    );

    final multi = BackgroundSyncService.formatNotificationContent(
      articles: [sampleArticle, secondArticle],
      examLabel: 'Bank',
    );
    expect(multi.body, sampleArticle.title);
    expect(multi.body, isNot(contains('RBI Releases')));
    expect(multi.inboxLines, [
      '• Monetary Policy Committee Holds Repo Rate',
      '• ISRO Launches Navigation Satellite',
    ]);
  });

  testWidgets('ContactUsPage displays developer contact email, website and attribution',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ContactUsPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contact Us'), findsWidgets);
    expect(find.text('dheerajreddy.tech@gmail.com'), findsOneWidget);
    expect(find.text('Dheeraj Reddy Mallapu (Dheeru)'), findsOneWidget);
    expect(
      find.text('https://dheeraj-reddy-mallapu.github.io/feed_lens/'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('News & Source Attribution'),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('News & Source Attribution'), findsOneWidget);
  });
}
