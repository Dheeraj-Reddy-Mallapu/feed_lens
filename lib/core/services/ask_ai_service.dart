import 'package:feed_lens/core/models/feed_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

enum AiTargetApp {
  chatgpt(
    id: 'chatgpt',
    label: 'ChatGPT',
    subtitle: 'Opens directly with your prompt',
    androidPackage: 'com.openai.chatgpt',
  ),
  perplexity(
    id: 'perplexity',
    label: 'Perplexity',
    subtitle: 'Opens directly with web search',
    androidPackage: 'ai.perplexity.app.android',
  ),
  copyPrompt(
    id: 'copy',
    label: 'Copy Prompt',
    subtitle: 'Paste into Gemini or any AI app',
    androidPackage: null,
  );

  const AiTargetApp({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.androidPackage,
  });

  final String id;
  final String label;
  final String subtitle;
  final String? androidPackage;

  static AiTargetApp fromId(String id) {
    return AiTargetApp.values.firstWhere(
      (e) => e.id == id,
      orElse: () => AiTargetApp.chatgpt,
    );
  }
}

enum AskAiPreset {
  conceptBackground(
    id: 'concept',
    label: 'Concept & Background',
  ),
  historicalTimeline(
    id: 'timeline',
    label: 'Historical Timeline',
  ),
  quiz10(
    id: 'quiz10',
    label: '10-Q Quiz',
  ),
  fullBrief(
    id: 'brief',
    label: 'Full Exam Brief',
  ),
  vocabulary(
    id: 'vocab',
    label: 'Vocab & Usage',
  ),
  mainsFrame(
    id: 'mains',
    label: 'Mains Answer Frame',
  );

  const AskAiPreset({required this.id, required this.label});
  final String id;
  final String label;
}

class AskAiLaunchResult {
  const AskAiLaunchResult({
    required this.prompt,
    required this.message,
  });

  final String prompt;
  final String message;
}

class AskAiService {
  static const _channel = MethodChannel('com.dheeru.feedlens/app_launcher');

  static String buildPrompt({
    required ExamFeedArticle article,
    required String examId,
    required String examName,
    required AskAiPreset preset,
  }) {
    final dateStr = DateFormat('dd MMM yyyy').format(article.publishedAt);
    final tagsStr = article.syllabusTags.isNotEmpty
        ? article.syllabusTags.join(', ')
        : 'Current Affairs';

    final contextHeader = [
      'I am reading a news article and preparing for: $examName.',
      'Article Title: "${article.title}"',
      'Source: ${article.sourceTitle} ($dateStr)',
      'Topic Tags: $tagsStr',
      'Article Link: ${article.canonicalUrl}',
      '',
      'If the title alone is brief or idiomatic, use the article link/topic context to identify the exact news event first.',
    ].join('\n');

    final taskInstruction = switch (preset) {
      AskAiPreset.conceptBackground =>
        'Explain the core concept, static background, and constitutional/institutional/economic principles behind this topic in clear, structured points tailored for $examName.',
      AskAiPreset.historicalTimeline =>
        'Provide the complete historical background and chronological timeline (key years, acts, committees, and milestones) leading up to this topic, tailored for $examName.',
      AskAiPreset.quiz10 => _quizInstruction(examId, examName),
      AskAiPreset.fullBrief =>
        'Give a complete $examName study brief on this topic:\n'
            '1) Exact syllabus / exam relevance\n'
            '2) 5 key exam takeaways\n'
            '3) Challenges, pros/cons, or policy significance\n'
            '4) Related static topics to revise.',
      AskAiPreset.vocabulary =>
        'List 8 high-yield English words/phrases relevant to this topic and editorial reading comprehension (with simple meaning, 2 synonyms, 2 antonyms, and an example sentence each) for $examName.',
      AskAiPreset.mainsFrame =>
        'Frame 1 realistic $examName Mains 150-word question on this topic, followed by a concise model structure: Introduction (fact/data/article), 4 structured body points, challenges, and a balanced way forward.',
    };

    return '$contextHeader\n\n$taskInstruction';
  }

  static String _quizInstruction(String examId, String examName) {
    final patternHint = switch (examId) {
      'upsc_cse' || 'state_pcs' =>
        'Use statement-based UPSC Prelims style ("Consider the following statements...") mixed with conceptual MCQs.',
      'bank_exams' =>
        'Use 5-option IBPS/SBI/RBI Banking & General Awareness MCQ format.',
      'ssc_exams' || 'defence_exams' =>
        'Use crisp 4-option factual + static-linked MCQs.',
      _ => 'Use clear 4-option general awareness & civic literacy MCQs.',
    };
    return 'Generate a 10-question practice quiz on this topic for $examName. '
        '$patternHint '
        'Put all 10 questions first, and place the complete Answer Key with short explanations at the very bottom so I can test myself first.';
  }

  static Future<AskAiLaunchResult> launch({
    required ExamFeedArticle article,
    required String examId,
    required String examName,
    required AskAiPreset preset,
    required AiTargetApp targetApp,
  }) async {
    final prompt = buildPrompt(
      article: article,
      examId: examId,
      examName: examName,
      preset: preset,
    );

    // Always copy prompt to clipboard as an instant fallback
    await Clipboard.setData(ClipboardData(text: prompt));

    if (targetApp == AiTargetApp.copyPrompt) {
      return AskAiLaunchResult(
        prompt: prompt,
        message: 'Prompt copied — paste it into Gemini or any AI app.',
      );
    }

    final pkg = targetApp.androidPackage;
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        pkg != null) {
      final installed = await _isAppInstalled(pkg);
      if (!installed) {
        await _openPlayStore(pkg);
        return AskAiLaunchResult(
          prompt: prompt,
          message:
              '${targetApp.label} is not installed — opening Play Store (prompt copied).',
        );
      }
    }

    final encoded = Uri.encodeComponent(prompt);
    final Uri uri = switch (targetApp) {
      AiTargetApp.chatgpt => Uri.parse('https://chatgpt.com/?q=$encoded'),
      AiTargetApp.perplexity =>
        Uri.parse('https://www.perplexity.ai/search?q=$encoded'),
      AiTargetApp.copyPrompt => Uri.parse('https://gemini.google.com/app'),
    };

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    return AskAiLaunchResult(
      prompt: prompt,
      message: launched
          ? 'Opening ${targetApp.label} with your $examName prompt...'
          : 'Prompt copied — could not launch ${targetApp.label}.',
    );
  }

  static Future<bool> _isAppInstalled(String packageName) async {
    try {
      final res = await _channel.invokeMethod<bool>(
        'isAppInstalled',
        {'packageName': packageName},
      );
      return res ?? false;
    } on MissingPluginException {
      // In unit/widget tests or non-Android environments
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _openPlayStore(String packageName) async {
    try {
      final opened = await _channel.invokeMethod<bool>(
        'openPlayStore',
        {'packageName': packageName},
      );
      if (opened == true) return;
    } catch (_) {
      // Fallback to https URL
    }
    await launchUrl(
      Uri.parse('https://play.google.com/store/apps/details?id=$packageName'),
      mode: LaunchMode.externalApplication,
    );
  }
}
