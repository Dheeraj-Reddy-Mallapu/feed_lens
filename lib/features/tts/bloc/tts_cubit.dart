import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/features/tts/services/tts_engine.dart';
import 'package:feed_lens/features/tts/services/tts_text_segmenter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TtsState extends Equatable {
  const TtsState({
    this.article,
    this.segments = const [],
    this.currentIndex = 0,
    this.wordStart = 0,
    this.wordEnd = 0,
    this.isPlaying = false,
    this.isPreparing = false,
    this.isOverlayOpen = false,
    this.speechRateMultiplier = 1.0,
    this.availableVoices = const [],
    this.selectedVoice,
    this.statusNote,
  });

  final ExamFeedArticle? article;
  final List<TtsSegment> segments;
  final int currentIndex;
  final int wordStart;
  final int wordEnd;
  final bool isPlaying;
  final bool isPreparing;
  final bool isOverlayOpen;
  final double speechRateMultiplier;
  final List<TtsVoiceOption> availableVoices;
  final TtsVoiceOption? selectedVoice;
  final String? statusNote;

  bool get hasActiveSession => article != null && segments.isNotEmpty;

  TtsSegment? get currentSegment =>
      (currentIndex >= 0 && currentIndex < segments.length)
          ? segments[currentIndex]
          : null;

  String get currentLine => currentSegment?.text ?? '';

  double get progressFraction => segments.isEmpty
      ? 0.0
      : ((currentIndex + 1) / segments.length).clamp(0.0, 1.0);

  TtsState copyWith({
    ExamFeedArticle? article,
    bool clearArticle = false,
    List<TtsSegment>? segments,
    int? currentIndex,
    int? wordStart,
    int? wordEnd,
    bool? isPlaying,
    bool? isPreparing,
    bool? isOverlayOpen,
    double? speechRateMultiplier,
    List<TtsVoiceOption>? availableVoices,
    TtsVoiceOption? selectedVoice,
    String? statusNote,
    bool clearStatusNote = false,
  }) {
    return TtsState(
      article: clearArticle ? null : (article ?? this.article),
      segments: segments ?? this.segments,
      currentIndex: currentIndex ?? this.currentIndex,
      wordStart: wordStart ?? this.wordStart,
      wordEnd: wordEnd ?? this.wordEnd,
      isPlaying: isPlaying ?? this.isPlaying,
      isPreparing: isPreparing ?? this.isPreparing,
      isOverlayOpen: isOverlayOpen ?? this.isOverlayOpen,
      speechRateMultiplier: speechRateMultiplier ?? this.speechRateMultiplier,
      availableVoices: availableVoices ?? this.availableVoices,
      selectedVoice: selectedVoice ?? this.selectedVoice,
      statusNote: clearStatusNote ? null : (statusNote ?? this.statusNote),
    );
  }

  @override
  List<Object?> get props => [
        article,
        segments,
        currentIndex,
        wordStart,
        wordEnd,
        isPlaying,
        isPreparing,
        isOverlayOpen,
        speechRateMultiplier,
        availableVoices,
        selectedVoice,
        statusNote,
      ];
}

class TtsCubit extends Cubit<TtsState> {
  TtsCubit({
    required this._repository,
    TtsEngine? engine,
    this._initialVoiceName,
    this._initialVoiceLocale,
    this.onVoiceChanged,
  })  : _engine = engine ?? FlutterTtsEngine(),
        super(const TtsState());

  final FeedRepository _repository;
  final TtsEngine _engine;
  final String? _initialVoiceName;
  final String? _initialVoiceLocale;
  final ValueChanged<TtsVoiceOption>? onVoiceChanged;

  int _speakEpoch = 0;
  int _lastMatchedWordEnd = 0;
  bool _engineInitialized = false;

  static const availableSpeeds = [0.8, 1.0, 1.25, 1.5, 1.75, 2.0];

