import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/background_sync_service.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppState extends Equatable {
  const AppState({
    this.isInitialized = false,
    this.onboardingCompleted = false,
    this.allExams = const [],
    this.activeExamId,
    this.isDarkMode = false,
    this.backgroundSyncEnabled = true,
    this.preferredAiApp = 'chatgpt',
    this.readerPreferences = const ReaderPreferences(),
  });

  final bool isInitialized;
  final bool onboardingCompleted;
  final List<ExamModel> allExams;
  final String? activeExamId;
  final bool isDarkMode;
  final bool backgroundSyncEnabled;
  final String preferredAiApp;
  final ReaderPreferences readerPreferences;

  List<ExamModel> get selectedExams =>
      allExams.where((e) => e.isSelected).toList();

  List<ExamModel> get examOnlyList =>
      allExams.where((e) => e.id != 'citizen_india').toList();

  ExamModel? get activeExam {
    if (activeExamId == null) return selectedExams.firstOrNull;
    return selectedExams.where((e) => e.id == activeExamId).firstOrNull ??
        selectedExams.firstOrNull;
  }

  bool get isCasualMode => activeExam?.id == 'citizen_india';

  AppState copyWith({
    bool? isInitialized,
    bool? onboardingCompleted,
    List<ExamModel>? allExams,
    String? activeExamId,
    bool? isDarkMode,
    bool? backgroundSyncEnabled,
    String? preferredAiApp,
    ReaderPreferences? readerPreferences,
  }) {
    return AppState(
      isInitialized: isInitialized ?? this.isInitialized,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      allExams: allExams ?? this.allExams,
      activeExamId: activeExamId ?? this.activeExamId,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      backgroundSyncEnabled:
          backgroundSyncEnabled ?? this.backgroundSyncEnabled,
      preferredAiApp: preferredAiApp ?? this.preferredAiApp,
      readerPreferences: readerPreferences ?? this.readerPreferences,
    );
  }

  @override
  List<Object?> get props => [
        isInitialized,
        onboardingCompleted,
        allExams,
        activeExamId,
        isDarkMode,
        backgroundSyncEnabled,
        preferredAiApp,
        readerPreferences,
      ];
}

class AppCubit extends Cubit<AppState> {
  AppCubit({
    required this._repository,
    required this._settings,
  }) : super(const AppState());

  final FeedRepository _repository;
  final SettingsService _settings;
  StreamSubscription<List<ExamModel>>? _examsSub;

  SettingsService get settings => _settings;
  bool get initialTriageMode => _settings.isTriageMode;
  String? get ttsVoiceName => _settings.ttsVoiceName;
  String? get ttsVoiceLocale => _settings.ttsVoiceLocale;

  Future<void> setTriageMode(bool enabled) => _settings.setTriageMode(enabled);

  Future<void> saveTtsVoice({
    required String name,
    required String locale,
  }) =>
      _settings.setTtsVoice(name: name, locale: locale);

  Future<void> setPreferredAiApp(String appId) async {
    await _settings.setPreferredAiApp(appId);
    emit(state.copyWith(preferredAiApp: appId));
  }

  Future<void> initialize() async {
    await _repository.seedStarterPackIfNeeded();

    final initialExams = await _repository.watchAllExams().first;
    final selected = initialExams.where((e) => e.isSelected).toList();
    final savedActiveId = _settings.activeExamId;
    final resolvedActive = selected.any((e) => e.id == savedActiveId)
        ? savedActiveId
        : selected.firstOrNull?.id;

    emit(
      state.copyWith(
        isInitialized: true,
        onboardingCompleted:
            _settings.isOnboardingCompleted && selected.isNotEmpty,
        allExams: initialExams,
        activeExamId: resolvedActive,
        isDarkMode: _settings.isDarkMode,
        backgroundSyncEnabled: _settings.isBackgroundSyncEnabled,
        preferredAiApp: _settings.preferredAiApp,
        readerPreferences: _settings.getReaderPreferences(),
      ),
    );

    _examsSub?.cancel();
    _examsSub = _repository.watchAllExams().listen((exams) {
      final selectedNow = exams.where((e) => e.isSelected).toList();
      final nextActive = selectedNow.any((e) => e.id == state.activeExamId)
          ? state.activeExamId
          : selectedNow.firstOrNull?.id;

      emit(
        state.copyWith(
          allExams: exams,
          activeExamId: nextActive,
        ),
      );
    });
  }

