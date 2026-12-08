import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.activeExamOnly = false,
    this.results = const [],
    this.history = const [],
    this.isSearching = false,
  });

  final String query;
  final bool activeExamOnly;
  final List<ExamFeedArticle> results;
  final List<String> history;
  final bool isSearching;

  SearchState copyWith({
    String? query,
    bool? activeExamOnly,
    List<ExamFeedArticle>? results,
    List<String>? history,
    bool? isSearching,
  }) {
    return SearchState(
      query: query ?? this.query,
      activeExamOnly: activeExamOnly ?? this.activeExamOnly,
      results: results ?? this.results,
      history: history ?? this.history,
      isSearching: isSearching ?? this.isSearching,
    );
  }

  @override
  List<Object?> get props => [
        query,
        activeExamOnly,
        results,
        history,
        isSearching,
      ];
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit({
    required this._repository,
    SettingsService? settings,
  })  : _settings = settings,
        super(
          SearchState(
            history: settings?.getSearchHistory() ?? const [],
          ),
        );

  final FeedRepository _repository;
  final SettingsService? _settings;
  Timer? _debounce;
  StreamSubscription<List<ExamFeedArticle>>? _searchSub;

  void search(String query, {String? examId}) {
    _debounce?.cancel();
    emit(state.copyWith(query: query));

    if (query.trim().isEmpty) {
      _searchSub?.cancel();
      _searchSub = null;
      emit(state.copyWith(results: const [], isSearching: false));
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 220), () {
      _subscribeSearch(
        query: query,
        examId: state.activeExamOnly ? examId : null,
      );
    });
  }

  void toggleExamScope(String? examId) {
    _debounce?.cancel();
    final next = !state.activeExamOnly;
    emit(state.copyWith(activeExamOnly: next));
    if (state.query.trim().isNotEmpty) {
      _subscribeSearch(
        query: state.query,
        examId: next ? examId : null,
      );
    }
  }

  void _subscribeSearch({required String query, String? examId}) {
    _searchSub?.cancel();
    emit(state.copyWith(isSearching: true));
    _searchSub = _repository
        .watchSearchArticles(query: query, examId: examId)
        .listen((hits) {
      if (!isClosed) {
        emit(state.copyWith(results: hits, isSearching: false));
      }
    });
  }

  Future<void> saveQueryToHistory([String? explicitQuery]) async {
    final cleaned =
        (explicitQuery ?? state.query).trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.length < 2) return;

    if (_settings != null) {
      final updated = await _settings.addSearchQuery(cleaned);
      if (!isClosed) emit(state.copyWith(history: updated));
      return;
    }

    final lower = cleaned.toLowerCase();
    final updated = <String>[
      cleaned,
      ...state.history.where((q) => q.toLowerCase() != lower),
    ].take(12).toList();
    if (!isClosed) emit(state.copyWith(history: updated));
  }

  Future<void> removeHistoryItem(String query) async {
    if (_settings != null) {
      final updated = await _settings.removeSearchQuery(query);
      if (!isClosed) emit(state.copyWith(history: updated));
      return;
    }

    final lower = query.trim().toLowerCase();
    final updated = state.history
        .where((q) => q.toLowerCase() != lower)
        .toList();
    if (!isClosed) emit(state.copyWith(history: updated));
  }

  Future<void> clearHistory() async {
    if (_settings != null) {
      await _settings.clearSearchHistory();
    }
    if (!isClosed) emit(state.copyWith(history: const []));
  }

  void reloadHistory() {
    if (_settings == null || isClosed) return;
    emit(state.copyWith(history: _settings.getSearchHistory()));
  }

  Future<void> toggleRead(String articleId, {required bool isRead}) =>
      _repository.markRead(articleId, isRead: isRead);

  Future<void> toggleBookmark(
    String articleId, {
    required bool isBookmarked,
  }) =>
      _repository.toggleBookmark(articleId, isBookmarked: isBookmarked);

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _searchSub?.cancel();
    return super.close();
  }
}