  Future<void> _ensureEngine() async {
    if (_engineInitialized) return;
    _engineInitialized = true;
    await _engine.init(
      onComplete: _handleUtteranceComplete,
      onProgress: (text, start, end, word) {
        if (isClosed || !state.isPlaying) return;
        final span = resolveTtsWordSpan(
          line: state.currentLine,
          rawStart: start,
          rawEnd: end,
          spokenWord: word,
          previousEnd: _lastMatchedWordEnd,
        );
        if (span.end > _lastMatchedWordEnd) {
          _lastMatchedWordEnd = span.end;
        }
        emit(state.copyWith(wordStart: span.start, wordEnd: span.end));
      },
      onError: (msg) {
        if (isClosed) return;
        emit(
          state.copyWith(
            isPlaying: false,
            statusNote: 'Could not play audio on this device.',
          ),
        );
      },
    );
    await _engine.setSpeechRate(_toEngineRate(state.speechRateMultiplier));

    final voices = await _engine.getEnglishVoices();
    if (voices.isNotEmpty && !isClosed) {
      final preferred = voices.where(
        (v) =>
            v.name == _initialVoiceName && v.locale == _initialVoiceLocale,
      ).firstOrNull ??
          voices.first;
      await _engine.setVoice(preferred);
      emit(
        state.copyWith(
          availableVoices: voices,
          selectedVoice: preferred,
        ),
      );
    }
  }

  double _toEngineRate(double multiplier) {
    return (multiplier * 0.5).clamp(0.35, 1.0);
  }

  Future<void> selectVoice(TtsVoiceOption voice) async {
    await _ensureEngine();
    final wasPlaying = state.isPlaying;
    if (wasPlaying) {
      _speakEpoch++;
      await _engine.stop();
    }
    await _engine.setVoice(voice);
    onVoiceChanged?.call(voice);
    emit(
      state.copyWith(
        selectedVoice: voice,
        statusNote: 'Voice changed to ${voice.label}',
      ),
    );
    if (wasPlaying) {
      await _speakCurrentLine();
    }
  }

  Future<void> playArticle(
    ExamFeedArticle article, {
    bool openOverlay = true,
  }) async {
    await _ensureEngine();

    if (state.article?.id == article.id && state.segments.isNotEmpty) {
      emit(state.copyWith(isOverlayOpen: openOverlay));
      if (!state.isPlaying) {
        await _speakFromIndex(state.currentIndex);
      }
      return;
    }

    _speakEpoch++;
    await _engine.stop();

    final needsContentLoad =
        article.fullContentStatus == FullContentStatus.summaryOnly ||
            (article.fullContentStatus == FullContentStatus.extracted &&
                article.fullContentHtml == null);

    emit(
      state.copyWith(
        article: article,
        segments: TtsTextSegmenter.buildSegments(article),
        currentIndex: 0,
        wordStart: 0,
        wordEnd: 0,
        isPlaying: false,
        isPreparing: needsContentLoad,
        isOverlayOpen: openOverlay,
        clearStatusNote: true,
      ),
    );

    var resolvedArticle = article;
    if (needsContentLoad) {
      await _repository.ensureFullContentLoaded(article);
      final refreshed = await _repository
          .watchArticle(articleId: article.id, examId: article.examId)
          .first;
      if (refreshed != null) {
        resolvedArticle = refreshed;
      }
    }

    if (isClosed || state.article?.id != article.id) return;

    final segments = TtsTextSegmenter.buildSegments(resolvedArticle);
    final savedIdx = resolvedArticle.ttsSegmentIndex;
    final resumeIdx =
        (savedIdx > 0 && savedIdx < segments.length) ? savedIdx : 0;

    final note = resumeIdx > 0
        ? 'Resumed at line ${resumeIdx + 1}/${segments.length}'
        : (resolvedArticle.fullContentStatus == FullContentStatus.paywalled
            ? 'Subscriber-only article — reading preview'
            : null);

    emit(
      state.copyWith(
        article: resolvedArticle,
        segments: segments,
        currentIndex: resumeIdx,
        wordStart: 0,
        wordEnd: 0,
        isPreparing: false,
        statusNote: note,
        clearStatusNote: note == null,
      ),
    );

    await _speakFromIndex(resumeIdx);
  }

  Future<void> togglePlayPause() async {
    if (!state.hasActiveSession) return;
    await _ensureEngine();

    if (state.isPlaying) {
      _speakEpoch++;
      await _engine.stop();
      emit(state.copyWith(isPlaying: false, wordStart: 0, wordEnd: 0));
      await _persistProgress();
    } else {
      await _speakFromIndex(state.currentIndex);
    }
  }

  Future<void> seekToSegment(
    int index, {
    bool autoPlay = true,
    int direction = 1,
  }) async {
    if (!state.hasActiveSession) return;
    final clamped = index.clamp(0, state.segments.length - 1);
    _speakEpoch++;
    await _engine.stop();

    final resolved = _findNextPlayableIndex(
      startIndex: clamped,
      direction: direction,
    );

    if (resolved == null) {
      await _finishArticle();
      return;
    }

    final skippedNote =
        resolved != clamped ? state.segments[clamped].skipReason : null;

    emit(
      state.copyWith(
        currentIndex: resolved,
        wordStart: 0,
        wordEnd: 0,
        isPlaying: false,
        statusNote: skippedNote,
        clearStatusNote: skippedNote == null,
      ),
    );
    await _persistProgress();

    if (autoPlay) {
      await _speakCurrentLine();
    }
  }

