import 'package:bloc_test/bloc_test.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:feed_lens/features/tts/services/tts_engine.dart';
import 'package:feed_lens/features/tts/services/tts_text_segmenter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFeedRepository extends Mock implements FeedRepository {}

class _FakeTtsEngine implements TtsEngine {
  VoidCallback? onCompleteCallback;
  final List<String> spokenTexts = [];
  double lastRate = 0.5;
  bool stopped = false;
  TtsVoiceOption? selectedVoice;

  @override
  Future<void> init({
    required VoidCallback onComplete,
    required TtsProgressCallback onProgress,
    required ValueChanged<String> onError,
  }) async {
    onCompleteCallback = onComplete;
  }

  @override
  Future<List<TtsVoiceOption>> getEnglishVoices() async => const [
        TtsVoiceOption(
          name: 'en-in-x-enc-network',
          locale: 'en-IN',
          label: 'India · Voice 1 (HD Online)',
          regionLabel: 'India',
          isHighQuality: true,
        ),
        TtsVoiceOption(
          name: 'en-us-x-sfg-local',
          locale: 'en-US',
          label: 'US · Voice 1 (Natural)',
          regionLabel: 'US',
          isHighQuality: true,
        ),
      ];

  @override
  Future<void> setVoice(TtsVoiceOption voice) async {
    selectedVoice = voice;
  }

  @override
  Future<void> setSpeechRate(double engineRate) async {
    lastRate = engineRate;
  }

  @override
  Future<void> speak(String text) async {
    stopped = false;
    spokenTexts.add(text);
  }

