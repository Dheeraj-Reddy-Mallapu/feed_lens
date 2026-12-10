import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookmarksState extends Equatable {
  const BookmarksState({
    this.articles = const [],
    this.filterExamId,
    this.filterTag,
    this.customTags = const [],
    this.availableTags = const [],
    this.isLoading = true,
  });

  final List<ExamFeedArticle> articles;
  final String? filterExamId;
  final String? filterTag;
  final List<String> customTags;
  final List<String> availableTags;
  final bool isLoading;

  BookmarksState copyWith({
    List<ExamFeedArticle>? articles,
    String? filterExamId,
    bool clearExamFilter = false,
    String? filterTag,
    bool clearTagFilter = false,
    List<String>? customTags,
    List<String>? availableTags,
    bool? isLoading,
  }) {
    return BookmarksState(
      articles: articles ?? this.articles,
      filterExamId:
          clearExamFilter ? null : (filterExamId ?? this.filterExamId),
      filterTag: clearTagFilter ? null : (filterTag ?? this.filterTag),
      customTags: customTags ?? this.customTags,
      availableTags: availableTags ?? this.availableTags,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        articles,
        filterExamId,
        filterTag,
        customTags,
        availableTags,
        isLoading,
      ];
}

class BookmarksCubit extends Cubit<BookmarksState> {
  BookmarksCubit({
    required this._repository,
    SettingsService? settings,
  })  : _settings = settings,
        super(
          BookmarksState(
            customTags: settings?.getSavedCustomTags() ?? const [],
            availableTags: settings?.getSavedCustomTags() ?? const [],
          ),
        ) {
    _subscribe();
  }

  final FeedRepository _repository;
  final SettingsService? _settings;
  StreamSubscription<List<ExamFeedArticle>>? _sub;
  final Set<String> _knownSyllabusTags = {};

  void _subscribe() {
    _sub?.cancel();
    _sub = _repository
        .watchBookmarks(
          examId: state.filterExamId,
          tag: state.filterTag,
        )
        .listen((items) {
      for (final item in items) {
        _knownSyllabusTags.addAll(item.syllabusTags);
        _knownSyllabusTags.addAll(item.userTags);
      }
      final merged = _buildMergedTags(state.customTags);
      emit(
        state.copyWith(
          articles: items,
          availableTags: merged,
          isLoading: false,
        ),
      );
    });
  }

  List<String> _buildMergedTags(List<String> customTags) {
    final result = <String>[...customTags];
    final seen = {for (final t in customTags) t.toLowerCase()};
    final extra = _knownSyllabusTags.toList()..sort();
    for (final tag in extra) {
      if (seen.add(tag.toLowerCase())) {
        result.add(tag);
      }
    }
    return result;
  }

  void setExamFilter(String? examId) {
    emit(
      state.copyWith(
        filterExamId: examId,
        clearExamFilter: examId == null,
        isLoading: true,
      ),
    );
    _subscribe();
  }

  void setTagFilter(String? tag) {
    emit(
      state.copyWith(
        filterTag: tag,
        clearTagFilter: tag == null,
        isLoading: true,
      ),
    );
    _subscribe();
  }

  Future<void> createCustomTag(String tag) async {
    final cleaned = tag.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return;

    final List<String> updatedCustom;
    if (_settings != null) {
      updatedCustom = await _settings.addSavedCustomTag(cleaned);
    } else if (state.customTags
        .any((t) => t.toLowerCase() == cleaned.toLowerCase())) {
      updatedCustom = state.customTags;
    } else {
      updatedCustom = [...state.customTags, cleaned];
    }

    if (!isClosed) {
      emit(
        state.copyWith(
          customTags: updatedCustom,
          availableTags: _buildMergedTags(updatedCustom),
        ),
      );
    }
  }

  Future<void> deleteCustomTag(String tag) async {
    final lower = tag.trim().toLowerCase();
    final List<String> updatedCustom;
    if (_settings != null) {
      updatedCustom = await _settings.deleteSavedCustomTag(tag);
    } else {
      updatedCustom = state.customTags
          .where((t) => t.toLowerCase() != lower)
          .toList(growable: false);
    }
    _knownSyllabusTags.removeWhere((t) => t.toLowerCase() == lower);
    await _repository.removeUserTagGlobally(tag);

    final clearActiveTag = state.filterTag?.toLowerCase() == lower;
    if (!isClosed) {
      emit(
        state.copyWith(
          customTags: updatedCustom,
          availableTags: _buildMergedTags(updatedCustom),
          clearTagFilter: clearActiveTag,
        ),
      );
      if (clearActiveTag) _subscribe();
    }
  }

  Future<void> assignUserTags(String articleId, List<String> tags) async {
    for (final tag in tags) {
      await createCustomTag(tag);
    }
    await _repository.setArticleUserTags(articleId, tags);
  }

  Future<void> removeBookmark(String articleId) =>
      _repository.toggleBookmark(articleId, isBookmarked: false);

  Future<void> toggleRead(String articleId, bool isRead) =>
      _repository.markRead(articleId, isRead: isRead);

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