  Future<void> previousSegment() => seekToSegment(
        state.currentIndex - 1,
        autoPlay: state.isPlaying,
        direction: -1,
      );

  Future<void> nextSegment() => seekToSegment(
        state.currentIndex + 1,
        autoPlay: state.isPlaying,
        direction: 1,
      );

  Future<void> cycleSpeechRate() async {
    final idx = availableSpeeds.indexOf(state.speechRateMultiplier);
    final nextMultiplier =
        availableSpeeds[(idx + 1) % availableSpeeds.length];
    await setSpeechRate(nextMultiplier);
  }

  Future<void> setSpeechRate(double multiplier) async {
    await _ensureEngine();
    await _engine.setSpeechRate(_toEngineRate(multiplier));
    emit(state.copyWith(speechRateMultiplier: multiplier));
    if (state.isPlaying) {
      await _speakCurrentLine();
    }
  }

  void openOverlay() {
    if (state.hasActiveSession) {
      emit(state.copyWith(isOverlayOpen: true));
    }
  }

  void minimizeOverlay() {
    emit(state.copyWith(isOverlayOpen: false));
  }

  Future<void> stopAndClose() async {
    _speakEpoch++;
    await _engine.stop();
    await _persistProgress();
    emit(
      TtsState(
        availableVoices: state.availableVoices,
        selectedVoice: state.selectedVoice,
        speechRateMultiplier: state.speechRateMultiplier,
      ),
    );
  }

  int? _findNextPlayableIndex({
    required int startIndex,
    int direction = 1,
  }) {
    var idx = startIndex;
    while (idx >= 0 && idx < state.segments.length) {
      if (state.segments[idx].isSpeech) {
        return idx;
      }
      idx += direction >= 0 ? 1 : -1;
    }
    return null;
  }

  Future<void> _speakFromIndex(int startIndex) async {
    if (!state.hasActiveSession || isClosed) return;
    final playable = _findNextPlayableIndex(startIndex: startIndex);
    if (playable == null) {
      await _finishArticle();
      return;
    }

    if (playable != startIndex) {
      final reason = state.segments[startIndex].skipReason;
      emit(
        state.copyWith(
          currentIndex: playable,
          statusNote: reason,
          clearStatusNote: reason == null,
        ),
      );
    }
    await _speakCurrentLine();
  }

  Future<void> _speakCurrentLine() async {
    if (!state.hasActiveSession || isClosed) return;
    final epoch = ++_speakEpoch;
    final line = state.currentLine;
    _lastMatchedWordEnd = 0;
    emit(state.copyWith(isPlaying: true, wordStart: 0, wordEnd: 0));
    await _persistProgress();

    if (_speakEpoch != epoch || isClosed) return;
    await _engine.speak(line);
  }

  Future<void> _handleUtteranceComplete() async {
    if (isClosed || !state.isPlaying || !state.hasActiveSession) return;

    final nextRaw = state.currentIndex + 1;
    final nextPlayable = _findNextPlayableIndex(startIndex: nextRaw);

    if (nextPlayable != null) {
      final skippedNote = nextPlayable != nextRaw
          ? state.segments[nextRaw].skipReason
          : null;
      _lastMatchedWordEnd = 0;
      emit(
        state.copyWith(
          currentIndex: nextPlayable,
          wordStart: 0,
          wordEnd: 0,
          statusNote: skippedNote,
          clearStatusNote: skippedNote == null,
        ),
      );
      await _speakCurrentLine();
    } else {
      await _finishArticle();
    }
  }

  Future<void> _finishArticle() async {
    _lastMatchedWordEnd = 0;
    final article = state.article;
    emit(
      state.copyWith(
        isPlaying: false,
        wordStart: 0,
        wordEnd: 0,
        statusNote: 'Finished listening · Marked as read',
      ),
    );
    if (article != null) {
      await _repository.saveTtsProgress(
        articleId: article.id,
        segmentIndex: 0,
        totalSegments: state.segments.length,
      );
      if (!article.isRead) {
        await _repository.markRead(article.id, isRead: true);
      }
    }
  }

