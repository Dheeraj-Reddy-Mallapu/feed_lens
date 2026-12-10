import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/features/bookmarks/bloc/bookmarks_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet to create custom tags and attach/remove tags on [article].
Future<void> showArticleTagPickerSheet(
  BuildContext context, {
  required ExamFeedArticle article,
  required Color accentColor,
}) async {
  final bookmarksCubit = context.read<BookmarksCubit>();
  final initialSelected = {...article.userTags};

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetCtx) {
      return _TagPickerSheetContent(
        article: article,
        accentColor: accentColor,
        initialSelected: initialSelected,
        bookmarksCubit: bookmarksCubit,
      );
    },
  );
}

class _TagPickerSheetContent extends StatefulWidget {
  const _TagPickerSheetContent({
    required this.article,
    required this.accentColor,
    required this.initialSelected,
    required this.bookmarksCubit,
  });

  final ExamFeedArticle article;
  final Color accentColor;
  final Set<String> initialSelected;
  final BookmarksCubit bookmarksCubit;

  @override
  State<_TagPickerSheetContent> createState() => _TagPickerSheetContentState();
}

class _TagPickerSheetContentState extends State<_TagPickerSheetContent> {
  final TextEditingController _controller = TextEditingController();
  late final Set<String> _selected = {...widget.initialSelected};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addNewTag() async {
    final raw = _controller.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (raw.isEmpty) return;
    await widget.bookmarksCubit.createCustomTag(raw);
    if (!mounted) return;
    setState(() {
      _selected.add(raw);
      _controller.clear();
    });
  }

  Future<void> _saveAndClose() async {
    await widget.bookmarksCubit.assignUserTags(
      widget.article.id,
      _selected.toList(),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: BlocBuilder<BookmarksCubit, BookmarksState>(
        bloc: widget.bookmarksCubit,
        builder: (context, state) {
          final suggestions = <String>[
            ...state.customTags,
            for (final auto in widget.article.syllabusTags)
              if (!state.customTags
                  .any((t) => t.toLowerCase() == auto.toLowerCase()))
                auto,
            for (final sel in _selected)
              if (!state.customTags
                      .any((t) => t.toLowerCase() == sel.toLowerCase()) &&
                  !widget.article.syllabusTags
                      .any((t) => t.toLowerCase() == sel.toLowerCase()))
                sel,
          ];

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tag for Revision',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.article.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'Create tag (e.g. Budget 2026)',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _addNewTag(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed: _addNewTag,
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (suggestions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No custom tags yet. Type a name above to create your first tag.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: suggestions.map((tag) {
                        final isSelected = _selected.any(
                          (s) => s.toLowerCase() == tag.toLowerCase(),
                        );
                        return FilterChip(
                          label: Text(tag),
                          selected: isSelected,
                          selectedColor:
                              widget.accentColor.withValues(alpha: 0.18),
                          onSelected: (val) {
                            setState(() {
                              _selected.removeWhere(
                                (s) => s.toLowerCase() == tag.toLowerCase(),
                              );
                              if (val) _selected.add(tag);
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: widget.accentColor,
                ),
                onPressed: _saveAndClose,
                child: const Text('Save Tags'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Opens a sheet to create or delete custom saved tags globally.
Future<void> showManageSavedTagsSheet(
  BuildContext context, {
  required Color accentColor,
}) async {
  final bookmarksCubit = context.read<BookmarksCubit>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ManageTagsSheet(
      bookmarksCubit: bookmarksCubit,
      accentColor: accentColor,
    ),
  );
}

class _ManageTagsSheet extends StatefulWidget {
  const _ManageTagsSheet({
    required this.bookmarksCubit,
    required this.accentColor,
  });

  final BookmarksCubit bookmarksCubit;
  final Color accentColor;

  @override
  State<_ManageTagsSheet> createState() => _ManageTagsSheetState();
}

class _ManageTagsSheetState extends State<_ManageTagsSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _createTag() async {
    final text = _controller.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) return;
    await widget.bookmarksCubit.createCustomTag(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + bottomInset),
      child: BlocBuilder<BookmarksCubit, BookmarksState>(
        bloc: widget.bookmarksCubit,
        builder: (context, state) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Custom Revision Tags',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Create custom tags like "Budget 2026" or "Mains Quotes" to group and filter saved articles across topics.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'New tag name...',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _createTag(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.accentColor,
                    ),
                    onPressed: _createTag,
                    child: const Text('Create'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (state.customTags.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'No custom tags created yet.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: state.customTags.map((tag) {
                        return InputChip(
                          avatar: Icon(
                            Icons.label_outline,
                            size: 16,
                            color: widget.accentColor,
                          ),
                          label: Text(tag),
                          onDeleted: () =>
                              widget.bookmarksCubit.deleteCustomTag(tag),
                        );
                      }).toList(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
