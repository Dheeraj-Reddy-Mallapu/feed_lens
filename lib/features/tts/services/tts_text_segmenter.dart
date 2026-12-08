import 'package:equatable/equatable.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/network/html_table_sanitizer.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

enum TtsSegmentType { speech, skippedBlock }

class TtsSegment extends Equatable {
  const TtsSegment.speech(this.text)
      : type = TtsSegmentType.speech,
        skipReason = null;

  const TtsSegment.skipped({
    required this.text,
    required this.skipReason,
  }) : type = TtsSegmentType.skippedBlock;

  final TtsSegmentType type;
  final String text;
  final String? skipReason;

  bool get isSpeech => type == TtsSegmentType.speech;
  bool get isSkipped => type == TtsSegmentType.skippedBlock;

  @override
  List<Object?> get props => [type, text, skipReason];
}

class TtsTextSegmenter {
  static final _sentenceSplitRegex = RegExp(r'(?<=[.!?])\s+');
  static final _clauseSplitRegex = RegExp(r'(?<=[;:,])\s+');
  static final _pipeTableLineRegex = RegExp(r'^\s*\|.*\|\s*$');
  static final _boilerplateRegex = RegExp(
    r'^(also\s+read|read\s+more|read\s+also|follow\s+us\s+on|subscribe\s+to|download\s+(our\s+)?app|file\s+photo|photo\s+credit)\b',
    caseSensitive: false,
  );

  static List<TtsSegment> buildSegments(ExamFeedArticle article) {
    final segments = <TtsSegment>[];
    final cleanTitle = article.title.trim();
    if (cleanTitle.isNotEmpty) {
      segments.add(TtsSegment.speech(cleanTitle));
    }

    if (article.fullContentHtml != null &&
        article.fullContentHtml!.trim().isNotEmpty) {
      _extractFromHtml(article.fullContentHtml!, segments, cleanTitle);
    } else {
      _extractFromPlainText(article.rssSummary.trim(), segments, cleanTitle);
    }

    if (segments.isEmpty) {
      segments.add(const TtsSegment.speech('No readable text available.'));
    }
    return segments;
  }

  static void _extractFromHtml(
    String rawHtml,
    List<TtsSegment> out,
    String title,
  ) {
    final doc = html_parser.parse(rawHtml);
    final body = doc.body;
    if (body == null) return;

    void walk(dom.Element el) {
      final tag = el.localName?.toLowerCase() ?? '';

      if (tag == 'table') {
        if (HtmlTableSanitizer.isLayoutTable(el)) {
          for (final child in el.children) {
            walk(child);
          }
          return;
        }
        final summary = _describeTable(el);
        out.add(
          TtsSegment.skipped(
            text: summary,
            skipReason: 'Table skipped in audio — tap Open Article to view',
          ),
        );
        return; // Do not recurse into genuine data table cells
      }

      if (tag == 'pre') {
        out.add(
          const TtsSegment.skipped(
            text: 'Formatted Code / Data Block',
            skipReason: 'Formatted block skipped in audio',
          ),
        );
        return;
      }

      if (tag == 'p' ||
          tag == 'h1' ||
          tag == 'h2' ||
          tag == 'h3' ||
          tag == 'h4' ||
          tag == 'blockquote' ||
          tag == 'figcaption' ||
          tag == 'li') {
        // If a block wraps a nested table/pre/p, recurse instead of flattening it
        if (el.querySelector('table, pre') != null ||
            (tag == 'li' && el.querySelector('p') != null)) {
          for (final child in el.children) {
            walk(child);
          }
          return;
        }
        final text = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        _appendTextSentences(text, out, title);
        return;
      }

      for (final child in el.children) {
        walk(child);
      }
    }

    walk(body);

    // Fallback if HTML had bare text without block tags
    if (out.length <= (title.isNotEmpty ? 1 : 0)) {
      _extractFromPlainText(body.text, out, title);
    }
  }

  static String _describeTable(dom.Element table) {
    final parsed = HtmlTableSanitizer.parseDirectTable(table);
    final rows = parsed.rows;
    final maxCols = parsed.maxCols;

    final headers = rows
        .where((r) => r.isHeader)
        .expand((r) => r.cells)
        .where((t) => t.isNotEmpty)
        .take(3)
        .toList();

    final dims = rows.isNotEmpty && maxCols > 0
        ? ' (${rows.length} rows × $maxCols cols)'
        : '';
    if (headers.isNotEmpty) {
      return 'Data Table$dims · ${headers.join(', ')}';
    }
    return 'Data Table$dims';
  }

  static void _extractFromPlainText(
    String rawText,
    List<TtsSegment> out,
    String title,
  ) {
    final lines = rawText.split('\n');
    var pipeBuffer = <String>[];

    void flushPipeTable() {
      if (pipeBuffer.length >= 2) {
        out.add(
          TtsSegment.skipped(
            text: 'Data Table (${pipeBuffer.length} rows)',
            skipReason: 'Table skipped in audio — tap Open Article to view',
          ),
        );
      } else if (pipeBuffer.isNotEmpty) {
        _appendTextSentences(pipeBuffer.first, out, title);
      }
      pipeBuffer = [];
    }

    for (final line in lines) {
      if (_pipeTableLineRegex.hasMatch(line)) {
        pipeBuffer.add(line);
      } else {
        flushPipeTable();
        _appendTextSentences(line, out, title);
      }
    }
    flushPipeTable();
  }

  static void _appendTextSentences(
    String raw,
    List<TtsSegment> out,
    String title,
  ) {
    final normalized = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.length < 2) return;
    if (title.isNotEmpty && normalized.toLowerCase() == title.toLowerCase()) {
      return;
    }
    if (_boilerplateRegex.hasMatch(normalized)) return;

    for (final sentence in normalized.split(_sentenceSplitRegex)) {
      final s = sentence.trim();
      if (s.isEmpty || _boilerplateRegex.hasMatch(s)) continue;
      if (s.length <= 185) {
        out.add(TtsSegment.speech(s));
      } else {
        for (final wrapped in _wrapLongSentence(s)) {
          out.add(TtsSegment.speech(wrapped));
        }
      }
    }
  }

  static List<String> _wrapLongSentence(String sentence) {
    final parts = sentence.split(_clauseSplitRegex);
    final lines = <String>[];
    var current = StringBuffer();

    for (final part in parts) {
      final p = part.trim();
      if (p.isEmpty) continue;
      if (current.isEmpty) {
        current.write(p);
      } else if (current.length + p.length + 1 <= 170) {
        current.write(' $p');
      } else {
        lines.add(current.toString());
        current = StringBuffer(p);
      }
    }
    if (current.isNotEmpty) {
      lines.add(current.toString());
    }
    return lines;
  }
}