  Future<void> _persistProgress() async {
    final article = state.article;
    if (article == null || state.segments.isEmpty) return;
    await _repository.saveTtsProgress(
      articleId: article.id,
      segmentIndex: state.currentIndex,
      totalSegments: state.segments.length,
    );
  }

  @override
  Future<void> close() async {
    _speakEpoch++;
    await _engine.dispose();
    return super.close();
  }
}

final RegExp _wordCharRegex = RegExp(r"[\w\u00C0-\u024F\u0900-\u097F\u2019']");

/// Resolves a TTS engine's `(rawStart, rawEnd, spokenWord)` progress event
/// against the displayed [line], correcting UTF-8 byte drift, partial-word
/// ranges, or off-by-N character offsets produced by some voices.
@visibleForTesting
({int start, int end}) resolveTtsWordSpan({
  required String line,
  required int rawStart,
  required int rawEnd,
  required String spokenWord,
  int previousEnd = 0,
}) {
  if (line.isEmpty) return (start: 0, end: 0);

  final safeStart = rawStart.clamp(0, line.length);
  final safeEnd = rawEnd.clamp(safeStart, line.length);
  final trimmedWord = spokenWord.trim();

  if (trimmedWord.isEmpty) {
    if (safeEnd <= safeStart) return (start: 0, end: 0);
    final expanded = _expandSpanToWord(line, safeStart, safeEnd);
    return expanded.end > expanded.start &&
            line.substring(expanded.start, expanded.end).trim().isNotEmpty
        ? expanded
        : (start: 0, end: 0);
  }

  final cleanNeedle = _stripOuterPunctuation(trimmedWord).toLowerCase();
  if (cleanNeedle.isEmpty) return (start: 0, end: 0);

  // 1. Check whether the engine's raw offsets already point to the spoken word.
  if (safeEnd > safeStart) {
    final expanded = _expandSpanToWord(line, safeStart, safeEnd);
    final sliceClean = _stripOuterPunctuation(
      line.substring(expanded.start, expanded.end),
    ).toLowerCase();
    final isSingleToken = !RegExp(r'\s').hasMatch(sliceClean);
    if (isSingleToken &&
        (sliceClean == cleanNeedle ||
            (cleanNeedle.length >= 2 && sliceClean.contains(cleanNeedle)) ||
            (sliceClean.length >= 2 && cleanNeedle.contains(sliceClean)))) {
      return expanded;
    }
  }

  // 2. Otherwise search for the spoken word cleanly in `line` (handles voices
  //    with UTF-8 byte offsets or shifted indices) preferring forward progress.
  final matches = RegExp(
    RegExp.escape(cleanNeedle),
    caseSensitive: false,
  ).allMatches(line).toList();

  if (matches.isEmpty) return (start: 0, end: 0);

  // Prefer matches respecting word boundaries so "in" doesn't match inside "indian".
  final boundaryMatches = matches.where((m) {
    final leftOk = m.start == 0 || !_wordCharRegex.hasMatch(line[m.start - 1]);
    final rightOk =
        m.end == line.length || !_wordCharRegex.hasMatch(line[m.end]);
    return leftOk && rightOk;
  }).toList();
  final candidates = boundaryMatches.isNotEmpty ? boundaryMatches : matches;

  final forwardFloor = (previousEnd - 2).clamp(0, line.length);
  final forward = candidates.where((m) => m.start >= forwardFloor).toList();
  final pool = forward.isNotEmpty ? forward : candidates;

  Match best = pool.first;
  var bestDist = (best.start - safeStart).abs();
  for (final m in pool.skip(1)) {
    final d = (m.start - safeStart).abs();
    if (d < bestDist) {
      best = m;
      bestDist = d;
    }
  }

  return _expandSpanToWord(line, best.start, best.end);
}

({int start, int end}) _expandSpanToWord(String line, int start, int end) {
  var s = start.clamp(0, line.length);
  var e = end.clamp(s, line.length);
  while (s > 0 && _wordCharRegex.hasMatch(line[s - 1])) {
    s--;
  }
  while (e < line.length && _wordCharRegex.hasMatch(line[e])) {
    e++;
  }
  return (start: s, end: e);
}

String _stripOuterPunctuation(String input) {
  var s = 0;
  var e = input.length;
  while (s < e && !_wordCharRegex.hasMatch(input[s])) {
    s++;
  }
  while (e > s && !_wordCharRegex.hasMatch(input[e - 1])) {
    e--;
  }
  return input.substring(s, e);
}