  @override
  Future<void> stop() async {
    stopped = true;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  group('TtsTextSegmenter', () {
    test('extracts title and splits HTML paragraphs into clean lines', () {
      final article = ExamFeedArticle(
        id: 'a1',
        canonicalUrl: 'https://example.com/1',
        title: 'RBI Digital Rupee Expansion',
        rssSummary: 'Fallback summary.',
        fullContentHtml:
            '<article><p>First sentence here. Second sentence follows!</p><p>Third paragraph line.</p></article>',
        publishedAt: DateTime(2026, 12, 3),
        readTimeMins: 2,
        isRead: false,
        isBookmarked: false,
        readingProgress: 0,
        fullContentStatus: FullContentStatus.extracted,
        examId: 'bank_exams',
        relevanceScore: 90,
        syllabusTags: const ['Banking & Fintech'],
        isNoiseDemoted: false,
        sourceTitle: 'RBI',
        sourcePublisher: 'RBI',
        isOfficialGov: true,
        otherExamShortNames: const [],
      );

      final segments = TtsTextSegmenter.buildSegments(article);
      expect(segments.map((s) => s.text).toList(), [
        'RBI Digital Rupee Expansion',
        'First sentence here.',
        'Second sentence follows!',
        'Third paragraph line.',
      ]);
      expect(segments.every((s) => s.isSpeech), isTrue);
    });

    test('recognizes HTML tables as skippedBlock and filters boilerplate', () {
      final article = ExamFeedArticle(
        id: 'a_table',
        canonicalUrl: 'https://example.com/table',
        title: 'Repo Rate Snapshot',
        rssSummary: 'Fallback summary.',
        fullContentHtml: '''
          <article>
            <p>Intro paragraph.</p>
            <table>
              <tr><th>Policy</th><th>Rate</th></tr>
              <tr><td>Repo</td><td>6.50%</td></tr>
              <tr><td>SDF</td><td>6.25%</td></tr>
            </table>
            <p>Also read: Click here for more.</p>
            <p>Closing outlook.</p>
          </article>
        ''',
        publishedAt: DateTime(2026, 12, 6),
        readTimeMins: 2,
        isRead: false,
        isBookmarked: false,
        readingProgress: 0,
        fullContentStatus: FullContentStatus.extracted,
        examId: 'bank_exams',
        relevanceScore: 92,
        syllabusTags: const ['Economy & RBI'],
        isNoiseDemoted: false,
        sourceTitle: 'RBI',
        sourcePublisher: 'RBI',
        isOfficialGov: true,
        otherExamShortNames: const [],
      );

      final segments = TtsTextSegmenter.buildSegments(article);
      expect(segments, [
        const TtsSegment.speech('Repo Rate Snapshot'),
        const TtsSegment.speech('Intro paragraph.'),
        const TtsSegment.skipped(
          text: 'Data Table (3 rows × 2 cols) · Policy, Rate',
          skipReason: 'Table skipped in audio — tap Open Article to view',
        ),
        const TtsSegment.speech('Closing outlook.'),
      ]);
    });
  });

  group('TtsCubit', () {
    late _MockFeedRepository repo;
    late _FakeTtsEngine engine;

    setUp(() {
      repo = _MockFeedRepository();
      engine = _FakeTtsEngine();
      when(
        () => repo.saveTtsProgress(
          articleId: any(named: 'articleId'),
          segmentIndex: any(named: 'segmentIndex'),
          totalSegments: any(named: 'totalSegments'),
        ),
      ).thenAnswer((_) async {});
      when(() => repo.markRead(any(), isRead: any(named: 'isRead')))
          .thenAnswer((_) async {});
    });

    final resumeArticle = ExamFeedArticle(
      id: 'art_resume',
      canonicalUrl: 'https://example.com/resume',
      title: 'Title Line',
      rssSummary: 'Ignored',
      fullContentHtml: '<p>Line two. Line three.</p>',
      publishedAt: DateTime(2026, 12, 3),
      readTimeMins: 2,
      isRead: false,
      isBookmarked: false,
      readingProgress: 0,
      ttsSegmentIndex: 1,
      ttsTotalSegments: 3,
      fullContentStatus: FullContentStatus.extracted,
      examId: 'upsc_cse',
      relevanceScore: 88,
      syllabusTags: const ['Polity & Law'],
      isNoiseDemoted: false,
      sourceTitle: 'The Hindu',
      sourcePublisher: 'The Hindu',
      isOfficialGov: false,
      otherExamShortNames: const [],
    );

    blocTest<TtsCubit, TtsState>(
      'resumes from saved ttsSegmentIndex, supports seek, and marks read on finish',
      build: () => TtsCubit(repository: repo, engine: engine),
      act: (cubit) async {
        await cubit.playArticle(resumeArticle);
        // Simulate finishing line 1 -> advances to line 2
        engine.onCompleteCallback?.call();
        await Future<void>.delayed(const Duration(milliseconds: 10));
        // Simulate finishing final line 2 -> marks article read & resets progress
        engine.onCompleteCallback?.call();
        await Future<void>.delayed(const Duration(milliseconds: 10));
      },
      verify: (cubit) {
        expect(engine.spokenTexts, ['Line two.', 'Line three.']);
        expect(cubit.state.isPlaying, isFalse);
        verify(() => repo.markRead('art_resume', isRead: true)).called(1);
        verify(
          () => repo.saveTtsProgress(
            articleId: 'art_resume',
            segmentIndex: 0,
            totalSegments: 3,
          ),
        ).called(1);
      },
    );

    blocTest<TtsCubit, TtsState>(
      'skips table blocks in speech and informs user via statusNote',
      build: () => TtsCubit(repository: repo, engine: engine),
      act: (cubit) async {
        final tableArticle = ExamFeedArticle(
          id: 'art_table',
          canonicalUrl: 'https://example.com/t',
          title: 'Budget Summary',
          rssSummary: 'Summary',
          fullContentHtml:
              '<p>First point.</p><table><tr><th>Item</th></tr><tr><td>100</td></tr></table><p>Final point.</p>',
          publishedAt: DateTime(2026, 12, 6),
          readTimeMins: 2,
          isRead: false,
          isBookmarked: false,
          readingProgress: 0,
          fullContentStatus: FullContentStatus.extracted,
          examId: 'upsc_cse',
          relevanceScore: 90,
          syllabusTags: const ['Economy & RBI'],
          isNoiseDemoted: false,
          sourceTitle: 'PIB',
          sourcePublisher: 'PIB',
          isOfficialGov: true,
          otherExamShortNames: const [],
        );
        await cubit.playArticle(tableArticle);
        // Finish title -> moves to "First point."
        engine.onCompleteCallback?.call();
        await Future<void>.delayed(const Duration(milliseconds: 10));
        // Finish "First point." -> skips table and speaks "Final point."
        engine.onCompleteCallback?.call();
        await Future<void>.delayed(const Duration(milliseconds: 10));
      },
      verify: (cubit) {
        expect(engine.spokenTexts, [
          'Budget Summary',
          'First point.',
          'Final point.',
        ]);
        expect(
          cubit.state.statusNote,
          'Table skipped in audio — tap Open Article to view',
        );
      },
    );
  });

  group('resolveTtsWordSpan', () {
    test('snaps shifted offsets onto the spoken word using forward context', () {
      const line = 'India — the growth of the economy in 2026.';
      // Em-dash often shifts byte offsets by 2+ chars on some voices.
      final shiftedSecondThe = resolveTtsWordSpan(
        line: line,
        rawStart: 20,
        rawEnd: 23,
        spokenWord: 'the',
        previousEnd: 11,
      );
      expect(
        line.substring(shiftedSecondThe.start, shiftedSecondThe.end),
        'the',
      );
      expect(shiftedSecondThe.start, 22);
    });

    test('expands partial token range to whole word boundary', () {
      const line = 'Fiscal policy supports growth.';
      final span = resolveTtsWordSpan(
        line: line,
        rawStart: 0,
        rawEnd: 4,
        spokenWord: 'Fiscal',
      );
      expect(line.substring(span.start, span.end), 'Fiscal');
    });

    test('clears highlight instead of picking wrong word when unmatchable', () {
      const line = 'GDP grew 7% in Q2.';
      final span = resolveTtsWordSpan(
        line: line,
        rawStart: 0,
        rawEnd: 3,
        spokenWord: 'seven',
      );
      expect(span.start, 0);
      expect(span.end, 0);
    });
  });

  group('FlutterTtsEngine voice filtering and gender labels', () {
    test('excludes network/HD Online voices when local voices exist and labels gender',
        () {
      final raw = [
        {'name': 'en-in-x-end-network', 'locale': 'en-IN'},
        {'name': 'en-in-x-ena-local', 'locale': 'en-IN'},
        {'name': 'en-in-x-end-local', 'locale': 'en-IN'},
        {'name': 'en-us-x-iol-local', 'locale': 'en-US'},
        {'name': 'en-gb-x-gba-local', 'locale': 'en-GB'},
        {
          'name': 'en-in-custom-cloud',
          'locale': 'en-IN',
          'network_required': true,
        },
        {'name': 'hi-in-x-hia-local', 'locale': 'hi-IN'},
      ];

      final filtered = FlutterTtsEngine.filterAndFormatVoices(raw);

      expect(
        filtered.any((v) => v.name.contains('network')),
        isFalse,
      );
      expect(
        filtered.any((v) => v.name == 'en-in-custom-cloud'),
        isFalse,
      );
      expect(
        filtered.any((v) => v.locale == 'hi-IN'),
        isFalse,
      );
      expect(filtered.length, 4);
      expect(filtered[0].label, 'India · Voice 1 · Female (Natural)');
      expect(filtered[1].label, 'India · Voice 2 · Male (Natural)');
      expect(filtered[2].label, 'UK · Voice 1 · Female (Natural)');
      expect(filtered[3].label, 'US · Voice 1 · Male (Natural)');
    });
  });
}
