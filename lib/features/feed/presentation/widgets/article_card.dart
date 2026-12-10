import 'package:feed_lens/core/models/feed_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.accentColor,
    required this.onTap,
    required this.onToggleRead,
    required this.onToggleBookmark,
    this.onListen,
    this.onEditTags,
  });

  final ExamFeedArticle article;
  final Color accentColor;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onListen;
  final VoidCallback? onEditTags;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isRead = article.isRead;

    return Dismissible(
      key: ValueKey('article-${article.examId}-${article.id}'),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              isRead ? Icons.mark_email_unread_outlined : Icons.done_all,
              color: accentColor,
            ),
            const SizedBox(width: 8),
            Text(
              isRead ? 'Mark Unread' : 'Mark Read',
              style: TextStyle(color: accentColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              article.isBookmarked ? 'Remove Bookmark' : 'Save for Revision',
              style: TextStyle(
                color: Colors.amber.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              article.isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add,
              color: Colors.amber.shade800,
            ),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onToggleRead();
        } else {
          onToggleBookmark();
        }
        return false;
      },
      child: Opacity(
        opacity: isRead ? 0.66 : 1.0,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          article.sourceTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (article.isOfficialGov) ...[
                        const SizedBox(width: 6),
                        _MiniBadge(
                          label: 'OFFICIAL',
                          color: Colors.teal.shade700,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              article.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                            if (article.rssSummary.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                article.rssSummary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (article.imageUrl != null) ...[
                        const SizedBox(width: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            article.imageUrl!,
                            width: 76,
                            height: 76,
                            cacheWidth: 240,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final customTag in article.userTags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.45),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.label, size: 11, color: accentColor),
                              const SizedBox(width: 4),
                              Text(
                                customTag,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: accentColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      for (final tag in article.syllabusTags.take(2))
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tag,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (article.otherExamShortNames.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Also in ${article.otherExamShortNames.join(', ')}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '${_formatRelativeTime(article.publishedAt)} · ${article.readTimeMins} min read',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (isRead) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.check_circle,
                          size: 14,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Read',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (article.ttsSegmentIndex > 0 &&
                          article.ttsTotalSegments > 0) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.headphones_rounded,
                          size: 13,
                          color: accentColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${article.ttsSegmentIndex + 1}/${article.ttsTotalSegments}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ] else if (article.fullContentStatus ==
                          FullContentStatus.extracted) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.offline_pin_outlined,
                          size: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                      const Spacer(),
                      if (onListen != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: article.ttsSegmentIndex > 0
                              ? 'Resume Focus Audio'
                              : 'Listen in Focus Mode',
                          icon: Icon(
                            article.ttsSegmentIndex > 0
                                ? Icons.play_circle_outline_rounded
                                : Icons.headphones_outlined,
                            size: 20,
                            color:
                                article.ttsSegmentIndex > 0 ? accentColor : null,
                          ),
                          onPressed: onListen,
                        ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: isRead ? 'Mark unread' : 'Mark read',
                        icon: Icon(
                          isRead
                              ? Icons.mark_email_unread_outlined
                              : Icons.check_circle_outline,
                          size: 19,
                        ),
                        onPressed: onToggleRead,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: article.isBookmarked
                            ? 'Remove bookmark'
                            : 'Bookmark',
                        icon: Icon(
                          article.isBookmarked
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          size: 19,
                          color: article.isBookmarked ? accentColor : null,
                        ),
                        onPressed: onToggleBookmark,
                      ),
                      if (onEditTags != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Edit custom tags',
                          icon: Icon(
                            article.userTags.isEmpty
                                ? Icons.label_outline_rounded
                                : Icons.label_rounded,
                            size: 19,
                            color: article.userTags.isNotEmpty
                                ? accentColor
                                : null,
                          ),
                          onPressed: onEditTags,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatRelativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('dd MMM').format(date);
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 0.7),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
