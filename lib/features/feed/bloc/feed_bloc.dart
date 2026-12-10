import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

class FeedExamChanged extends FeedEvent {
  const FeedExamChanged(this.examId);
  final String examId;

  @override
  List<Object?> get props => [examId];
}

class FeedRefreshRequested extends FeedEvent {
  const FeedRefreshRequested({
    this.syncAllSelected = false,
    this.silent = false,
  });
  final bool syncAllSelected;
  final bool silent;

  @override
  List<Object?> get props => [syncAllSelected, silent];
}

class FeedFilterChanged extends FeedEvent {
  const FeedFilterChanged({
    this.readFilter,
    this.unreadOnly,
    this.hideNoise,
    this.sortByRelevance,
    this.syllabusTag,
    this.clearSyllabusTag = false,
    this.sourceId,
    this.clearSourceId = false,
    this.selectedDate,
    this.clearSelectedDate = false,
  });

  final FeedReadFilter? readFilter;
  final bool? unreadOnly;
  final bool? hideNoise;
  final bool? sortByRelevance;
  final String? syllabusTag;
  final bool clearSyllabusTag;
  final String? sourceId;
  final bool clearSourceId;
  final DateTime? selectedDate;
  final bool clearSelectedDate;

  @override
  List<Object?> get props => [
        readFilter,
        unreadOnly,
        hideNoise,
        sortByRelevance,
        syllabusTag,
        clearSyllabusTag,
        sourceId,
        clearSourceId,
        selectedDate,
        clearSelectedDate,
      ];
}

class FeedTriageModeToggled extends FeedEvent {
  const FeedTriageModeToggled();
}

class FeedArticleReadSet extends FeedEvent {
  const FeedArticleReadSet({required this.articleId, required this.isRead});
  final String articleId;
  final bool isRead;

  @override
  List<Object?> get props => [articleId, isRead];
}

class FeedArticleBookmarkSet extends FeedEvent {
  const FeedArticleBookmarkSet({
    required this.articleId,
    required this.isBookmarked,
  });
  final String articleId;
  final bool isBookmarked;

  @override
  List<Object?> get props => [articleId, isBookmarked];
}

class FeedMarkAllReadRequested extends FeedEvent {
  const FeedMarkAllReadRequested();
}

class _FeedArticlesUpdated extends FeedEvent {
  const _FeedArticlesUpdated(this.articles);
  final List<ExamFeedArticle> articles;

  @override
  List<Object?> get props => [articles];
}

class _FeedStatsUpdated extends FeedEvent {
  const _FeedStatsUpdated(this.stats);
  final DailyBriefStats stats;

  @override
  List<Object?> get props => [stats];
}

class _FeedSourcesUpdated extends FeedEvent {
  const _FeedSourcesUpdated(this.sources);
  final List<SourceWithExamLinks> sources;

  @override
  List<Object?> get props => [sources];
}

class FeedState extends Equatable {
  const FeedState({
    this.examId,
    this.articles = const [],
    this.availableTags = const [],
    this.availableSources = const [],
    this.stats = const DailyBriefStats(
      totalToday: 0,
      readToday: 0,
      highYieldUnread: 0,
      estimatedMinutesLeft: 0,
    ),
    this.readFilter = FeedReadFilter.all,
    this.hideNoise = false,
    this.sortByRelevance = false,
    this.selectedSyllabusTag,
    this.selectedSourceId,
    this.selectedDate,
    this.isTriageMode = false,
    this.isLoading = true,
    this.isSyncing = false,
    this.syncMessage,
  });

  final String? examId;
  final List<ExamFeedArticle> articles;
  final List<String> availableTags;
  final List<SourceWithExamLinks> availableSources;
  final DailyBriefStats stats;
  final FeedReadFilter readFilter;
  final bool hideNoise;
  final bool sortByRelevance;
  final String? selectedSyllabusTag;
  final String? selectedSourceId;
  final DateTime? selectedDate;
  final bool isTriageMode;
  final bool isLoading;
  final bool isSyncing;
  final String? syncMessage;

  bool get unreadOnly => readFilter == FeedReadFilter.unread;

  List<ExamFeedArticle> get unreadArticles =>
      articles.where((a) => !a.isRead).toList();

