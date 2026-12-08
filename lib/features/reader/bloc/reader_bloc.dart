import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ReaderEvent extends Equatable {
  const ReaderEvent();

  @override
  List<Object?> get props => [];
}

class ReaderStarted extends ReaderEvent {
  const ReaderStarted({required this.articleId, required this.examId});
  final String articleId;
  final String examId;

  @override
  List<Object?> get props => [articleId, examId];
}

class ReaderLensExamSwitched extends ReaderEvent {
  const ReaderLensExamSwitched(this.examId);
  final String examId;

  @override
  List<Object?> get props => [examId];
}

class ReaderRefreshFullTextRequested extends ReaderEvent {
  const ReaderRefreshFullTextRequested();
}

class ReaderReadToggled extends ReaderEvent {
  const ReaderReadToggled();
}

class ReaderBookmarkToggled extends ReaderEvent {
  const ReaderBookmarkToggled();
}

class ReaderScrollProgressReported extends ReaderEvent {
  const ReaderScrollProgressReported({
    required this.progress,
    required this.autoMarkReadEnabled,
  });
  final double progress;
  final bool autoMarkReadEnabled;

  @override
  List<Object?> get props => [progress, autoMarkReadEnabled];
}

class _ReaderArticleUpdated extends ReaderEvent {
  const _ReaderArticleUpdated(this.article);
  final ExamFeedArticle? article;

  @override
  List<Object?> get props => [article];
}

class ReaderState extends Equatable {
  const ReaderState({
    this.article,
    this.activeLensExamId = 'upsc_cse',
    this.isExtractingContent = false,
    this.relatedReadArticles = const [],
    this.freeOfficialAlternatives = const [],
  });

  final ExamFeedArticle? article;
  final String activeLensExamId;
  final bool isExtractingContent;
  final List<ExamFeedArticle> relatedReadArticles;
  final List<ExamFeedArticle> freeOfficialAlternatives;

  ReaderState copyWith({
    ExamFeedArticle? article,
    String? activeLensExamId,
    bool? isExtractingContent,
    List<ExamFeedArticle>? relatedReadArticles,
    List<ExamFeedArticle>? freeOfficialAlternatives,
  }) {
    return ReaderState(
      article: article ?? this.article,
      activeLensExamId: activeLensExamId ?? this.activeLensExamId,
      isExtractingContent: isExtractingContent ?? this.isExtractingContent,
      relatedReadArticles: relatedReadArticles ?? this.relatedReadArticles,
      freeOfficialAlternatives:
          freeOfficialAlternatives ?? this.freeOfficialAlternatives,
    );
  }

  @override
  List<Object?> get props => [
        article,
        activeLensExamId,
        isExtractingContent,
        relatedReadArticles,
        freeOfficialAlternatives,
      ];
}

class ReaderBloc extends Bloc<ReaderEvent, ReaderState> {
  ReaderBloc({required this._repository})
      : super(const ReaderState()) {
    on<ReaderStarted>(_onStarted);
    on<ReaderLensExamSwitched>(_onLensExamSwitched);
    on<ReaderRefreshFullTextRequested>(_onRefreshFullTextRequested);
    on<ReaderReadToggled>(_onReadToggled);
    on<ReaderBookmarkToggled>(_onBookmarkToggled);
    on<ReaderScrollProgressReported>(_onScrollProgressReported);
    on<_ReaderArticleUpdated>(_onArticleUpdated);
  }

  final FeedRepository _repository;
  StreamSubscription<ExamFeedArticle?>? _articleSub;
  bool _extractionAttempted = false;
  bool _autoMarkedRead = false;

  Future<void> _onStarted(
    ReaderStarted event,
    Emitter<ReaderState> emit,
  ) async {
    _extractionAttempted = false;
    _autoMarkedRead = false;
    emit(state.copyWith(activeLensExamId: event.examId));
    _subscribe(articleId: event.articleId, examId: event.examId);
  }

  void _subscribe({required String articleId, required String examId}) {
    _articleSub?.cancel();
    _articleSub = _repository
        .watchArticle(articleId: articleId, examId: examId)
        .listen((article) => add(_ReaderArticleUpdated(article)));
  }

  Future<void> _onLensExamSwitched(
    ReaderLensExamSwitched event,
    Emitter<ReaderState> emit,
  ) async {
    final article = state.article;
    emit(state.copyWith(activeLensExamId: event.examId));
    if (article != null) {
      _subscribe(articleId: article.id, examId: event.examId);
    }
  }

  Future<void> _onArticleUpdated(
    _ReaderArticleUpdated event,
    Emitter<ReaderState> emit,
  ) async {
    final article = event.article;
    if (article == null) return;

    emit(state.copyWith(article: article));

    final related = await _repository.findRelatedReadArticles(article);
    final freeAlts = article.fullContentStatus == FullContentStatus.paywalled
        ? await _repository.findFreeOfficialAlternatives(article)
        : const <ExamFeedArticle>[];
    emit(
      state.copyWith(
        relatedReadArticles: related,
        freeOfficialAlternatives: freeAlts,
      ),
    );

    if (!_extractionAttempted &&
        article.fullContentStatus == FullContentStatus.summaryOnly) {
      _extractionAttempted = true;
      emit(state.copyWith(isExtractingContent: true));
      await _repository.ensureFullContentLoaded(article);
      if (!isClosed) {
        emit(state.copyWith(isExtractingContent: false));
      }
    }
  }

  Future<void> _onRefreshFullTextRequested(
    ReaderRefreshFullTextRequested event,
    Emitter<ReaderState> emit,
  ) async {
    final article = state.article;
    if (article == null) return;
    emit(state.copyWith(isExtractingContent: true));
    await _repository.ensureFullContentLoaded(article, forceRefresh: true);
    if (!isClosed) {
      emit(state.copyWith(isExtractingContent: false));
    }
  }

  Future<void> _onReadToggled(
    ReaderReadToggled event,
    Emitter<ReaderState> emit,
  ) async {
    final article = state.article;
    if (article == null) return;
    await _repository.markRead(article.id, isRead: !article.isRead);
  }

  Future<void> _onBookmarkToggled(
    ReaderBookmarkToggled event,
    Emitter<ReaderState> emit,
  ) async {
    final article = state.article;
    if (article == null) return;
    await _repository.toggleBookmark(
      article.id,
      isBookmarked: !article.isBookmarked,
    );
  }

  Future<void> _onScrollProgressReported(
    ReaderScrollProgressReported event,
    Emitter<ReaderState> emit,
  ) async {
    final article = state.article;
    if (article == null) return;
    if (event.progress > article.readingProgress + 0.1 ||
        event.progress >= 0.95) {
      await _repository.updateReadingProgress(article.id, event.progress);
    }
    if (event.autoMarkReadEnabled &&
        !_autoMarkedRead &&
        !article.isRead &&
        event.progress >= 0.7) {
      _autoMarkedRead = true;
      await _repository.markRead(article.id, isRead: true);
    }
  }

  @override
  Future<void> close() async {
    await _articleSub?.cancel();
    return super.close();
  }
}