  Future<void> completeOnboarding(Set<String> examIds) async {
    if (examIds.isEmpty) return;
    await _repository.saveSelectedExams(examIds);
    await _settings.setSavedExamFocusIds(examIds);
    await _settings.setOnboardingCompleted(true);
    final firstId = state.allExams
        .where((e) => examIds.contains(e.id))
        .firstOrNull
        ?.id ??
        examIds.first;
    await _settings.setActiveExamId(firstId);

    emit(
      state.copyWith(
        onboardingCompleted: true,
        activeExamId: firstId,
      ),
    );

    // Kick off initial sync and enable periodic background updates
    unawaited(_repository.syncFeeds(examIds: examIds.toList()));
    unawaited(BackgroundSyncService.setEnabled(state.backgroundSyncEnabled));
  }

  Future<void> updateSelectedExams(Set<String> examIds) async {
    if (examIds.isEmpty) return;
    await _repository.saveSelectedExams(examIds);
    await _settings.setSavedExamFocusIds(examIds);
    if (!examIds.contains(state.activeExamId)) {
      final nextId = examIds.first;
      await _settings.setActiveExamId(nextId);
      emit(state.copyWith(activeExamId: nextId));
    }
  }

  Future<void> switchReadingMode({required bool examFocus}) async {
    if (!examFocus) {
      await _repository.saveSelectedExams({'citizen_india'});
      await _settings.setActiveExamId('citizen_india');
      emit(state.copyWith(activeExamId: 'citizen_india'));
      return;
    }

    final validExamIds = state.examOnlyList.map((e) => e.id).toSet();
    final saved = _settings
        .getSavedExamFocusIds()
        .where(validExamIds.contains)
        .toSet();
    final target = saved.isNotEmpty ? saved : {'upsc_cse'};
    await _repository.saveSelectedExams(target);
    final firstId = state.examOnlyList
            .where((e) => target.contains(e.id))
            .firstOrNull
            ?.id ??
        target.first;
    await _settings.setActiveExamId(firstId);
    emit(state.copyWith(activeExamId: firstId));
  }

  Future<void> reloadFromStorage() async {
    final exams = await _repository.watchAllExams().first;
    final selected = exams.where((e) => e.isSelected).toList();
    final savedActiveId = _settings.activeExamId;
    final resolvedActive = selected.any((e) => e.id == savedActiveId)
        ? savedActiveId
        : selected.firstOrNull?.id;

    emit(
      state.copyWith(
        isInitialized: true,
        onboardingCompleted:
            _settings.isOnboardingCompleted && selected.isNotEmpty,
        allExams: exams,
        activeExamId: resolvedActive,
        isDarkMode: _settings.isDarkMode,
        backgroundSyncEnabled: _settings.isBackgroundSyncEnabled,
        preferredAiApp: _settings.preferredAiApp,
        readerPreferences: _settings.getReaderPreferences(),
      ),
    );
    await BackgroundSyncService.setEnabled(_settings.isBackgroundSyncEnabled);
  }

  Future<void> switchExam(String examId) async {
    if (examId == state.activeExamId) return;
    await _settings.setActiveExamId(examId);
    emit(state.copyWith(activeExamId: examId));
  }

  Future<void> toggleDarkMode() async {
    final next = !state.isDarkMode;
    await _settings.setDarkMode(next);
    emit(state.copyWith(isDarkMode: next));
  }

  Future<void> toggleBackgroundSync() async {
    final next = !state.backgroundSyncEnabled;
    await _settings.setBackgroundSyncEnabled(next);
    emit(state.copyWith(backgroundSyncEnabled: next));
    await BackgroundSyncService.setEnabled(next);
  }

  Future<void> updateReaderPreferences(ReaderPreferences prefs) async {
    await _settings.saveReaderPreferences(prefs);
    emit(state.copyWith(readerPreferences: prefs));
  }

  @override
  Future<void> close() async {
    await _examsSub?.cancel();
    return super.close();
  }
}
