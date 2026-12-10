import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SourcesState extends Equatable {
  const SourcesState({
    this.sources = const [],
    this.isBusy = false,
    this.statusMessage,
    this.errorMessage,
  });

  final List<SourceWithExamLinks> sources;
  final bool isBusy;
  final String? statusMessage;
  final String? errorMessage;

  SourcesState copyWith({
    List<SourceWithExamLinks>? sources,
    bool? isBusy,
    String? statusMessage,
    String? errorMessage,
    bool clearMessages = false,
  }) {
    return SourcesState(
      sources: sources ?? this.sources,
      isBusy: isBusy ?? this.isBusy,
      statusMessage:
          clearMessages ? null : (statusMessage ?? this.statusMessage),
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [sources, isBusy, statusMessage, errorMessage];
}

class SourcesCubit extends Cubit<SourcesState> {
  SourcesCubit({required this._repository})
      : super(const SourcesState()) {
    _sub = _repository.watchSources().listen((items) {
      emit(state.copyWith(sources: items));
    });
  }

  final FeedRepository _repository;
  StreamSubscription<List<SourceWithExamLinks>>? _sub;

  Future<void> addCustomFeed({
    required String urlOrSite,
    required List<String> examIds,
    String? title,
    String category = 'Custom',
  }) async {
    emit(state.copyWith(isBusy: true, clearMessages: true));
    try {
      await _repository.addCustomSource(
        urlOrSite: urlOrSite,
        examIds: examIds,
        customTitle: title,
        category: category,
      );
      emit(
        state.copyWith(
          isBusy: false,
          statusMessage: 'News source added and updated.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'Could not find a news feed at that web address.',
        ),
      );
    }
  }

  Future<void> toggleSourceEnabled(String sourceId, bool enabled) async {
    await _repository.setSourceEnabled(sourceId, enabled);
    if (enabled) {
      final examIds = state.sources
              .where((s) => s.id == sourceId)
              .firstOrNull
              ?.examIds ??
          const <String>[];
      unawaited(_repository.syncFeeds(examIds: examIds));
    }
  }

  Future<void> toggleSourceExam({
    required String sourceId,
    required String examId,
    required bool linked,
  }) async {
    await _repository.setSourceExamLink(
      sourceId: sourceId,
      examId: examId,
      linked: linked,
    );
    if (linked) {
      unawaited(_repository.syncFeeds(examIds: [examId]));
    }
  }

  Future<void> deleteSource(String sourceId) =>
      _repository.deleteSource(sourceId);

  Future<void> importOpml({
    required String opmlXml,
    required List<String> examIds,
  }) async {
    emit(state.copyWith(isBusy: true, clearMessages: true));
    try {
      final count = await _repository.importOpml(
        opmlXml: opmlXml,
        targetExamIds: examIds,
      );
      await _repository.syncFeeds(examIds: examIds);
      emit(
        state.copyWith(
          isBusy: false,
          statusMessage: 'Added $count news sources from backup.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'Could not read that feed backup. Please check the text.',
        ),
      );
    }
  }

  Future<String> exportOpml() => _repository.exportOpml();

  Future<void> syncAllNow() async {
    emit(state.copyWith(isBusy: true, clearMessages: true));
    final summary = await _repository.syncFeeds();
    emit(
      state.copyWith(
        isBusy: false,
        statusMessage:
            'Updated ${summary.sourcesSynced} sources (${summary.articlesProcessed} articles).',
      ),
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
