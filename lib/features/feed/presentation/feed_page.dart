import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:feed_lens/features/feed/bloc/feed_bloc.dart';
import 'package:feed_lens/features/feed/presentation/widgets/article_card.dart';
import 'package:feed_lens/features/feed/presentation/widgets/exam_switcher_bar.dart';
import 'package:feed_lens/features/feed/presentation/widgets/triage_deck_view.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocConsumer<AppCubit, AppState>(
      listenWhen: (prev, curr) => prev.activeExamId != curr.activeExamId,
      listener: (context, appState) {
        if (appState.activeExamId != null) {
          context.read<FeedBloc>().add(FeedExamChanged(appState.activeExamId!));
        }
      },
      builder: (context, appState) {
        final activeExam = appState.activeExam;
        final accent = AppTheme.accentForExam(activeExam?.id);

        return BlocConsumer<FeedBloc, FeedState>(
          listenWhen: (prev, curr) =>
              curr.syncMessage != null && curr.syncMessage != prev.syncMessage,
          listener: (context, feedState) {
            if (feedState.syncMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(feedState.syncMessage!),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          builder: (context, feedState) {
            return Scaffold(
              appBar: AppBar(
                title: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/branding/feedlens_logo.png',
                        width: 26,
                        height: 26,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(activeExam?.name ?? 'FeedLens'),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: feedState.isTriageMode
                        ? 'Switch to List View'
                        : 'Morning Triage Deck',
                    icon: Icon(
                      feedState.isTriageMode
                          ? Icons.view_agenda_outlined
                          : Icons.style_outlined,
                    ),
                    onPressed: () {
                      context
                          .read<FeedBloc>()
                          .add(const FeedTriageModeToggled());
                    },
                  ),
                  IconButton(
                    tooltip: 'Sync feeds',
                    icon: feedState.isSyncing
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accent,
                            ),
                          )
                        : const Icon(Icons.refresh),
                    onPressed: feedState.isSyncing
                        ? null
                        : () {
                            context.read<FeedBloc>().add(
                                  const FeedRefreshRequested(
                                    syncAllSelected: true,
                                  ),
                                );
                          },
                  ),
                ],
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (appState.selectedExams.length > 1)
                    ExamSwitcherBar(
                      exams: appState.selectedExams,
                      activeExamId: activeExam?.id,
                      onExamSelected: (examId) {
                        context.read<AppCubit>().switchExam(examId);
                      },
                    ),
                  _DailyBriefStrip(
                    stats: feedState.stats,
                    accent: accent,
                  ),
                  if (!feedState.isTriageMode)
                    _FilterBar(
                      feedState: feedState,
                      accent: accent,
                    ),
                  Expanded(
                    child: feedState.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : feedState.isTriageMode
                            ? TriageDeckView(
                                unreadArticles: feedState.unreadArticles,
                                accentColor: accent,
                                onOpenArticle: (article) {
                                  context.push(
                                    '/article/${article.id}?examId=${article.examId}',
                                  );
                                },
                                onListen: (article) {
                                  context
                                      .read<TtsCubit>()
                                      .playArticle(article);
                                },
                                onMarkRead: (article) {
                                  context.read<FeedBloc>().add(
                                        FeedArticleReadSet(
                                          articleId: article.id,
                                          isRead: true,
                                        ),
                                      );
                                },
                                onToggleBookmark: (article) {
                                  context.read<FeedBloc>().add(
                                        FeedArticleBookmarkSet(
                                          articleId: article.id,
                                          isBookmarked: !article.isBookmarked,
                                        ),
                                      );
                                },
                              )
                            : RefreshIndicator(
                                color: accent,
                                onRefresh: () async {
                                  context
                                      .read<FeedBloc>()
                                      .add(const FeedRefreshRequested());
                                },
                                child: feedState.articles.isEmpty
                                    ? ListView(
                                        children: [
                                          SizedBox(
                                            height: MediaQuery.of(context)
                                                    .size
                                                    .height *
                                                0.48,
                                              child: _EmptyFeedView(
                                                feedState: feedState,
                                                accent: accent,
                                                scheme: scheme,
                                                onSync: () {
                                                  context.read<FeedBloc>().add(
                                                        const FeedRefreshRequested(
                                                          syncAllSelected: true,
                                                        ),
                                                      );
                                                },
                                                onShowAll: () {
                                                  context.read<FeedBloc>().add(
                                                        const FeedFilterChanged(
                                                          unreadOnly: false,
                                                          clearSyllabusTag:
                                                              true,
                                                          clearSourceId: true,
                                                          clearSelectedDate:
                                                              true,
                                                        ),
                                                      );
                                                },
                                              ),
                                          ),
                                        ],
                                      )
                                    : ListView.builder(
                                        padding: const EdgeInsets.only(
                                          top: 4,
                                          bottom: 24,
                                        ),
                                        itemCount: feedState.articles.length,
                                        itemBuilder: (context, index) {
                                          final article =
                                              feedState.articles[index];
                                          final showDateHeaders =
                                              feedState.selectedDate == null &&
                                                  !feedState.sortByRelevance;
                                          final prev = index > 0
                                              ? feedState.articles[index - 1]
                                              : null;
                                          final showHeader = showDateHeaders &&
                                              (prev == null ||
                                                  !_isSameCalendarDay(
                                                    prev.publishedAt,
                                                    article.publishedAt,
                                                  ));
                                          final card = ArticleCard(
                                            article: article,
                                            accentColor: accent,
                                            onTap: () {
                                              context.push(
                                                '/article/${article.id}?examId=${article.examId}',
                                              );
                                            },
                                            onToggleRead: () {
                                              context.read<FeedBloc>().add(
                                                    FeedArticleReadSet(
                                                      articleId: article.id,
                                                      isRead: !article.isRead,
                                                    ),
                                                  );
                                            },
                                            onToggleBookmark: () {
                                              context.read<FeedBloc>().add(
                                                    FeedArticleBookmarkSet(
                                                      articleId: article.id,
                                                      isBookmarked:
                                                          !article.isBookmarked,
                                                    ),
                                                  );
                                            },
                                            onListen: () {
                                              context
                                                  .read<TtsCubit>()
                                                  .playArticle(article);
                                            },
                                          );
                                          if (!showHeader) return card;
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _DateGroupHeader(
                                                date: article.publishedAt,
                                                accent: accent,
                                              ),
                                              card,
                                            ],
                                          );
                                        },
                                      ),
                              ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _DailyBriefStrip extends StatelessWidget {
  const _DailyBriefStrip({
    required this.stats,
    required this.accent,
  });

  final dynamic stats;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unreadToday =
        ((stats.totalToday as int) - (stats.readToday as int)).clamp(0, 999);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(Icons.bolt_rounded, color: accent, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Today: ${stats.readToday}/${stats.totalToday} read · $unreadToday unread · ~${stats.estimatedMinutesLeft}m left',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.feedState,
    required this.accent,
  });

  final FeedState feedState;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final selectedDate = feedState.selectedDate;
    final isTodaySelected =
        selectedDate != null && _isSameCalendarDay(selectedDate, now);
    final isCustomDateSelected = selectedDate != null && !isTodaySelected;
    final selectedSourceTitle = feedState.availableSources
        .where((s) => s.id == feedState.selectedSourceId)
        .firstOrNull
        ?.title;

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          FilterChip(
            label: const Text('Today'),
            selected: isTodaySelected,
            selectedColor: accent.withValues(alpha: 0.18),
            onSelected: (val) {
              if (val) {
                context.read<FeedBloc>().add(
                      FeedFilterChanged(
                        selectedDate: DateTime(now.year, now.month, now.day),
                      ),
                    );
              } else {
                context.read<FeedBloc>().add(
                      const FeedFilterChanged(clearSelectedDate: true),
                    );
              }
            },
          ),
          const SizedBox(width: 8),
          if (isCustomDateSelected)
            InputChip(
              avatar: const Icon(Icons.event, size: 16),
              label: Text(DateFormat('d MMM').format(selectedDate)),
              selected: true,
              selectedColor: accent.withValues(alpha: 0.18),
              onPressed: () => _pickDate(context, selectedDate),
              onDeleted: () {
                context.read<FeedBloc>().add(
                      const FeedFilterChanged(clearSelectedDate: true),
                    );
              },
            )
          else
            ActionChip(
              avatar: const Icon(Icons.calendar_today_outlined, size: 15),
              label: const Text('Date'),
              onPressed: () => _pickDate(context, selectedDate),
            ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Unread'),
            selected: feedState.unreadOnly,
            selectedColor: accent.withValues(alpha: 0.18),
            onSelected: (val) {
              context.read<FeedBloc>().add(FeedFilterChanged(unreadOnly: val));
            },
          ),
          if (feedState.availableTags.isNotEmpty) ...[
            const SizedBox(width: 8),
            _DropdownFilterChip(
              label: feedState.selectedSyllabusTag ?? 'Topics',
              isSelected: feedState.selectedSyllabusTag != null,
              accent: accent,
              items: [
                const _DropdownFilterItem(value: null, label: 'All Topics'),
                for (final tag in feedState.availableTags)
                  _DropdownFilterItem(value: tag, label: tag),
              ],
              selectedValue: feedState.selectedSyllabusTag,
              onSelected: (val) {
                context.read<FeedBloc>().add(
                      FeedFilterChanged(
                        syllabusTag: val,
                        clearSyllabusTag: val == null,
                      ),
                    );
              },
            ),
          ],
          if (feedState.availableSources.isNotEmpty) ...[
            const SizedBox(width: 8),
            _DropdownFilterChip(
              label: selectedSourceTitle ?? 'Sources',
              isSelected: feedState.selectedSourceId != null,
              accent: accent,
              items: [
                const _DropdownFilterItem(value: null, label: 'All Sources'),
                for (final src in feedState.availableSources)
                  _DropdownFilterItem(value: src.id, label: src.title),
              ],
              selectedValue: feedState.selectedSourceId,
              onSelected: (val) {
                context.read<FeedBloc>().add(
                      FeedFilterChanged(
                        sourceId: val,
                        clearSourceId: val == null,
                      ),
                    );
              },
            ),
          ],
          const SizedBox(width: 8),
          Tooltip(
            message:
                'Hides intraday stock tips, tabloid/astrology gossip & fantasy sports',
            child: FilterChip(
              label: const Text('Clean Feed'),
              selected: feedState.hideNoise,
              selectedColor: accent.withValues(alpha: 0.18),
              onSelected: (val) {
                context.read<FeedBloc>().add(FeedFilterChanged(hideNoise: val));
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, DateTime? current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2024),
      lastDate: now.add(const Duration(days: 1)),
    );
    if (picked != null && context.mounted) {
      context.read<FeedBloc>().add(FeedFilterChanged(selectedDate: picked));
    }
  }
}

class _DropdownFilterItem {
  const _DropdownFilterItem({required this.value, required this.label});
  final String? value;
  final String label;
}

class _DropdownFilterChip extends StatelessWidget {
  const _DropdownFilterChip({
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
  final List<_DropdownFilterItem> items;
  final String? selectedValue;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sentinelAll = '__ALL__';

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

class _DateGroupHeader extends StatelessWidget {
  const _DateGroupHeader({
    required this.date,
    required this.accent,
  });

  final DateTime date;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final String label;
    if (_isSameCalendarDay(date, now)) {
      label = 'Today · ${DateFormat('d MMM').format(date)}';
    } else if (_isSameCalendarDay(date, yesterday)) {
      label = 'Yesterday · ${DateFormat('d MMM').format(date)}';
    } else {
      label = DateFormat('EEE, d MMM').format(date);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

bool _isSameCalendarDay(DateTime a, DateTime b) {
  final la = a.toLocal();
  final lb = b.toLocal();
  return la.year == lb.year && la.month == lb.month && la.day == lb.day;
}

class _EmptyFeedView extends StatelessWidget {
  const _EmptyFeedView({
    required this.feedState,
    required this.accent,
    required this.scheme,
    required this.onSync,
    required this.onShowAll,
  });

  final FeedState feedState;
  final Color accent;
  final ColorScheme scheme;
  final VoidCallback onSync;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final hasActiveFilter = feedState.unreadOnly ||
        feedState.selectedDate != null ||
        feedState.selectedSyllabusTag != null ||
        feedState.selectedSourceId != null;
    final dateStr = feedState.selectedDate != null
        ? DateFormat('d MMM').format(feedState.selectedDate!)
        : null;
    final title = dateStr != null
        ? 'No articles for $dateStr'
        : (hasActiveFilter
            ? 'All caught up for this filter!'
            : 'No articles synced yet');
    final subtitle = dateStr != null
        ? 'Feeds may not have published yet for this day, or try syncing.'
        : (hasActiveFilter
            ? 'Clear active filters or sync to fetch fresh news.'
            : 'Tap Sync Feeds to download the latest articles from your sources.');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasActiveFilter
                  ? Icons.event_note_outlined
                  : Icons.rss_feed_rounded,
              size: 52,
              color: accent,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  onPressed: feedState.isSyncing ? null : onSync,
                  icon: const Icon(Icons.refresh),
                  label: Text(feedState.isSyncing ? 'Syncing...' : 'Sync Feeds'),
                ),
                if (hasActiveFilter)
                  OutlinedButton(
                    onPressed: onShowAll,
                    child: const Text('Clear Filters'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
