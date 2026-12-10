import 'dart:async';

import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/app/router/app_router.dart';
import 'package:feed_lens/app/router/overlay_back_button_dispatcher.dart';
import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:feed_lens/core/db/app_database.dart';
import 'package:feed_lens/core/network/dio_client.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/background_sync_service.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:feed_lens/features/bookmarks/bloc/bookmarks_cubit.dart';
import 'package:feed_lens/features/feed/bloc/feed_bloc.dart';
import 'package:feed_lens/features/search/bloc/search_cubit.dart';
import 'package:feed_lens/features/sources/bloc/sources_cubit.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:feed_lens/features/tts/presentation/tts_focus_overlay.dart';
import 'package:feed_lens/features/tts/presentation/tts_mini_player_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase();
  final dio = DioClient.create();
  final settings = SettingsService(prefs);
  final repository = FeedRepository(db: db, dio: dio);

  final appCubit = AppCubit(repository: repository, settings: settings);
  await appCubit.initialize();
  await BackgroundSyncService.initialize(
    enabled: settings.isBackgroundSyncEnabled,
  );

  runApp(
    FeedLensApp(
      repository: repository,
      appCubit: appCubit,
    ),
  );
}

class FeedLensApp extends StatefulWidget {
  const FeedLensApp({
    super.key,
    required this.repository,
    required this.appCubit,
  });

  final FeedRepository repository;
  final AppCubit appCubit;

  @override
  State<FeedLensApp> createState() => _FeedLensAppState();
}

class _FeedLensAppState extends State<FeedLensApp> with WidgetsBindingObserver {
  late final GoRouter _router;
  late final TtsCubit _ttsCubit;
  late final FeedBloc _feedBloc;
  late final FeedLensBackButtonDispatcher _backButtonDispatcher;
  late final AppLifecycleListener _lifecycleListener;
  StreamSubscription<AppState>? _appStateSub;
  bool _wasOnboardingCompleted = false;
  String? _lastActiveExamId;
  DateTime _lastAutoSyncAt = DateTime.fromMillisecondsSinceEpoch(0);
  final Map<String, DateTime> _lastExamSyncAt = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = AppRouter.create(widget.appCubit);
    _ttsCubit = TtsCubit(
      repository: widget.repository,
      initialVoiceName: widget.appCubit.ttsVoiceName,
      initialVoiceLocale: widget.appCubit.ttsVoiceLocale,
      onVoiceChanged: (voice) {
        widget.appCubit.saveTtsVoice(name: voice.name, locale: voice.locale);
      },
    );
    _feedBloc = FeedBloc(
      repository: widget.repository,
      initialTriageMode: widget.appCubit.initialTriageMode,
      onTriageModeChanged: widget.appCubit.setTriageMode,
    );
    final initialState = widget.appCubit.state;
    _wasOnboardingCompleted = initialState.onboardingCompleted;
    _lastActiveExamId = initialState.activeExamId;

    if (initialState.activeExamId != null) {
      _feedBloc.add(FeedExamChanged(initialState.activeExamId!));
      if (initialState.onboardingCompleted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Future<void>.delayed(const Duration(milliseconds: 1200), () {
            if (mounted && widget.appCubit.state.onboardingCompleted) {
              _triggerAutoSyncIfDue(force: true);
            }
          });
        });
      }
    }

    _appStateSub = widget.appCubit.stream.listen((appState) {
      if (!appState.onboardingCompleted || appState.activeExamId == null) {
        _wasOnboardingCompleted = appState.onboardingCompleted;
        return;
      }

      if (!_wasOnboardingCompleted) {
        _wasOnboardingCompleted = true;
        _lastActiveExamId = appState.activeExamId;
        _feedBloc.add(FeedExamChanged(appState.activeExamId!));
        _triggerAutoSyncIfDue(force: true);
        return;
      }

      if (appState.activeExamId != _lastActiveExamId) {
        _lastActiveExamId = appState.activeExamId;
        _feedBloc.add(FeedExamChanged(appState.activeExamId!));
        _triggerExamSyncIfDue(appState.activeExamId!);
      }
    });

    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (widget.appCubit.state.onboardingCompleted) {
          _triggerAutoSyncIfDue();
        }
      },
    );
    _backButtonDispatcher = FeedLensBackButtonDispatcher(
      ttsCubit: _ttsCubit,
      router: _router,
    );
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    widget.appCubit.syncReaderThemeWithSystemBrightness(brightness);
  }

  void _triggerAutoSyncIfDue({bool force = false}) {
    final now = DateTime.now();
    if (!force && now.difference(_lastAutoSyncAt) < const Duration(minutes: 15)) {
      return;
    }
    _lastAutoSyncAt = now;
    _feedBloc.add(
      const FeedRefreshRequested(syncAllSelected: true, silent: true),
    );
  }

  void _triggerExamSyncIfDue(String examId) {
    final now = DateTime.now();
    final prev = _lastExamSyncAt[examId];
    if (prev != null && now.difference(prev) < const Duration(minutes: 2)) {
      return;
    }
    _lastExamSyncAt[examId] = now;
    _feedBloc.add(
      const FeedRefreshRequested(syncAllSelected: false, silent: true),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _appStateSub?.cancel();
    _lifecycleListener.dispose();
    _feedBloc.close();
    _ttsCubit.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<FeedRepository>.value(
      value: widget.repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AppCubit>.value(value: widget.appCubit),
          BlocProvider<FeedBloc>.value(value: _feedBloc),
          BlocProvider<SearchCubit>(
            create: (_) => SearchCubit(
              repository: widget.repository,
              settings: widget.appCubit.settings,
            ),
          ),
          BlocProvider<BookmarksCubit>(
            create: (_) => BookmarksCubit(
              repository: widget.repository,
              settings: widget.appCubit.settings,
            ),
          ),
          BlocProvider<SourcesCubit>(
            create: (_) => SourcesCubit(repository: widget.repository),
          ),
          BlocProvider<TtsCubit>.value(value: _ttsCubit),
        ],
        child: BlocBuilder<AppCubit, AppState>(
          buildWhen: (prev, curr) =>
              prev.activeExamId != curr.activeExamId ||
              prev.themeMode != curr.themeMode ||
              prev.onboardingCompleted != curr.onboardingCompleted,
          builder: (context, appState) {
            final accent = AppTheme.accentForExam(appState.activeExamId);
            return MaterialApp.router(
              title: 'FeedLens',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme(accent),
              darkTheme: AppTheme.darkTheme(accent),
              themeMode: switch (appState.themeMode) {
                AppThemeMode.system => ThemeMode.system,
                AppThemeMode.light => ThemeMode.light,
                AppThemeMode.dark => ThemeMode.dark,
              },
              routeInformationProvider: _router.routeInformationProvider,
              routeInformationParser: _router.routeInformationParser,
              routerDelegate: _router.routerDelegate,
              backButtonDispatcher: _backButtonDispatcher,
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
                            child: TtsFocusOverlay(
                              onOpenArticle: (articleId, examId) {
                                _router.push(
                                  '/article/$articleId?examId=$examId',
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
