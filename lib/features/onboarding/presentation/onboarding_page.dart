import 'package:feed_lens/app/bloc/app_cubit.dart';
import 'package:feed_lens/app/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _OnboardingMode { casual, exam }

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  _OnboardingMode _mode = _OnboardingMode.exam;
  final Set<String> _selectedExamIds = {'upsc_cse'};
  bool _submitting = false;

  static const _starterAgenciesByExam = {
    'upsc_cse': 'The Hindu Editorial, IE Explained, Down To Earth, Livemint',
    'bank_exams': 'RBI Releases & Circulars, BusinessLine Banking, ET, Hindu Editorial',
    'ssc_exams': 'The Hindu National, IE India, Science & Tech, Sports (Optional)',
    'state_pcs': 'The Hindu National, IE Explained, Down To Earth, Economy & Agri',
    'defence_exams': 'The Hindu International, IE World, Sci-Tech, Defence & Geopolitics',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AppCubit, AppState>(
          builder: (context, state) {
            final examList = state.examOnlyList;
            final canSubmit = !_submitting &&
                (_mode == _OnboardingMode.casual || _selectedExamIds.isNotEmpty);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/branding/feedlens_logo.png',
                              width: 42,
                              height: 42,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'FeedLens',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Offline RSS Reader',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Choose how you want to read',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Pick a distraction-free workspace. You can switch anytime in Sources & Preferences.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _ModePathCard(
                              title: 'Exam Focus',
                              subtitle: 'Syllabus tags, yield ranking & exam quizzes',
                              icon: Icons.school_rounded,
                              accentColor: AppTheme.accentForExam(
                                _selectedExamIds.isNotEmpty
                                    ? _selectedExamIds.first
                                    : 'upsc_cse',
                              ),
                              selected: _mode == _OnboardingMode.exam,
                              onTap: () {
                                setState(() => _mode = _OnboardingMode.exam);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ModePathCard(
                              title: 'Casual News',
                              subtitle: 'Clean Indian news, civic affairs & sports',
                              icon: Icons.public_rounded,
                              accentColor:
                                  AppTheme.accentForExam('citizen_india'),
                              selected: _mode == _OnboardingMode.casual,
                              onTap: () {
                                setState(() => _mode = _OnboardingMode.casual);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _mode == _OnboardingMode.casual
                            ? _CasualSummaryCard(scheme: scheme, theme: theme)
                            : Column(
                                key: const ValueKey('exam_list'),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Select Exam Lenses',
                                    style:
                                        theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  for (final exam in examList)
                                    _ExamSelectCard(
                                      title: exam.name,
                                      tagline: exam.tagline,
                                      agenciesHint:
                                          _starterAgenciesByExam[exam.id] ?? '',
                                      accentColor:
                                          AppTheme.accentForExam(exam.id),
                                      selected:
                                          _selectedExamIds.contains(exam.id),
                                      onTap: () {
                                        setState(() {
                                          if (_selectedExamIds
                                              .contains(exam.id)) {
                                            if (_selectedExamIds.length > 1) {
                                              _selectedExamIds.remove(exam.id);
                                            }
                                          } else {
                                            _selectedExamIds.add(exam.id);
                                          }
                                        });
                                      },
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: _mode == _OnboardingMode.casual
                          ? AppTheme.accentForExam('citizen_india')
                          : AppTheme.accentForExam(
                              _selectedExamIds.isNotEmpty
                                  ? _selectedExamIds.first
                                  : 'upsc_cse',
                            ),
                    ),
                    onPressed: !canSubmit
                        ? null
                        : () async {
                            setState(() => _submitting = true);
                            final targets = _mode == _OnboardingMode.casual
                                ? const {'citizen_india'}
                                : _selectedExamIds;
                            await context
                                .read<AppCubit>()
                                .completeOnboarding(targets);
                            if (context.mounted) {
                              context.go('/feed');
                            }
                          },
                    icon: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      _mode == _OnboardingMode.casual
                          ? 'Start Casual Reading'
                          : 'Start Exam Focus (${_selectedExamIds.length} selected)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ModePathCard extends StatelessWidget {
  const _ModePathCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.10)
              : scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accentColor : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accentColor, size: 22),
                ),
                const Spacer(),
                if (selected)
                  Icon(Icons.check_circle, color: accentColor, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CasualSummaryCard extends StatelessWidget {
  const _CasualSummaryCard({
    required this.scheme,
    required this.theme,
  });

  final ColorScheme scheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.accentForExam('citizen_india');
    return Container(
      key: const ValueKey('casual_summary'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.newspaper_rounded, color: accent),
              const SizedBox(width: 10),
              Text(
                'Informed Citizen Pack',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Curated high-signal RSS feeds without clickbait, celebrity gossip, or exam-prep jargon.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          _BulletLine(
            text: 'The Hindu National, Editorial & Sci-Tech',
            accentColor: accent,
          ),
          _BulletLine(
            text: 'Indian Express Explained & RBI Releases',
            accentColor: accent,
          ),
          _BulletLine(
            text: 'Livemint Economy & Optional Sports feeds',
            accentColor: accent,
          ),
          _BulletLine(
            text: 'Voice reader, offline search & AI prompt helper',
            accentColor: accent,
          ),
        ],
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine({required this.text, required this.accentColor});

  final String text;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(Icons.check_rounded, size: 17, color: accentColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamSelectCard extends StatelessWidget {
  const _ExamSelectCard({
    required this.title,
    required this.tagline,
    required this.agenciesHint,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String tagline;
  final String agenciesHint;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? accentColor.withValues(alpha: 0.09)
                : scheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? accentColor : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  selected ? Icons.check_circle : Icons.school_outlined,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tagline,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (agenciesHint.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Starter Pack: $agenciesHint',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
