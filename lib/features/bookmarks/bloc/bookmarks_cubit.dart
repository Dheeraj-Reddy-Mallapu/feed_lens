import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookmarksState extends Equatable {
  const BookmarksState({
    this.articles = const [],
    this.filterExamId,
    this.isLoading = true,
  });

  final List<ExamFeedArticle> articles;
  final String? filterExamId;
  final bool isLoading;

  BookmarksState copyWith({
    List<ExamFeedArticle>? articles,
    String? filterExamId,
    bool clearFilter = false,
    bool? isLoading,
  }) {
    return BookmarksState(
      articles: articles ?? this.articles,
      filterExamId: clearFilter ? null : (filterExamId ?? this.filterExamId),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [articles, filterExamId, isLoading];
}

class BookmarksCubit extends Cubit<BookmarksState> {
  BookmarksCubit({required this._repository})
      : super(const BookmarksState()) {
    _subscribe();
  }

  final FeedRepository _repository;
  StreamSubscription<List<ExamFeedArticle>>? _sub;

  void _subscribe() {
    _sub?.cancel();
    _sub = _repository
        .watchBookmarks(examId: state.filterExamId)
        .listen((items) {
      emit(state.copyWith(articles: items, isLoading: false));
    });
  }

  void setExamFilter(String? examId) {
    emit(
      state.copyWith(
        filterExamId: examId,
        clearFilter: examId == null,
        isLoading: true,
      ),
    );
    _subscribe();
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
