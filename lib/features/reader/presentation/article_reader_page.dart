import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/network/html_table_sanitizer.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/ask_ai_service.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:feed_lens/features/bookmarks/presentation/tag_picker_sheet.dart';
import 'package:feed_lens/features/reader/bloc/reader_bloc.dart';
import 'package:feed_lens/features/tts/bloc/tts_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:go_router/go_router.dart';
import 'package:html/dom.dart' as dom;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class ArticleReaderPage extends StatelessWidget {
  const ArticleReaderPage({
    super.key,
    required this.articleId,
    required this.examId,
  });

  final String articleId;
  final String examId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ReaderBloc(
        repository: context.read<FeedRepository>(),
      )..add(ReaderStarted(articleId: articleId, examId: examId)),
      child: const _ArticleReaderView(),
    );
  }
}

class _ArticleReaderView extends StatefulWidget {
  const _ArticleReaderView();

  @override
  State<_ArticleReaderView> createState() => _ArticleReaderViewState();
}

class _ArticleReaderViewState extends State<_ArticleReaderView> {
  final ScrollController _scrollController = ScrollController();
  String? _cachedRawHtml;
  String? _cachedPreparedHtml;

  String _prepareHtml(String rawHtml) {
    if (identical(_cachedRawHtml, rawHtml) || _cachedRawHtml == rawHtml) {
      return _cachedPreparedHtml ?? rawHtml;
    }
    _cachedRawHtml = rawHtml;
    _cachedPreparedHtml = HtmlTableSanitizer.unwrapLayoutTablesInHtml(rawHtml);
    return _cachedPreparedHtml!;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) return;
    final progress = (_scrollController.offset / maxExtent).clamp(0.0, 1.0);
    final autoMarkRead =
        context.read<AppCubit>().state.readerPreferences.autoMarkReadOnScroll;
    context.read<ReaderBloc>().add(
          ReaderScrollProgressReported(
            progress: progress,
            autoMarkReadEnabled: autoMarkRead,
          ),
        );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppState>(
      builder: (context, appState) {
        final prefs = appState.readerPreferences;
        final palette = _ReaderPalette.from(prefs.surfaceTheme);

        return BlocBuilder<ReaderBloc, ReaderState>(
          builder: (context, readerState) {
            final article = readerState.article;
            final accent =
                AppTheme.accentForExam(readerState.activeLensExamId);

            if (article == null) {
              return Scaffold(
                backgroundColor: palette.background,
                appBar: AppBar(backgroundColor: palette.background),
                body: const Center(child: CircularProgressIndicator()),
              );
            }

            final fontFamily = prefs.fontStyle == ReaderFontStyle.serif
                ? 'serif'
                : 'sans-serif';

            return Scaffold(
              backgroundColor: palette.background,
              appBar: AppBar(
                backgroundColor: palette.background,
                foregroundColor: palette.text,
                actions: [
                  IconButton(
                    tooltip: article.ttsSegmentIndex > 0
                        ? 'Resume Focus Audio'
                        : 'Listen in Focus Mode',
                    icon: Icon(
                      article.ttsSegmentIndex > 0
                          ? Icons.play_circle_outline_rounded
                          : Icons.headphones_outlined,
                    ),
                    onPressed: () {
                      context.read<TtsCubit>().playArticle(article);
                    },
                  ),
                  IconButton(
                    tooltip: article.isRead ? 'Mark Unread' : 'Mark Read',
                    icon: Icon(
                      article.isRead
                          ? Icons.mark_email_unread_outlined
                          : Icons.check_circle_outline,
                    ),
                    onPressed: () {
                      context.read<ReaderBloc>().add(const ReaderReadToggled());
                    },
                  ),
                  IconButton(
                    tooltip: article.isBookmarked ? 'Remove Bookmark' : 'Save',
                    icon: Icon(
                      article.isBookmarked
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: article.isBookmarked ? accent : null,
                    ),
                    onPressed: () {
                      context
                          .read<ReaderBloc>()
                          .add(const ReaderBookmarkToggled());
                    },
                  ),
                  if (article.isBookmarked)
                    IconButton(
                      tooltip: 'Tags',
                      icon: Icon(
                        article.userTags.isEmpty
                            ? Icons.label_outline_rounded
                            : Icons.label_rounded,
                        color: article.userTags.isNotEmpty ? accent : null,
                      ),
                      onPressed: () => showArticleTagPickerSheet(
                        context,
                        article: article,
                        accentColor: accent,
                      ),
                    ),
                  IconButton(
                    tooltip: 'Typography & Theme',
                    icon: const Icon(Icons.text_fields_rounded),
                    onPressed: () => _showTypographySheet(context, prefs),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'webview') {
                        final encodedUrl =
                            Uri.encodeComponent(article.canonicalUrl);
                        final encodedTitle = Uri.encodeComponent(article.title);
                        context.push(
                          '/webview?url=$encodedUrl&title=$encodedTitle',
                        );
                      } else if (value == 'external') {
                        final uri = Uri.tryParse(article.canonicalUrl);
                        if (uri != null) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      } else if (value == 'reextract') {
                        context
                            .read<ReaderBloc>()
                            .add(const ReaderRefreshFullTextRequested());
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'webview',
                        child: Text('Open in In-App Browser'),
                      ),
                      PopupMenuItem(
                        value: 'external',
                        child: Text('Open in Default Browser'),
                      ),
                      PopupMenuItem(
                        value: 'reextract',
                        child: Text('Reload Reading Mode'),
                      ),
                    ],
                  ),
                ],
              ),
              body: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          article.sourceTitle,
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (article.isOfficialGov)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.teal.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'OFFICIAL GOV',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.teal,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    article.title,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: palette.text,
                      fontSize: prefs.fontSize + 7,
                      fontWeight: FontWeight.w800,
                      height: 1.24,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    [
                      if (article.author != null && article.author!.isNotEmpty)
                        article.author!,
                      DateFormat('dd MMM yyyy, hh:mm a')
                          .format(article.publishedAt),
                      '${article.readTimeMins} min read',
                    ].join(' · '),
                    style: TextStyle(
                      color: palette.mutedText,
                      fontSize: 12.5,
                    ),
                  ),
                  if (article.imageUrl != null) ...[
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        article.imageUrl!,
                        cacheWidth: 1080,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  if (readerState.isExtractingContent)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Loading distraction-free reading mode...',
                            style: TextStyle(
                              color: palette.mutedText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (article.fullContentStatus == FullContentStatus.paywalled)
                    _PaywallNoticeCard(
                      article: article,
                      accent: accent,
                      freeAlternatives: readerState.freeOfficialAlternatives,
                    ),
                  if (article.fullContentHtml != null &&
                      article.fullContentHtml!.isNotEmpty)
                    HtmlWidget(
                      _prepareHtml(article.fullContentHtml!),
                      textStyle: TextStyle(
                        fontFamily: fontFamily,
                        color: palette.text,
                        fontSize: prefs.fontSize,
                        height: prefs.lineHeight,
                      ),
                      customWidgetBuilder: (element) =>
                          _buildFormattedHtmlBlock(
                        element: element,
                        palette: palette,
                        accent: accent,
                        fontFamily: fontFamily,
                        fontSize: prefs.fontSize,
                        lineHeight: prefs.lineHeight,
                      ),
                      onTapUrl: (url) async {
                        final uri = Uri.tryParse(url);
                        if (uri != null) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                        return true;
                      },
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.rssSummary,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            color: palette.text,
                            fontSize: prefs.fontSize,
                            height: prefs.lineHeight,
                          ),
                        ),
                        if (article.fullContentStatus !=
                            FullContentStatus.paywalled) ...[
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () {
                              final encodedUrl =
                                  Uri.encodeComponent(article.canonicalUrl);
                              final encodedTitle =
                                  Uri.encodeComponent(article.title);
                              context.push(
                                '/webview?url=$encodedUrl&title=$encodedTitle',
                              );
                            },
                            icon: const Icon(Icons.public),
                            label: const Text('Read Full Story on Publisher Site'),
                          ),
                        ],
                      ],
                    ),
                  const SizedBox(height: 28),
                  _ExamLensBottomSection(
                    article: article,
                    activeLensExamId: readerState.activeLensExamId,
                    exams: appState.selectedExams,
                    relatedReadArticles: readerState.relatedReadArticles,
                    accent: accent,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showTypographySheet(BuildContext context, ReaderPreferences prefs) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final current =
                this.context.read<AppCubit>().state.readerPreferences;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reader Appearance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<ReaderSurfaceTheme>(
                    segments: ReaderSurfaceTheme.values
                        .map(
                          (t) => ButtonSegment(
                            value: t,
                            label: Text(t.label),
                          ),
                        )
                        .toList(),
                    selected: {current.surfaceTheme},
                    onSelectionChanged: (sel) {
                      this.context.read<AppCubit>().updateReaderPreferences(
                            current.copyWith(surfaceTheme: sel.first),
                          );
                      setModalState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ReaderFontStyle>(
                    segments: ReaderFontStyle.values
                        .map(
                          (f) => ButtonSegment(
                            value: f,
                            label: Text(f.label),
                          ),
                        )
                        .toList(),
                    selected: {current.fontStyle},
                    onSelectionChanged: (sel) {
                      this.context.read<AppCubit>().updateReaderPreferences(
                            current.copyWith(fontStyle: sel.first),
                          );
                      setModalState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Font Size'),
                      Expanded(
                        child: Slider(
                          min: 14,
                          max: 24,
                          divisions: 10,
                          value: current.fontSize,
                          label: current.fontSize.toStringAsFixed(0),
                          onChanged: (v) {
                            this
                                .context
                                .read<AppCubit>()
                                .updateReaderPreferences(
                                  current.copyWith(fontSize: v),
                                );
                            setModalState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Auto-mark read when scrolled'),
                    value: current.autoMarkReadOnScroll,
                    onChanged: (v) {
                      this.context.read<AppCubit>().updateReaderPreferences(
                            current.copyWith(autoMarkReadOnScroll: v),
                          );
                      setModalState(() {});
                    },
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

class _PaywallNoticeCard extends StatelessWidget {
  const _PaywallNoticeCard({
    required this.article,
    required this.accent,
    required this.freeAlternatives,
  });

  final ExamFeedArticle article;
  final Color accent;
  final List<ExamFeedArticle> freeAlternatives;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline, size: 18, color: Colors.amber.shade900),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Subscriber-Only Article Detected',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.amber.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'This article is for subscribers only. Showing the article preview below. If you have a subscription, sign in once using the In-App Browser.',
            style: TextStyle(fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () {
                  final encodedUrl = Uri.encodeComponent(article.canonicalUrl);
                  final encodedTitle = Uri.encodeComponent(article.title);
                  context.push('/webview?url=$encodedUrl&title=$encodedTitle');
                },
                icon: const Icon(Icons.login, size: 16),
                label: const Text('Sign In / Read on Site'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final uri = Uri.tryParse(article.canonicalUrl);
                  if (uri != null) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Browser'),
              ),
            ],
          ),
          if (freeAlternatives.isNotEmpty) ...[
            const Divider(height: 20),
            Text(
              'Free Official Coverage on Related Topics:',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            const SizedBox(height: 6),
            for (final alt in freeAlternatives)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.verified_outlined, size: 18),
                title: Text(
                  alt.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(alt.sourceTitle),
                onTap: () {
                  context.push('/article/${alt.id}?examId=${alt.examId}');
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _ExamLensBottomSection extends StatelessWidget {
  const _ExamLensBottomSection({
    required this.article,
    required this.activeLensExamId,
    required this.exams,
    required this.relatedReadArticles,
    required this.accent,
  });

  final ExamFeedArticle article;
  final String activeLensExamId;
  final List<ExamModel> exams;
  final List<ExamFeedArticle> relatedReadArticles;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Exam Lens Study Companion',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          if (exams.length > 1) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: exams.map((e) {
                final selected = e.id == activeLensExamId;
                return ChoiceChip(
                  label: Text(e.shortName),
                  selected: selected,
                  onSelected: (_) {
                    context.read<ReaderBloc>().add(ReaderLensExamSwitched(e.id));
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Syllabus Connection',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: article.syllabusTags.isEmpty
                ? [const Chip(label: Text('General Current Affairs'))]
                : article.syllabusTags
                    .map(
                      (tag) => Chip(
                        label: Text(tag),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
          ),
          if (relatedReadArticles.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'What to Revise (Linked Prior Reads)',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            for (final prior in relatedReadArticles)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.history_edu, color: accent, size: 18),
                title: Text(
                  prior.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(prior.sourceTitle),
                onTap: () {
                  context.push('/article/${prior.id}?examId=$activeLensExamId');
                },
              ),
          ],
          const Divider(height: 24),
          _AskAiSection(
            article: article,
            activeLensExamId: activeLensExamId,
            exams: exams,
            accent: accent,
          ),
        ],
      ),
    );
  }
}

class _AskAiSection extends StatelessWidget {
  const _AskAiSection({
    required this.article,
    required this.activeLensExamId,
    required this.exams,
    required this.accent,
  });

  final ExamFeedArticle article;
  final String activeLensExamId;
  final List<ExamModel> exams;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final preferredId = context.select<AppCubit, String>(
      (cubit) => cubit.state.preferredAiApp,
    );
    final targetApp = AiTargetApp.fromId(preferredId);
    final examName = exams
            .where((e) => e.id == activeLensExamId)
            .firstOrNull
            ?.name ??
        'Exam Preparation';

    final presets = <({AskAiPreset preset, IconData icon})>[
      (
        preset: AskAiPreset.conceptBackground,
        icon: Icons.account_tree_outlined,
      ),
      (
        preset: AskAiPreset.historicalTimeline,
        icon: Icons.timeline_rounded,
      ),
      (
        preset: AskAiPreset.quiz10,
        icon: Icons.quiz_outlined,
      ),
      (
        preset: AskAiPreset.fullBrief,
        icon: Icons.summarize_outlined,
      ),
      (
        preset: AskAiPreset.vocabulary,
        icon: Icons.spellcheck_rounded,
      ),
      if (activeLensExamId == 'upsc_cse' || activeLensExamId == 'state_pcs')
        (
          preset: AskAiPreset.mainsFrame,
          icon: Icons.edit_note_rounded,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Ask AI for $examName',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            PopupMenuButton<AiTargetApp>(
              tooltip: 'Change default AI assistant',
              onSelected: (selected) {
                context.read<AppCubit>().setPreferredAiApp(selected.id);
              },
              itemBuilder: (ctx) => AiTargetApp.values
                  .map(
                    (app) => PopupMenuItem<AiTargetApp>(
                      value: app,
                      child: Row(
                        children: [
                          Icon(
                            app == targetApp
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 18,
                            color: app == targetApp ? accent : null,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                app.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                app.subtitle,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      targetApp.label,
                      style: TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.arrow_drop_down, size: 18, color: accent),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          targetApp == AiTargetApp.copyPrompt
              ? 'Tap a topic below to copy a tailored prompt for Gemini or any AI app.'
              : 'Tap any option to open ${targetApp.label} directly with this topic ready.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: presets.map((item) {
            return ActionChip(
              avatar: Icon(item.icon, size: 16, color: accent),
              label: Text(item.preset.label),
              onPressed: () async {
                final res = await AskAiService.launch(
                  article: article,
                  examId: activeLensExamId,
                  examName: examName,
                  preset: item.preset,
                  targetApp: targetApp,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res.message),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ReaderPalette {
  const _ReaderPalette({
    required this.background,
    required this.text,
    required this.mutedText,
  });

  final Color background;
  final Color text;
  final Color mutedText;

  static _ReaderPalette from(ReaderSurfaceTheme theme) {
    return switch (theme) {
      ReaderSurfaceTheme.light => const _ReaderPalette(
          background: Color(0xFFFFFFFF),
          text: Color(0xFF1A1C1E),
          mutedText: Color(0xFF5F6368),
        ),
      ReaderSurfaceTheme.paper => const _ReaderPalette(
          background: Color(0xFFFBF6EA),
          text: Color(0xFF2B2620),
          mutedText: Color(0xFF6E655A),
        ),
      ReaderSurfaceTheme.dark => const _ReaderPalette(
          background: Color(0xFF000000),
          text: Color(0xFFE6E8EC),
          mutedText: Color(0xFF9BA1AC),
        ),
    };
  }
}

Widget? _buildFormattedHtmlBlock({
  required dom.Element element,
  required _ReaderPalette palette,
  required Color accent,
  required String fontFamily,
  required double fontSize,
  required double lineHeight,
}) {
  final tag = element.localName?.toLowerCase();
  if (tag == 'table') {
    if (HtmlTableSanitizer.isLayoutTable(element)) {
      return null;
    }
    return _StyledHtmlTableCard(
      tableElement: element,
      palette: palette,
      accent: accent,
      fontSize: fontSize,
    );
  }
  if (tag == 'blockquote') {
    final text = element.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) return null;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 3.5,
            height: 22,
            margin: const EdgeInsets.only(right: 12, top: 3),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: fontFamily,
                fontStyle: FontStyle.italic,
                color: palette.text,
                fontSize: fontSize - 0.5,
                height: lineHeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
  if (tag == 'pre') {
    final code = element.text.trim();
    if (code.isEmpty) return null;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.mutedText.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          code,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: fontSize - 2,
            color: palette.text,
          ),
        ),
      ),
    );
  }
  return null;
}

class _StyledHtmlTableCard extends StatelessWidget {
  const _StyledHtmlTableCard({
    required this.tableElement,
    required this.palette,
    required this.accent,
    required this.fontSize,
  });

  final dom.Element tableElement;
  final _ReaderPalette palette;
  final Color accent;
  final double fontSize;

  static const int _maxRenderRows = 120;
  static const int _maxRenderCols = 20;

  @override
  Widget build(BuildContext context) {
    final parsed = HtmlTableSanitizer.parseDirectTable(tableElement);
    if (parsed.rows.isEmpty || parsed.maxCols == 0) {
      return const SizedBox.shrink();
    }

    final totalRows = parsed.rows.length;
    final totalCols = parsed.maxCols;
    final visibleRows = totalRows > _maxRenderRows
        ? parsed.rows.sublist(0, _maxRenderRows)
        : parsed.rows;
    final visibleCols =
        totalCols > _maxRenderCols ? _maxRenderCols : totalCols;
    final isTruncated = totalRows > _maxRenderRows || totalCols > _maxRenderCols;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.mutedText.withValues(alpha: 0.28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            color: accent.withValues(alpha: 0.11),
            child: Row(
              children: [
                Icon(Icons.table_chart_outlined, size: 15, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isTruncated
                        ? 'Data Table ($totalRows×$totalCols · showing first ${visibleRows.length}×$visibleCols)'
                        : 'Data Table · Swipe sideways to view all columns',
                    style: TextStyle(
                      color: accent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              border: TableBorder.symmetric(
                inside: BorderSide(
                  color: palette.mutedText.withValues(alpha: 0.18),
                ),
              ),
              children: [
                for (var r = 0; r < visibleRows.length; r++)
                  TableRow(
                    decoration: BoxDecoration(
                      color: visibleRows[r].isHeader
                          ? accent.withValues(alpha: 0.07)
                          : (r.isOdd
                              ? palette.mutedText.withValues(alpha: 0.04)
                              : Colors.transparent),
                    ),
                    children: [
                      for (var c = 0; c < visibleCols; c++)
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 72,
                            maxWidth: 210,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Text(
                              c < visibleRows[r].cells.length
                                  ? visibleRows[r].cells[c]
                                  : '',
                              style: TextStyle(
                                color: palette.text,
                                fontSize: (fontSize - 2.5).clamp(12, 16),
                                fontWeight: visibleRows[r].isHeader
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