  FeedState copyWith({
    String? examId,
    List<ExamFeedArticle>? articles,
    List<String>? availableTags,
    List<SourceWithExamLinks>? availableSources,
    DailyBriefStats? stats,
    FeedReadFilter? readFilter,
    bool? hideNoise,
    bool? sortByRelevance,
    String? selectedSyllabusTag,
    bool clearSyllabusTag = false,
    String? selectedSourceId,
    bool clearSourceId = false,
    DateTime? selectedDate,
    bool clearSelectedDate = false,
    bool? isTriageMode,
    bool? isLoading,
    bool? isSyncing,
    String? syncMessage,
    bool clearSyncMessage = false,
  }) {
    return FeedState(
      examId: examId ?? this.examId,
      articles: articles ?? this.articles,
      availableTags: availableTags ?? this.availableTags,
      availableSources: availableSources ?? this.availableSources,
      stats: stats ?? this.stats,
      readFilter: readFilter ?? this.readFilter,
      hideNoise: hideNoise ?? this.hideNoise,
      sortByRelevance: sortByRelevance ?? this.sortByRelevance,
      selectedSyllabusTag: clearSyllabusTag
          ? null
          : (selectedSyllabusTag ?? this.selectedSyllabusTag),
      selectedSourceId: clearSourceId
          ? null
          : (selectedSourceId ?? this.selectedSourceId),
      selectedDate: clearSelectedDate
          ? null
          : (selectedDate ?? this.selectedDate),
      isTriageMode: isTriageMode ?? this.isTriageMode,
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      syncMessage:
          clearSyncMessage ? null : (syncMessage ?? this.syncMessage),
    );
  }

