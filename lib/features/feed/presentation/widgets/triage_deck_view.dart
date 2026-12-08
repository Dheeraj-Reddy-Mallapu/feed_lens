import 'package:feed_lens/core/models/feed_models.dart';
import 'package:material_ui/material_ui.dart';

class TriageDeckView extends StatelessWidget {
  const TriageDeckView({
    super.key,
    required this.unreadArticles,
    required this.accentColor,
    required this.onOpenArticle,
    required this.onListen,
    required this.onMarkRead,
    required this.onToggleBookmark,
  });

  final List<ExamFeedArticle> unreadArticles;
  final Color accentColor;
  final ValueChanged<ExamFeedArticle> onOpenArticle;
  final ValueChanged<ExamFeedArticle> onListen;
  final ValueChanged<ExamFeedArticle> onMarkRead;
  final ValueChanged<ExamFeedArticle> onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (unreadArticles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.done_all_rounded, size: 56, color: accentColor),
              const SizedBox(height: 14),
              Text(
                'Inbox Zero for this Exam!',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You have triaged all unread items. Switch exams above or pull to refresh.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final current = unreadArticles.first;
    final next = unreadArticles.length > 1 ? unreadArticles[1] : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        children: [
          Text(
            'Morning Triage · ${unreadArticles.length} left · Swipe Left = Read',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (next != null)
                  Transform.scale(
                    scale: 0.94,
                    child: Opacity(
                      opacity: 0.45,
                      child: _DeckCardContent(
                        article: next,
                        accentColor: accentColor,
                      ),
                    ),
                  ),
                Dismissible(
                  key: ValueKey('triage-${current.id}'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => onMarkRead(current),
                  background: const SizedBox.shrink(),
                  secondaryBackground: _SwipeOverlay(
                    alignment: Alignment.centerRight,
                    icon: Icons.done_all_rounded,
                    label: 'READ',
                    color: accentColor,
                  ),
                  child: GestureDetector(
                    onTap: () => onOpenArticle(current),
                    child: _DeckCardContent(
                      article: current,
                      accentColor: accentColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => onToggleBookmark(current),
                icon: Icon(
                  current.isBookmarked
                      ? Icons.bookmark
                      : Icons.bookmark_add_outlined,
                ),
                label: Text(current.isBookmarked ? 'Saved' : 'Save'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: accentColor),
                onPressed: () => onListen(current),
                icon: const Icon(Icons.headphones_rounded),
                label: const Text('Listen'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => onMarkRead(current),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Mark Read'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeckCardContent extends StatelessWidget {
  const _DeckCardContent({
    required this.article,
    required this.accentColor,
  });

  final ExamFeedArticle article;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasImage = article.imageUrl != null && article.imageUrl!.isNotEmpty;

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasImage) ...[
            Positioned.fill(
              child: Image.network(
                article.imageUrl!,
                cacheWidth: 960,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.45, 1.0],
                    colors: theme.brightness == Brightness.dark
                        ? [
                            const Color(0xFF0F131D).withValues(alpha: 0.48),
                            const Color(0xFF0F131D).withValues(alpha: 0.72),
                            const Color(0xFF0F131D).withValues(alpha: 0.88),
                          ]
                        : [
                            scheme.surface.withValues(alpha: 0.48),
                            scheme.surface.withValues(alpha: 0.74),
                            scheme.surface.withValues(alpha: 0.88),
                          ],
                  ),
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        article.sourceTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  article.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                if (article.syllabusTags.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: article.syllabusTags.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final tag = article.syllabusTags[index];
                        return Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.11),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            tag,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accentColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      article.rssSummary,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.55,
                      ),
                    ),
                  ),
                ),
                const Divider(),
                Text(
                  'Tap card to read full text · ${article.readTimeMins} min read',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeOverlay extends StatelessWidget {
  const _SwipeOverlay({
    required this.alignment,
    required this.icon,
    required this.label,
    required this.color,
  });

  final Alignment alignment;
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
