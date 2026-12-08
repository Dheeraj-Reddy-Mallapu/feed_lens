import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

/// Represents a direct row extracted from a single HTML `<table>` element
/// without descending into nested child tables.
class HtmlTableRowData {
  const HtmlTableRowData({
    required this.isHeader,
    required this.cells,
  });

  final bool isHeader;
  final List<String> cells;
}

/// Utilities for distinguishing layout wrapper `<table>` tags (common on
/// government press-release portals) from genuine tabular data, unwrapping
/// layout wrappers, and extracting direct cells safely.
class HtmlTableSanitizer {
  HtmlTableSanitizer._();

  static final RegExp _tableTagRegex = RegExp(r'<table\b', caseSensitive: false);
  static final RegExp _wsRegex = RegExp(r'\s+');
  static const Set<String> _blockTags = {
    'p',
    'div',
    'table',
    'ul',
    'ol',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'blockquote',
    'pre',
    'section',
    'article',
  };

  /// Extracts direct `<tr>` elements belonging to [table] without matching rows
  /// inside nested descendant `<table>` elements.
  static List<dom.Element> extractDirectRows(dom.Element table) {
    final rows = <dom.Element>[];
    for (final child in table.children) {
      final tag = child.localName?.toLowerCase();
      if (tag == 'tr') {
        rows.add(child);
      } else if (tag == 'thead' || tag == 'tbody' || tag == 'tfoot') {
        for (final grandChild in child.children) {
          if (grandChild.localName?.toLowerCase() == 'tr') {
            rows.add(grandChild);
          }
        }
      }
    }
    return rows;
  }

  /// Extracts direct `<th>` / `<td>` cell elements of a [row] element.
  static List<dom.Element> extractDirectCellElements(dom.Element row) {
    return row.children
        .where((c) {
          final tag = c.localName?.toLowerCase();
          return tag == 'th' || tag == 'td';
        })
        .toList(growable: false);
  }

  /// Extracts clean, structured direct rows from [table] for display or TTS.
  static ({List<HtmlTableRowData> rows, int maxCols}) parseDirectTable(
    dom.Element table,
  ) {
    final rawRows = extractDirectRows(table);
    final parsed = <HtmlTableRowData>[];
    var maxCols = 0;

    for (var i = 0; i < rawRows.length; i++) {
      final row = rawRows[i];
      final cellEls = extractDirectCellElements(row);
      if (cellEls.isEmpty) continue;

      final cells = cellEls
          .map((c) => c.text.replaceAll(_wsRegex, ' ').trim())
          .toList(growable: false);
      if (cells.length > maxCols) {
        maxCols = cells.length;
      }

      final hasTh =
          cellEls.any((c) => c.localName?.toLowerCase() == 'th');
      final inThead = row.parent?.localName?.toLowerCase() == 'thead';
      parsed.add(
        HtmlTableRowData(
          isHeader: hasTh || (i == 0 && inThead),
          cells: cells,
        ),
      );
    }

    return (rows: parsed, maxCols: maxCols);
  }

  /// Returns `true` if [table] is a layout/page-wrapper table rather than a
  /// data table (e.g. it wraps nested tables, or is a single-cell / single-col
  /// prose container).
  static bool isLayoutTable(dom.Element table) {
    if (table.querySelector('table') != null) {
      return true;
    }

    final rawRows = extractDirectRows(table);
    if (rawRows.isEmpty) return true;

    var maxCols = 0;
    var hasBlockContent = false;
    var longestCellLen = 0;

    for (final row in rawRows) {
      final cellEls = extractDirectCellElements(row);
      if (cellEls.length > maxCols) {
        maxCols = cellEls.length;
      }
      for (final cell in cellEls) {
        if (cell.querySelector('p, div, ul, ol, h1, h2, h3, h4, blockquote') !=
            null) {
          hasBlockContent = true;
        }
        final len = cell.text.replaceAll(_wsRegex, ' ').trim().length;
        if (len > longestCellLen) {
          longestCellLen = len;
        }
      }
    }

    if (maxCols == 0) return true;
    if (maxCols == 1 &&
        (rawRows.length <= 1 || hasBlockContent || longestCellLen > 200)) {
      return true;
    }
    if (rawRows.length <= 2 && hasBlockContent && longestCellLen > 400) {
      return true;
    }
    return false;
  }

  /// Unwraps any layout wrapper `<table>` elements inside [root] in place,
  /// preserving paragraph prose and inner genuine data tables in exact order.
  static void unwrapLayoutTables(dom.Element root) {
    for (var pass = 0; pass < 12; pass++) {
      final layoutTables = root
          .querySelectorAll('table')
          .where(isLayoutTable)
          .toList(growable: false);
      if (layoutTables.isEmpty) break;

      var changed = false;
      for (final table in layoutTables) {
        if (table.parent == null) continue;
        _unwrapSingleTable(table);
        changed = true;
      }
      if (!changed) break;
    }
  }

  /// Convenience wrapper that unwraps layout tables in an HTML string only
  /// when `<table` appears in [html].
  static String unwrapLayoutTablesInHtml(String html) {
    if (!_tableTagRegex.hasMatch(html)) return html;
    final fragment = html_parser.parseFragment(html);
    final wrapper = dom.Element.tag('div');
    wrapper.nodes.addAll(fragment.nodes.toList(growable: false));
    unwrapLayoutTables(wrapper);
    return wrapper.innerHtml;
  }

  static void _unwrapSingleTable(dom.Element table) {
    final parent = table.parent;
    if (parent == null) return;

    final container = dom.Element.tag('div');
    final directRows = extractDirectRows(table);
    for (final row in directRows) {
      final cells = extractDirectCellElements(row);
      for (final cell in cells) {
        _appendCellContents(cell, container);
      }
    }

    final idx = parent.nodes.indexOf(table);
    if (idx < 0) return;
    if (container.nodes.isEmpty) {
      table.remove();
      return;
    }
    final replacementNodes = container.nodes.toList(growable: false);
    for (var i = 0; i < replacementNodes.length; i++) {
      parent.nodes.insert(idx + i, replacementNodes[i]);
    }
    table.remove();
  }

  static void _appendCellContents(dom.Element cell, dom.Element target) {
    final inlineBuffer = <dom.Node>[];

    void flushInlineBuffer() {
      if (inlineBuffer.isEmpty) return;
      final hasMeaningfulContent = inlineBuffer.any((node) {
        if (node is dom.Text) return node.text.trim().isNotEmpty;
        if (node is dom.Element) {
          return node.text.trim().isNotEmpty ||
              node.localName?.toLowerCase() == 'img';
        }
        return false;
      });
      if (hasMeaningfulContent) {
        final p = dom.Element.tag('p');
        for (final node in inlineBuffer) {
          p.append(node);
        }
        target.append(p);
      }
      inlineBuffer.clear();
    }

    for (final node in cell.nodes.toList(growable: false)) {
      final tag = node is dom.Element ? node.localName?.toLowerCase() : null;
      if (tag != null && _blockTags.contains(tag)) {
        flushInlineBuffer();
        target.append(node);
      } else {
        inlineBuffer.add(node);
      }
    }
    flushInlineBuffer();
  }
}
