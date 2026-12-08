import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:feed_lens/features/bookmarks/bloc/bookmarks_cubit.dart';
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
      ),
      body: BlocBuilder<BookmarksCubit, BookmarksState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    ChoiceChip(
                      label: const Text('All Exams'),
                      selected: state.filterExamId == null,
                      onSelected: (_) {
                        context.read<BookmarksCubit>().setExamFilter(null);
                      },
                    ),
                    for (final exam in appState.selectedExams) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(exam.shortName),
                        selected: state.filterExamId == exam.id,
                        onSelected: (_) {
                          context
                              .read<BookmarksCubit>()
                              .setExamFilter(exam.id);
                        },
                      ),
                    ],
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
                                    Icons.bookmark_border_rounded,
                                    size: 52,
                                    color: accent,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No saved articles yet',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Bookmark high-yield editorials and circulars to keep them offline for revision.',
                                    textAlign: TextAlign.center,
                                  ),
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