  @override
  List<Object?> get props => [
        examId,
        articles,
        availableTags,
        availableSources,
        stats,
        readFilter,
        hideNoise,
        sortByRelevance,
        selectedSyllabusTag,
        selectedSourceId,
        selectedDate,
        isTriageMode,
        isLoading,
        isSyncing,
        syncMessage,
      ];
}

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  FeedBloc({
    required this._repository,
    bool initialTriageMode = false,
    this.onTriageModeChanged,
  }) : super(FeedState(isTriageMode: initialTriageMode)) {
    on<FeedExamChanged>(_onExamChanged);
    on<FeedRefreshRequested>(_onRefreshRequested);
    on<FeedFilterChanged>(_onFilterChanged);
    on<FeedTriageModeToggled>(_onTriageModeToggled);
    on<FeedArticleReadSet>(_onArticleReadSet);
    on<FeedArticleBookmarkSet>(_onArticleBookmarkSet);
    on<FeedMarkAllReadRequested>(_onMarkAllReadRequested);
    on<_FeedArticlesUpdated>(_onArticlesUpdated);
    on<_FeedStatsUpdated>(_onStatsUpdated);
    on<_FeedSourcesUpdated>(_onSourcesUpdated);
  }

  final FeedRepository _repository;
  final ValueChanged<bool>? onTriageModeChanged;
  StreamSubscription<List<ExamFeedArticle>>? _articlesSub;
  StreamSubscription<DailyBriefStats>? _statsSub;
  StreamSubscription<List<SourceWithExamLinks>>? _sourcesSub;
  final Set<String> _knownTags = {};

  void _subscribeForExam(String examId) {
    _articlesSub?.cancel();
    _articlesSub = _repository
        .watchExamFeed(
          examId: examId,
          readFilter: state.readFilter,
          hideNoise: state.hideNoise,
          syllabusTag: state.selectedSyllabusTag,
          sourceId: state.selectedSourceId,
          sortByRelevance: state.sortByRelevance,
          publishedOnDate: state.selectedDate,
        )
        .listen((items) => add(_FeedArticlesUpdated(items)));

    _statsSub?.cancel();
    _statsSub = _repository
        .watchDailyBriefStats(examId)
        .listen((stats) => add(_FeedStatsUpdated(stats)));

    _sourcesSub?.cancel();
    _sourcesSub = _repository.watchSources().listen((allSources) {
      final scoped = allSources
          .where((s) => s.isEnabled && s.examIds.contains(examId))
          .toList()
        ..sort((a, b) => a.title.compareTo(b.title));
      add(_FeedSourcesUpdated(scoped));
    });
  }

  Future<void> _onExamChanged(
    FeedExamChanged event,
    Emitter<FeedState> emit,
  ) async {
    if (state.examId == event.examId && _articlesSub != null) return;
    _knownTags.clear();
    emit(
      state.copyWith(
        examId: event.examId,
        isLoading: true,
        clearSyllabusTag: true,
        clearSourceId: true,
        clearSyncMessage: true,
      ),
    );
    _subscribeForExam(event.examId);
  }

  Future<void> _onRefreshRequested(
    FeedRefreshRequested event,
    Emitter<FeedState> emit,
  ) async {
    final examId = state.examId;
    if (examId == null && !event.syncAllSelected) return;

    emit(state.copyWith(isSyncing: true, clearSyncMessage: true));
    final summary = await _repository.syncFeeds(
      examIds: event.syncAllSelected || examId == null ? const [] : [examId],
    );
    if (event.silent) {
      emit(state.copyWith(isSyncing: false));
      return;
    }
    final msg = summary.sourcesFailed == 0
        ? 'Updated ${summary.sourcesSynced} sources (${summary.articlesProcessed} articles)'
        : 'Updated ${summary.sourcesSynced} sources (${summary.sourcesFailed} unreachable)';
    emit(state.copyWith(isSyncing: false, syncMessage: msg));
  }

  Future<void> _onFilterChanged(
    FeedFilterChanged event,
    Emitter<FeedState> emit,
  ) async {
    final nextReadFilter = event.readFilter ??
        (event.unreadOnly != null
            ? (event.unreadOnly! ? FeedReadFilter.unread : FeedReadFilter.all)
            : state.readFilter);
    emit(
      state.copyWith(
        readFilter: nextReadFilter,
        hideNoise: event.hideNoise ?? state.hideNoise,
        sortByRelevance: event.sortByRelevance ?? state.sortByRelevance,
        selectedSyllabusTag: event.syllabusTag,
        clearSyllabusTag: event.clearSyllabusTag,
        selectedSourceId: event.sourceId,
        clearSourceId: event.clearSourceId,
        selectedDate: event.selectedDate != null
            ? DateTime(
                event.selectedDate!.year,
                event.selectedDate!.month,
                event.selectedDate!.day,
              )
            : state.selectedDate,
        clearSelectedDate: event.clearSelectedDate,
      ),
    );
    if (state.examId != null) {
      _subscribeForExam(state.examId!);
    }
  }

  void _onTriageModeToggled(
    FeedTriageModeToggled event,
    Emitter<FeedState> emit,
  ) {
    final next = !state.isTriageMode;
    onTriageModeChanged?.call(next);
    emit(state.copyWith(isTriageMode: next));
  }

  Future<void> _onArticleReadSet(
    FeedArticleReadSet event,
    Emitter<FeedState> emit,
  ) async {
    await _repository.markRead(event.articleId, isRead: event.isRead);
  }

  Future<void> _onArticleBookmarkSet(
    FeedArticleBookmarkSet event,
    Emitter<FeedState> emit,
  ) async {
    await _repository.toggleBookmark(
      event.articleId,
      isBookmarked: event.isBookmarked,
    );
  }

  Future<void> _onMarkAllReadRequested(
    FeedMarkAllReadRequested event,
    Emitter<FeedState> emit,
  ) async {
    final examId = state.examId;
    if (examId == null) return;
    await _repository.markAllReadForExam(examId);
  }

  void _onArticlesUpdated(
    _FeedArticlesUpdated event,
    Emitter<FeedState> emit,
  ) {
    for (final article in event.articles) {
      _knownTags.addAll(article.syllabusTags);
    }
    final sortedTags = _knownTags.toList()..sort();

    emit(
      state.copyWith(
        articles: event.articles,
        availableTags: sortedTags,
        isLoading: false,
      ),
    );
  }

  void _onStatsUpdated(
    _FeedStatsUpdated event,
    Emitter<FeedState> emit,
  ) {
    emit(state.copyWith(stats: event.stats));
  }

  void _onSourcesUpdated(
    _FeedSourcesUpdated event,
    Emitter<FeedState> emit,
  ) {
    emit(state.copyWith(availableSources: event.sources));
  }

  @override
  Future<void> close() async {
    await _articlesSub?.cancel();
    await _statsSub?.cancel();
    await _sourcesSub?.cancel();
    return super.close();
  }
}
