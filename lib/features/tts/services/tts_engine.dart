import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

typedef TtsProgressCallback = void Function(
  String text,
  int start,
  int end,
  String word,
);

class TtsVoiceOption extends Equatable {
  const TtsVoiceOption({
    required this.name,
    required this.locale,
    required this.label,
    required this.regionLabel,
    required this.isHighQuality,
    this.genderLabel,
  });

  final String name;
  final String locale;
  final String label;
  final String regionLabel;
  final bool isHighQuality;
  final String? genderLabel;

  @override
  List<Object?> get props => [
        name,
        locale,
        label,
        regionLabel,
        isHighQuality,
        genderLabel,
      ];
}

abstract class TtsEngine {
  Future<void> init({
    required VoidCallback onComplete,
    required TtsProgressCallback onProgress,
    required ValueChanged<String> onError,
  });

  Future<List<TtsVoiceOption>> getEnglishVoices();
  Future<void> setVoice(TtsVoiceOption voice);
  Future<void> setSpeechRate(double engineRate);
  Future<void> speak(String text);
  Future<void> stop();
  Future<void> dispose();
}

class FlutterTtsEngine implements TtsEngine {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  @override
  Future<void> init({
    required VoidCallback onComplete,
    required TtsProgressCallback onProgress,
    required ValueChanged<String> onError,
  }) async {
    if (_initialized) return;
    _initialized = true;

    // Prefer Speech Services by Google on Android when available
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final rawEngines = await _tts.getEngines;
        if (rawEngines is List) {
          final googleEngine = rawEngines
              .map((e) => e.toString())
              .where((e) => e.contains('com.google.android.tts'))
              .firstOrNull;
          if (googleEngine != null) {
            await _tts.setEngine(googleEngine);
          }
        }
      } catch (_) {}
    }

    try {
      await _tts.setLanguage('en-IN');
    } catch (_) {
      try {
        await _tts.setLanguage('en-US');
      } catch (_) {}
    }
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(0.5);
    await _tts.awaitSpeakCompletion(false);

    _tts.setCompletionHandler(onComplete);
    _tts.setProgressHandler((text, start, end, word) {
      onProgress(text, start, end, word);
    });
    _tts.setErrorHandler((msg) {
      onError(msg.toString());
    });
  }

  @override
  Future<List<TtsVoiceOption>> getEnglishVoices() async {
    try {
      final rawVoices = await _tts.getVoices;
      if (rawVoices is! List) return const [];
      return filterAndFormatVoices(rawVoices);
    } catch (_) {
      return const [];
    }
  }

  @visibleForTesting
  static List<TtsVoiceOption> filterAndFormatVoices(List<dynamic> rawVoices) {
    final seen = <String>{};
    final localOptions = <TtsVoiceOption>[];
    final networkFallback = <TtsVoiceOption>[];

    for (final item in rawVoices) {
      if (item is! Map) continue;
      final name = (item['name'] ?? '').toString().trim();
      final locale = (item['locale'] ?? '').toString().trim();
      if (name.isEmpty || locale.isEmpty) continue;

      final normLocale = locale.replaceAll('_', '-').toLowerCase();
      if (!normLocale.startsWith('en')) continue;
      if (!seen.add('$name|$locale')) continue;

      final lowerName = name.toLowerCase();
      final networkRequired = item['network_required'] == true ||
          item['network_required'] == 'true' ||
          _featuresRequireNetwork(item['features']);
      final isNetwork = networkRequired ||
          lowerName.contains('network') ||
          lowerName.contains('neural') ||
          lowerName.contains('wavenet');

      final isGoogleModern =
          lowerName.contains('-x-') && !lowerName.contains('legacy');
      final isHighQuality = !isNetwork && isGoogleModern;

      final region = _regionLabel(normLocale);
      final gender = inferVoiceGender(
        name: lowerName,
        rawGender: item['gender']?.toString(),
      );
      final option = TtsVoiceOption(
        name: name,
        locale: locale,
        label: name,
        regionLabel: region,
        isHighQuality: isHighQuality,
        genderLabel: gender,
      );

      if (isNetwork) {
        networkFallback.add(option);
      } else {
        localOptions.add(option);
      }
    }

    // Only show on-device local voices so word highlighting stays in sync;
    // fall back to network voices only if a device has zero local voices.
    final options = localOptions.isNotEmpty ? localOptions : networkFallback;

    options.sort((a, b) {
      final aRegionScore = _regionPriority(a.locale);
      final bRegionScore = _regionPriority(b.locale);
      if (aRegionScore != bRegionScore) {
        return aRegionScore.compareTo(bRegionScore);
      }
      if (a.isHighQuality != b.isHighQuality) {
        return a.isHighQuality ? -1 : 1;
      }
      return a.name.compareTo(b.name);
    });

    final regionCounts = <String, int>{};
    return options.map((v) {
      final count = (regionCounts[v.regionLabel] ?? 0) + 1;
      regionCounts[v.regionLabel] = count;
      final qualityTag = v.isHighQuality ? 'Natural' : 'Standard';
      final genderPart = v.genderLabel != null ? ' · ${v.genderLabel}' : '';
      return TtsVoiceOption(
        name: v.name,
        locale: v.locale,
        label: '${v.regionLabel} · Voice $count$genderPart ($qualityTag)',
        regionLabel: v.regionLabel,
        isHighQuality: v.isHighQuality,
        genderLabel: v.genderLabel,
      );
    }).toList();
  }

  static bool _featuresRequireNetwork(Object? features) {
    if (features is! Iterable) return false;
    for (final f in features) {
      final lower = f.toString().toLowerCase();
      if (lower.contains('network') || lower.contains('notinstalled')) {
        return true;
      }
    }
    return false;
  }

  @visibleForTesting
  static String? inferVoiceGender({
    required String name,
    String? rawGender,
  }) {
    final g = rawGender?.trim().toLowerCase();
    if (g == 'female' || g == 'f') return 'Female';
    if (g == 'male' || g == 'm') return 'Male';

    final lower = name.toLowerCase();
    const femalePrefixes = [
      'en-in-x-ena',
      'en-in-x-enb',
      'en-in-x-enc',
      'en-in-x-ahp',
      'en-in-x-cxx',
      'en-gb-x-fis',
      'en-gb-x-gba',
      'en-gb-x-gbc',
      'en-us-x-sfg',
      'en-us-x-iog',
      'en-us-x-tpc',
      'en-us-x-tpf',
      'en-au-x-aua',
      'en-au-x-auc',
    ];
    if (femalePrefixes.any(lower.startsWith)) return 'Female';

    const malePrefixes = [
      'en-in-x-end',
      'en-in-x-ene',
      'en-gb-x-rjs',
      'en-gb-x-gbb',
      'en-gb-x-gbd',
      'en-gb-x-gbg',
      'en-us-x-iol',
      'en-us-x-iom',
      'en-us-x-tpd',
      'en-au-x-aub',
      'en-au-x-aud',
    ];
    if (malePrefixes.any(lower.startsWith)) return 'Male';

    return null;
  }

  static int _regionPriority(String locale) {
    final norm = locale.replaceAll('_', '-').toLowerCase();
    if (norm.startsWith('en-in')) return 0;
    if (norm.startsWith('en-gb')) return 1;
    if (norm.startsWith('en-us')) return 2;
    return 3;
  }

  static String _regionLabel(String normLocale) {
    if (normLocale.startsWith('en-in')) return 'India';
    if (normLocale.startsWith('en-gb')) return 'UK';
    if (normLocale.startsWith('en-us')) return 'US';
    if (normLocale.startsWith('en-au')) return 'Australia';
    return 'English';
  }

  @override
  Future<void> setVoice(TtsVoiceOption voice) async {
    await _tts.setVoice({'name': voice.name, 'locale': voice.locale});
  }

  @override
  Future<void> setSpeechRate(double engineRate) async {
    await _tts.setSpeechRate(engineRate.clamp(0.3, 1.0));
  }

  @override
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }

  @override
  Future<void> dispose() async {
    await _tts.stop();
  }
}
