import 'dart:convert';

import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/ask_ai_service.dart';
import 'package:feed_lens/core/services/backup_service.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:feed_lens/features/search/bloc/search_cubit.dart';
import 'package:feed_lens/features/sources/bloc/sources_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SourcesPage extends StatefulWidget {
  const SourcesPage({super.key});

  @override
  State<SourcesPage> createState() => _SourcesPageState();
}

class _SourcesPageState extends State<SourcesPage> {
  String _selectedFilter = 'All';
  bool _backupBusy = false;

  @override
  Widget build(BuildContext context) {
    final appCubit = context.watch<AppCubit>();
    final appState = appCubit.state;
    final isExamMode = !appState.isCasualMode;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sources & Preferences'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddFeedDialog(context, appState),
        icon: const Icon(Icons.add),
        label: const Text('Add Source'),
      ),
      body: BlocConsumer<SourcesCubit, SourcesState>(
        listenWhen: (prev, curr) =>
            curr.statusMessage != null || curr.errorMessage != null,
        listener: (context, state) {
          final msg = state.errorMessage ?? state.statusMessage;
          if (msg != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
            );
          }
        },
        builder: (context, state) {
          final categories = <String>{
            for (final s in state.sources) s.category,
          }.toList()
            ..sort();

          final activeLensIds =
              appState.selectedExams.map((e) => e.id).toSet();
          final filterPills = [
            'All',
            'Active Mode',
            'Enabled',
            'Optional',
            ...categories,
          ];
          final filteredSources = state.sources.where((s) {
            return switch (_selectedFilter) {
              'All' => true,
              'Active Mode' => s.examIds.any(activeLensIds.contains),
              'Enabled' => s.isEnabled,
              'Optional' => !s.isEnabled,
              _ => s.category == _selectedFilter,
            };
          }).toList();

          final grouped = <String, List<SourceWithExamLinks>>{};
          for (final s in filteredSources) {
            grouped.putIfAbsent(s.category, () => []).add(s);
          }
          final sortedGroupKeys = grouped.keys.toList()..sort();

          final assignableExams = isExamMode
              ? appState.examOnlyList
              : appState.allExams
                  .where((e) => e.id == 'citizen_india')
                  .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              const _SectionHeader(title: 'Reading Mode'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment<bool>(
                            value: false,
                            icon: Icon(Icons.public_rounded, size: 18),
                            label: Text('Casual News'),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            icon: Icon(Icons.school_rounded, size: 18),
                            label: Text('Exam Focus'),
                          ),
                        ],
                        selected: {isExamMode},
                        onSelectionChanged: (sel) {
                          final wantExam = sel.first;
                          if (wantExam != isExamMode) {
                            context
                                .read<AppCubit>()
                                .switchReadingMode(examFocus: wantExam);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      if (!isExamMode)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest
                                .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.newspaper_rounded,
                                size: 20,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Informed Citizen mode: Indian news, economy, science & optional sports without exam tags.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        Text(
                          'Active Exam Lenses',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: appState.examOnlyList.map((exam) {
                            return FilterChip(
                              label: Text(exam.name),
                              selected: exam.isSelected,
                              onSelected: (selected) {
                                final next = appState.selectedExams
                                    .where((e) => e.id != 'citizen_india')
                                    .map((e) => e.id)
                                    .toSet();
                                if (selected) {
                                  next.add(exam.id);
                                } else if (next.length > 1) {
                                  next.remove(exam.id);
                                }
                                context
                                    .read<AppCubit>()
                                    .updateSelectedExams(next);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Preferences & Alerts'),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Use System Theme'),
                      subtitle: const Text(
                        'Matches device Light/Dark mode across app and reader',
                      ),
                      value: appState.themeMode == AppThemeMode.system,
                      onChanged: (useSystem) {
                        final brightness = MediaQuery.platformBrightnessOf(context);
                        final nextMode = useSystem
                            ? AppThemeMode.system
                            : (brightness == Brightness.dark
                                ? AppThemeMode.dark
                                : AppThemeMode.light);
                        context.read<AppCubit>().setThemeMode(
                              nextMode,
                              platformBrightness: brightness,
                            );
                      },
                    ),
                    if (appState.themeMode != AppThemeMode.system)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: SegmentedButton<AppThemeMode>(
                          segments: const [
                            ButtonSegment<AppThemeMode>(
                              value: AppThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined, size: 18),
                              label: Text('Light'),
                            ),
                            ButtonSegment<AppThemeMode>(
                              value: AppThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined, size: 18),
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {appState.themeMode},
                          onSelectionChanged: (selection) {
                            context.read<AppCubit>().setThemeMode(
                                  selection.first,
                                  platformBrightness:
                                      MediaQuery.platformBrightnessOf(context),
                                );
                          },
                        ),
                      ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Background Updates (~3 hrs)'),
                      subtitle: const Text(
                        'Fetches feeds periodically and notifies between 6 AM – 10 PM.',
                      ),
                      value: appState.backgroundSyncEnabled,
                      onChanged: (_) =>
                          context.read<AppCubit>().toggleBackgroundSync(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Default AI Assistant'),
                      subtitle: Text(
                        AiTargetApp.fromId(appState.preferredAiApp).subtitle,
                      ),
                      trailing: DropdownButton<String>(
                        underline: const SizedBox.shrink(),
                        value: AiTargetApp.fromId(appState.preferredAiApp).id,
                        items: AiTargetApp.values
                            .map(
                              (app) => DropdownMenuItem(
                                value: app.id,
                                child: Text(app.label),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            context.read<AppCubit>().setPreferredAiApp(val);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Backup & Restore'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.save_alt_rounded,
                              size: 20, color: scheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Full App Backup (Single File)',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (_backupBusy)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Includes headlines, summaries, bookmarks, read status, search history, feeds & settings (full articles re-fetch on demand).',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: _backupBusy
                                  ? null
                                  : () => _exportFullBackup(context),
                              icon: const Icon(Icons.upload_file, size: 18),
                              label: const Text('Save Backup'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _backupBusy
                                  ? null
                                  : () => _restoreFullBackup(context),
                              icon: const Icon(Icons.restore, size: 18),
                              label: const Text('Restore File'),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Icon(Icons.rss_feed_rounded,
                              size: 19, color: scheme.onSurfaceVariant),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Feed Subscriptions Only (OPML)',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Standard XML list of RSS feeds for moving subscriptions across RSS readers.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _showImportOpmlDialog(context, appState),
                              icon: const Icon(Icons.file_upload_outlined,
                                  size: 18),
                              label: const Text('Import OPML'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showExportOpmlOptions(context),
                              icon: const Icon(Icons.file_download_outlined,
                                  size: 18),
                              label: const Text('Export OPML'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: _SectionHeader(title: 'News Sources')),
                  TextButton.icon(
                    onPressed: state.isBusy
                        ? null
                        : () => context.read<SourcesCubit>().syncAllNow(),
                    icon: const Icon(Icons.sync, size: 18),
                    label: Text(state.isBusy ? 'Working...' : 'Refresh All'),
                  ),
                ],
              ),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filterPills.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final pill = filterPills[index];
                    return ChoiceChip(
                      label: Text(pill),
                      selected: _selectedFilter == pill,
                      onSelected: (_) {
                        setState(() => _selectedFilter = pill);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              if (filteredSources.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text('No sources match this filter.'),
                  ),
                )
              else
                for (final category in sortedGroupKeys) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 8, left: 4),
                    child: Text(
                      category,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  for (final src in grouped[category]!)
                    _SourceCard(
                      src: src,
                      assignableExams: assignableExams,
                    ),
                ],
              const SizedBox(height: 20),
              const _SectionHeader(title: 'About & Privacy'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.contact_mail_outlined),
                      title: const Text('Contact Us'),
                      subtitle: const Text(
                        'dheerajreddy.tech@gmail.com · Website & Developer Info',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/contact'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy Policy'),
                      subtitle: const Text(
                        '100% local storage · Zero tracking or accounts',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showPrivacyDialog(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.verified_user_outlined),
                      title: const Text('News & Source Attribution'),
                      subtitle: const Text(
                        'Independent RSS client · Not affiliated with any government or publisher',
                      ),
                      onTap: () => _showPrivacyDialog(context),
                    ),
                    const Divider(height: 1),
                    const _ExternalLinkTile(
                      icon: Icons.bug_report_outlined,
                      title: 'Report Issue or Suggest Feature',
                      subtitle: 'Open GitHub Issues in your browser',
                      url:
                          'https://github.com/Dheeraj-Reddy-Mallapu/feed_lens/issues',
                    ),
                    const Divider(height: 1),
                    const _ExternalLinkTile(
                      icon: Icons.star_outline_rounded,
                      title: 'Rate & Review on Google Play',
                      subtitle:
                          'No GitHub account? Share your feedback on Play Store',
                      url:
                          'https://play.google.com/store/apps/details?id=com.dheeru.feedlens',
                    ),
                    const Divider(height: 1),
                    const _ExternalLinkTile(
                      icon: Icons.apps_rounded,
                      title: 'More Apps by Dheeru',
                      subtitle: 'Explore other Android apps on Google Play',
                      url:
                          'https://play.google.com/store/apps/developer?id=Dheeru',
                    ),
                    const Divider(height: 1),
                    const _ExternalLinkTile(
                      icon: Icons.code_rounded,
                      title: 'Open Source on GitHub',
                      subtitle: 'Dheeraj-Reddy-Mallapu/feed_lens',
                      url: 'https://github.com/Dheeraj-Reddy-Mallapu/feed_lens',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showPrivacyDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Privacy & Source Attribution'),
        content: const SingleChildScrollView(
          child: Text(
            'FeedLens is an independent, local-first RSS feed reader.\n\n'
            '• Zero Data Collection: All articles, bookmarks, search history, and settings stay strictly on your device. No accounts, analytics, ads, or backend servers are used.\n\n'
            '• Direct Publisher Connections: Feed refreshes and Reader Mode load public content directly from each RSS publisher or official portal.\n\n'
            '• Not Affiliated with Any Government Body: FeedLens is not an official app of UPSC, RBI, SSC, or any news publisher. All headlines and articles belong to their respective owners.\n\n'
            '• Contact Us: dheerajreddy.tech@gmail.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              launchUrl(
                Uri.parse(
                  'https://dheeraj-reddy-mallapu.github.io/feed_lens/privacy.html',
                ),
                mode: LaunchMode.externalApplication,
              );
            },
            child: const Text('View Full Policy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportFullBackup(BuildContext context) async {
    setState(() => _backupBusy = true);
    try {
      final repo = context.read<FeedRepository>();
      final settings = context.read<AppCubit>().settings;
      final bytes = await BackupService.buildFullBackupBytes(
        repository: repo,
        settings: settings,
      );
      final stamp = DateFormat('yyyy-MM-dd_HHmm').format(DateTime.now());
      final savedName = await BackupService.saveFileViaPicker(
        fileName: 'feedlens_backup_$stamp.json.gz',
        bytes: bytes,
      );
      if (!context.mounted) return;
      if (savedName != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup saved ($savedName)'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup failed: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _restoreFullBackup(BuildContext context) async {
    setState(() => _backupBusy = true);
    try {
      final bytes = await BackupService.pickFileViaPicker();
      if (bytes == null || !context.mounted) return;

      // Validate file before prompting restore mode.
      final decoded = BackupService.decodeBackupPayload(bytes);
      final exportedAtRaw = decoded['exportedAt']?.toString();
      final exportedDate =
          exportedAtRaw != null ? DateTime.tryParse(exportedAtRaw) : null;
      final subtitle = exportedDate != null
          ? 'Backup created on ${DateFormat('dd MMM yyyy, hh:mm a').format(exportedDate.toLocal())}.'
          : 'Valid FeedLens backup file selected.';

      final replaceMode = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: const Text('Restore Backup'),
          content: Text(
            '$subtitle\n\nChoose how to restore your articles, bookmarks, search history and preferences:',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Merge'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text('Replace All'),
            ),
          ],
        ),
      );
      if (replaceMode == null || !context.mounted) return;

      final repo = context.read<FeedRepository>();
      final appCubit = context.read<AppCubit>();
      final searchCubit = context.read<SearchCubit>();

      final summary = await BackupService.restoreFromBackupBytes(
        bytes: bytes,
        repository: repo,
        settings: appCubit.settings,
        replaceExisting: replaceMode,
      );
      await appCubit.reloadFromStorage();
      searchCubit.reloadHistory();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Restored ${summary.articlesRestored} articles & ${summary.sourcesRestored} sources.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not restore backup: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _showExportOpmlOptions(BuildContext context) async {
    final opmlXml = await context.read<SourcesCubit>().exportOpml();
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Export Feed List (OPML)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.save_outlined),
                title: const Text('Save as .opml file'),
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
                  final saved = await BackupService.saveFileViaPicker(
                    fileName: 'feedlens_feeds_$stamp.opml',
                    mimeType: 'text/x-opml',
                    bytes: Uint8List.fromList(utf8.encode(opmlXml)),
                  );
                  if (saved != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('OPML saved ($saved)'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: const Text('Copy OPML XML to clipboard'),
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  await Clipboard.setData(ClipboardData(text: opmlXml));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('OPML feed list copied to clipboard!'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddFeedDialog(BuildContext context, AppState appState) async {
    final urlCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final isExamMode = !appState.isCasualMode;
    final assignable = isExamMode
        ? appState.examOnlyList
        : appState.allExams.where((e) => e.id == 'citizen_india').toList();
    final selectedTargets = appState.selectedExams.map((e) => e.id).toSet();
    if (selectedTargets.isEmpty && assignable.isNotEmpty) {
      selectedTargets.add(assignable.first.id);
    }

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Add News Source or Website'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: urlCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Website or Feed Link',
                        hintText: 'https://example.com/feed',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Custom Title (Optional)',
                      ),
                    ),
                    if (assignable.length > 1) ...[
                      const SizedBox(height: 14),
                      const Text('Assign to Exam Lenses:'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: assignable.map((exam) {
                          return FilterChip(
                            label: Text(exam.shortName),
                            selected: selectedTargets.contains(exam.id),
                            onSelected: (v) {
                              setDialogState(() {
                                if (v) {
                                  selectedTargets.add(exam.id);
                                } else if (selectedTargets.length > 1) {
                                  selectedTargets.remove(exam.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final url = urlCtrl.text.trim();
                    if (url.isEmpty) return;
                    Navigator.of(dialogCtx).pop();
                    context.read<SourcesCubit>().addCustomFeed(
                          urlOrSite: url,
                          title: titleCtrl.text.trim(),
                          examIds: selectedTargets.toList(),
                        );
                  },
                  child: const Text('Add & Refresh'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showImportOpmlDialog(
    BuildContext context,
    AppState appState,
  ) async {
    final opmlCtrl = TextEditingController();
    final targetExams = appState.selectedExams.map((e) => e.id).toSet();
    if (targetExams.isEmpty) {
      targetExams.add(appState.isCasualMode ? 'citizen_india' : 'upsc_cse');
    }

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Import Feed List (OPML)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await BackupService.pickFileViaPicker();
                  if (picked != null && dialogCtx.mounted) {
                    final text = utf8.decode(picked, allowMalformed: true);
                    opmlCtrl.text = text;
                  }
                },
                icon: const Icon(Icons.folder_open_outlined, size: 18),
                label: const Text('Choose .opml / .xml file'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: opmlCtrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Or paste your OPML XML text here...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final xml = opmlCtrl.text.trim();
                if (xml.isEmpty) return;
                Navigator.of(dialogCtx).pop();
                context.read<SourcesCubit>().importOpml(
                      opmlXml: xml,
                      examIds: targetExams.toList(),
                    );
              },
              child: const Text('Import'),
            ),
          ],
        );
      },
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.src,
    required this.assignableExams,
  });

  final SourceWithExamLinks src;
  final List<ExamModel> assignableExams;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              src.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (src.isOfficialGov) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.teal.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'OFFICIAL',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.teal,
                                ),
                              ),
                            ),
                          ],
                          if (!src.isEnabled) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'OPTIONAL',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        src.feedUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: src.isEnabled,
                  onChanged: (v) {
                    context.read<SourcesCubit>().toggleSourceEnabled(src.id, v);
                  },
                ),
              ],
            ),
            if (assignableExams.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: assignableExams.map((exam) {
                  final linked = src.examIds.contains(exam.id);
                  return FilterChip(
                    label: Text(exam.shortName),
                    selected: linked,
                    visualDensity: VisualDensity.compact,
                    onSelected: (val) {
                      context.read<SourcesCubit>().toggleSourceExam(
                            sourceId: src.id,
                            examId: exam.id,
                            linked: val,
                          );
                    },
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    src.lastError != null
                        ? 'Could not refresh (${src.lastError})'
                        : src.lastSyncedAt != null
                            ? 'Updated ${DateFormat('dd MMM, hh:mm a').format(src.lastSyncedAt!)}'
                            : src.isEnabled
                                ? 'Not updated yet'
                                : 'Turn on to include in your feed',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: src.lastError != null
                          ? scheme.error
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove source',
                  icon: const Icon(Icons.delete_outline, size: 19),
                  onPressed: () {
                    context.read<SourcesCubit>().deleteSource(src.id);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
      ),
    );
  }
}

class _ExternalLinkTile extends StatelessWidget {
  const _ExternalLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String url;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () {
        launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
      },
    );
  }
}
