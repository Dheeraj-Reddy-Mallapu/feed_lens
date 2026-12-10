import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:feed_lens/features/bookmarks/bloc/bookmarks_cubit.dart';
import 'package:feed_lens/features/bookmarks/presentation/tag_picker_sheet.dart';
import 'package:feed_lens/features/feed/presentation/widgets/article_card.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppCubit>().state;
    final activeExamId = appState.activeExamId;
    final accent = AppTheme.accentForExam(activeExamId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved for Revision'),
        actions: [
          IconButton(
            tooltip: 'Create & Manage Tags',
            icon: const Icon(Icons.new_label_outlined),
            onPressed: () =>
                showManageSavedTagsSheet(context, accentColor: accent),
          ),
        ],
      ),
      body: BlocBuilder<BookmarksCubit, BookmarksState>(
        builder: (context, state) {
          final hasFilters =
              state.filterExamId != null || state.filterTag != null;
          final activeExamName = appState.selectedExams
              .where((e) => e.id == state.filterExamId)
              .firstOrNull
              ?.shortName;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (appState.selectedExams.length > 1) ...[
                      _SavedMenuChip(
                        label: activeExamName ?? 'All Exams',
                        isSelected: state.filterExamId != null,
                        accent: accent,
                        items: [
                          (value: null, label: 'All Exams'),
                          for (final exam in appState.selectedExams)
                            (value: exam.id, label: exam.shortName),
                        ],
                        selectedValue: state.filterExamId,
                        onSelected: (val) =>
                            context.read<BookmarksCubit>().setExamFilter(val),
                      ),
                      const SizedBox(width: 8),
                    ],
                    _SavedMenuChip(
                      label: state.filterTag ?? 'All Tags',
                      isSelected: state.filterTag != null,
                      accent: accent,
                      items: [
                        (value: null, label: 'All Tags'),
                        for (final tag in state.availableTags)
                          (value: tag, label: tag),
                      ],
                      selectedValue: state.filterTag,
                      onSelected: (val) =>
                          context.read<BookmarksCubit>().setTagFilter(val),
                    ),
                    for (final customTag in state.customTags) ...[
                      const SizedBox(width: 8),
                      FilterChip(
                        avatar: Icon(
                          Icons.label_outline,
                          size: 15,
                          color: accent,
                        ),
                        label: Text(customTag),
                        selected: state.filterTag?.toLowerCase() ==
                            customTag.toLowerCase(),
                        selectedColor: accent.withValues(alpha: 0.18),
                        onSelected: (selected) {
                          context.read<BookmarksCubit>().setTagFilter(
                                selected ? customTag : null,
                              );
                        },
                      ),
                    ],
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 16),
                      label: const Text('New Tag'),
                      onPressed: () =>
                          showManageSavedTagsSheet(context, accentColor: accent),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.articles.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    hasFilters
                                        ? Icons.label_off_outlined
                                        : Icons.bookmark_border_rounded,
                                    size: 52,
                                    color: accent,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    hasFilters
                                        ? 'No saved articles for this filter'
                                        : 'No saved articles yet',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    hasFilters
                                        ? 'Try clearing filters or tag articles using the tag icon.'
                                        : 'Bookmark high-yield editorials and circulars to keep them offline for revision.',
                                    textAlign: TextAlign.center,
                                  ),
                                  if (hasFilters) ...[
                                    const SizedBox(height: 16),
                                    OutlinedButton(
                                      onPressed: () {
                                        final cubit =
                                            context.read<BookmarksCubit>();
                                        cubit.setExamFilter(null);
                                        cubit.setTagFilter(null);
                                      },
                                      child: const Text('Clear Filters'),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: state.articles.length,
                            itemBuilder: (context, index) {
                              final article = state.articles[index];
                              return ArticleCard(
                                article: article,
                                accentColor: accent,
                                onTap: () {
                                  context.push(
                                    '/article/${article.id}?examId=${activeExamId ?? article.examId}',
                                  );
                                },
                                onToggleRead: () {
                                  context.read<BookmarksCubit>().toggleRead(
                                        article.id,
                                        !article.isRead,
                                      );
                                },
                                onToggleBookmark: () {
                                  context
                                      .read<BookmarksCubit>()
                                      .removeBookmark(article.id);
                                },
                                onListen: () {
                                  context.read<TtsCubit>().playArticle(article);
                                },
                                onEditTags: () => showArticleTagPickerSheet(
                                  context,
                                  article: article,
                                  accentColor: accent,
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SavedMenuChip extends StatelessWidget {
  const _SavedMenuChip({
    required this.label,
    required this.isSelected,
    required this.accent,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final Color accent;
  final List<({String? value, String label})> items;
  final String? selectedValue;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const sentinelAll = '__ALL__';

    return Center(
      child: PopupMenuButton<String>(
        tooltip: label,
        onSelected: (raw) => onSelected(raw == sentinelAll ? null : raw),
        itemBuilder: (ctx) => items.map((item) {
          final checked = item.value == selectedValue;
          return PopupMenuItem<String>(
            value: item.value ?? sentinelAll,
            child: Row(
              children: [
                Icon(
                  checked ? Icons.check_circle : Icons.circle_outlined,
                  size: 17,
                  color: checked ? accent : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: checked ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        child: Container(
          height: 34,
          constraints: const BoxConstraints(maxWidth: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? accent.withValues(alpha: 0.18)
                : scheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? Colors.transparent : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.arrow_drop_down_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
