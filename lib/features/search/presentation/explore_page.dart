import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:feed_lens/features/feed/presentation/widgets/article_card.dart';
import 'package:feed_lens/features/search/bloc/search_cubit.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.focusTrigger});

  final ValueListenable<int>? focusTrigger;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  static const Map<String, List<String>> _keywordsByExam = {
    'upsc_cse': [
      'Supreme Court',
      'Parliament',
      'Monetary Policy',
      'ISRO',
      'Ramsar',
      'Bilateral',
      'Finance Commission',
      'GDP',
      'NITI Aayog',
      'Climate',
    ],
    'bank_exams': [
      'RBI',
      'Repo Rate',
      'MPC',
      'SEBI',
      'NABARD',
      'UPI',
      'NBFC',
      'Inflation',
      'GDP',
      'Forex',
    ],
    'ssc_exams': [
      'Padma',
      'Appointed',
      'ISRO',
      'Military Exercise',
      'GI Tag',
      'Olympic',
      'Chief Justice',
      'Awards',
      'Summit',
      'Scheme',
    ],
    'state_pcs': [
      'High Court',
      'Governor',
      'Panchayat',
      'MSP',
      'Tiger Reserve',
      'Irrigation',
      'Cabinet',
      'Tribal',
      'Census',
      'Scheme',
    ],
    'defence_exams': [
      'DRDO',
      'ISRO',
      'Naval Exercise',
      'Air Force',
      'Missile',
      'Submarine',
      'Quad',
      'Indo-Pacific',
      'LAC',
      'Defence',
    ],
  };

  @override
  void initState() {
    super.initState();
    final existingQuery = context.read<SearchCubit>().state.query;
    if (existingQuery.isNotEmpty) {
      _controller.text = existingQuery;
    }
    widget.focusTrigger?.addListener(_focusSearchBar);
  }

  @override
  void didUpdateWidget(covariant ExplorePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusTrigger != widget.focusTrigger) {
      oldWidget.focusTrigger?.removeListener(_focusSearchBar);
      widget.focusTrigger?.addListener(_focusSearchBar);
    }
  }

  void _focusSearchBar() {
    if (!mounted) return;
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    widget.focusTrigger?.removeListener(_focusSearchBar);
    _searchFocusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppCubit>().state;
    final activeExam = appState.activeExam;
    final activeExamId = appState.activeExamId;
    final isCasualMode = appState.isCasualMode;
    final accent = AppTheme.accentForExam(activeExamId);
    final examKeywords = _keywordsByExam[activeExamId] ?? const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
      ),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SearchBar(
                  controller: _controller,
                  focusNode: _searchFocusNode,
                  hintText: isCasualMode
                      ? 'Search news, policies, economy, science...'
                      : 'Search articles, schemes, RBI circulars...',
                  leading: const Icon(Icons.search),
                  trailing: [
                    if (state.query.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          context
                              .read<SearchCubit>()
                              .search('', examId: activeExamId);
                        },
                      ),
                  ],
                  onChanged: (value) {
                    context
                        .read<SearchCubit>()
                        .search(value, examId: activeExamId);
                  },
                  onSubmitted: (value) {
                    context.read<SearchCubit>().saveQueryToHistory(value);
                  },
                ),
              ),
              if (state.query.isEmpty)
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (state.history.isNotEmpty) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Recent Searches',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                context.read<SearchCubit>().clearHistory();
                              },
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: state.history.map((term) {
                            return InputChip(
                              avatar: const Icon(Icons.history, size: 16),
                              label: Text(term),
                              onPressed: () {
                                _controller.text = term;
                                _controller.selection =
                                    TextSelection.fromPosition(
                                  TextPosition(offset: term.length),
                                );
                                context
                                    .read<SearchCubit>()
                                    .search(term, examId: activeExamId);
                              },
                              onDeleted: () {
                                context
                                    .read<SearchCubit>()
                                    .removeHistoryItem(term);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (!isCasualMode && examKeywords.isNotEmpty) ...[
                        Text(
                          '${activeExam?.shortName ?? 'Exam'} Keywords',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: examKeywords.map((topic) {
                            return ActionChip(
                              label: Text(topic),
                              onPressed: () {
                                _controller.text = topic;
                                _controller.selection =
                                    TextSelection.fromPosition(
                                  TextPosition(offset: topic.length),
                                );
                                context
                                    .read<SearchCubit>()
                                    .search(topic, examId: activeExamId);
                              },
                            );
                          }).toList(),
                        ),
                      ] else if (state.history.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: Center(
                            child: Text(
                              'Search your downloaded stories by topic, source, or keyword.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              else if (state.isSearching)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.results.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text('No matching downloaded articles found.'),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: state.results.length,
                    itemBuilder: (context, index) {
                      final article = state.results[index];
                      return ArticleCard(
                        article: article,
                        accentColor: accent,
                        onTap: () {
                          context.read<SearchCubit>().saveQueryToHistory();
                          context.push(
                            '/article/${article.id}?examId=${activeExamId ?? article.examId}',
                          );
                        },
                        onToggleRead: () =>
                            context.read<SearchCubit>().toggleRead(
                                  article.id,
                                  isRead: !article.isRead,
                                ),
                        onToggleBookmark: () =>
                            context.read<SearchCubit>().toggleBookmark(
                                  article.id,
                                  isBookmarked: !article.isBookmarked,
                                ),
                        onListen: () =>
                            context.read<TtsCubit>().playArticle(article),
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
