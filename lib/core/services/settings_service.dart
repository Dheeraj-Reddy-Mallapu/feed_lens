import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode {
  system('System'),
  light('Light'),
  dark('Dark');

  const AppThemeMode(this.label);
  final String label;
}

enum ReaderSurfaceTheme {
  light('Light'),
  paper('Paper'),
  dark('Dark');

  const ReaderSurfaceTheme(this.label);
  final String label;
}

enum ReaderFontStyle {
  serif('Serif'),
  sans('Sans');

  const ReaderFontStyle(this.label);
  final String label;
}

class ReaderPreferences extends Equatable {
  const ReaderPreferences({
    this.surfaceTheme = ReaderSurfaceTheme.paper,
    this.fontStyle = ReaderFontStyle.serif,
    this.fontSize = 17.5,
    this.lineHeight = 1.65,
    this.autoMarkReadOnScroll = true,
  });

  final ReaderSurfaceTheme surfaceTheme;
  final ReaderFontStyle fontStyle;
  final double fontSize;
  final double lineHeight;
  final bool autoMarkReadOnScroll;

  ReaderPreferences copyWith({
    ReaderSurfaceTheme? surfaceTheme,
    ReaderFontStyle? fontStyle,
    double? fontSize,
    double? lineHeight,
    bool? autoMarkReadOnScroll,
  }) {
    return ReaderPreferences(
      surfaceTheme: surfaceTheme ?? this.surfaceTheme,
      fontStyle: fontStyle ?? this.fontStyle,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      autoMarkReadOnScroll: autoMarkReadOnScroll ?? this.autoMarkReadOnScroll,
    );
  }

  @override
  List<Object?> get props => [
        surfaceTheme,
        fontStyle,
        fontSize,
        lineHeight,
        autoMarkReadOnScroll,
      ];
}

class SettingsService {
  SettingsService(this._prefs);

  final SharedPreferences _prefs;

  static const _kOnboardingCompleted = 'onboarding_completed';
  static const _kActiveExamId = 'active_exam_id';
  static const _kReaderSurfaceTheme = 'reader_surface_theme';
  static const _kReaderFontStyle = 'reader_font_style';
  static const _kReaderFontSize = 'reader_font_size';
  static const _kReaderLineHeight = 'reader_line_height';
  static const _kAutoMarkRead = 'auto_mark_read_on_scroll';
  static const _kAppDarkMode = 'app_dark_mode';
  static const _kAppThemeMode = 'app_theme_mode';
  static const _kTriageMode = 'feed_triage_mode';
  static const _kBackgroundSyncEnabled = 'background_sync_enabled';
  static const _kLastNotifiedEpoch = 'last_notified_epoch';
  static const _kTtsVoiceName = 'tts_voice_name';
  static const _kTtsVoiceLocale = 'tts_voice_locale';
  static const _kPreferredAiApp = 'preferred_ai_app';
  static const _kSearchHistory = 'search_query_history';
  static const _kSavedExamIds = 'saved_exam_focus_ids';
  static const _kSavedCustomTags = 'saved_custom_tags';

  bool get isOnboardingCompleted =>
      _prefs.getBool(_kOnboardingCompleted) ?? false;

  Future<void> setOnboardingCompleted(bool value) =>
      _prefs.setBool(_kOnboardingCompleted, value);

  String? get activeExamId => _prefs.getString(_kActiveExamId);

  Future<void> setActiveExamId(String examId) =>
      _prefs.setString(_kActiveExamId, examId);

  AppThemeMode get themeMode {
    final storedIdx = _prefs.getInt(_kAppThemeMode);
    if (storedIdx != null) {
      return AppThemeMode
          .values[storedIdx.clamp(0, AppThemeMode.values.length - 1)];
    }
    if (_prefs.containsKey(_kAppDarkMode)) {
      return (_prefs.getBool(_kAppDarkMode) ?? false)
          ? AppThemeMode.dark
          : AppThemeMode.light;
    }
    return AppThemeMode.system;
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    await _prefs.setInt(_kAppThemeMode, mode.index);
    await _prefs.setBool(_kAppDarkMode, mode == AppThemeMode.dark);
  }

  bool get isDarkMode => themeMode == AppThemeMode.dark;

  Future<void> setDarkMode(bool value) =>
      setThemeMode(value ? AppThemeMode.dark : AppThemeMode.light);

  bool get isTriageMode => _prefs.getBool(_kTriageMode) ?? false;

  Future<void> setTriageMode(bool value) =>
      _prefs.setBool(_kTriageMode, value);

  bool get isBackgroundSyncEnabled =>
      _prefs.getBool(_kBackgroundSyncEnabled) ?? true;

  Future<void> setBackgroundSyncEnabled(bool value) =>
      _prefs.setBool(_kBackgroundSyncEnabled, value);

  int? get lastNotifiedEpoch => _prefs.getInt(_kLastNotifiedEpoch);

  Future<void> setLastNotifiedEpoch(int epochSeconds) =>
      _prefs.setInt(_kLastNotifiedEpoch, epochSeconds);

  String? get ttsVoiceName => _prefs.getString(_kTtsVoiceName);
  String? get ttsVoiceLocale => _prefs.getString(_kTtsVoiceLocale);

  Future<void> setTtsVoice({
    required String name,
    required String locale,
  }) async {
    await _prefs.setString(_kTtsVoiceName, name);
    await _prefs.setString(_kTtsVoiceLocale, locale);
  }

  String get preferredAiApp => _prefs.getString(_kPreferredAiApp) ?? 'chatgpt';

  Future<void> setPreferredAiApp(String appId) =>
      _prefs.setString(_kPreferredAiApp, appId);

  List<String> getSearchHistory() =>
      List<String>.unmodifiable(_prefs.getStringList(_kSearchHistory) ?? const []);

  Future<List<String>> addSearchQuery(
    String query, {
    int maxItems = 12,
  }) async {
    final cleaned = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.length < 2) return getSearchHistory();
    final lower = cleaned.toLowerCase();
    final next = <String>[
      cleaned,
      ...getSearchHistory().where((item) => item.toLowerCase() != lower),
    ];
    final capped = next.take(maxItems).toList();
    await _prefs.setStringList(_kSearchHistory, capped);
    return capped;
  }

  Future<List<String>> removeSearchQuery(String query) async {
    final lower = query.trim().toLowerCase();
    final next = getSearchHistory()
        .where((item) => item.toLowerCase() != lower)
        .toList();
    await _prefs.setStringList(_kSearchHistory, next);
    return next;
  }

  Future<void> clearSearchHistory() => _prefs.remove(_kSearchHistory);

  List<String> getSavedExamFocusIds() =>
      _prefs.getStringList(_kSavedExamIds) ?? const ['upsc_cse'];

  Future<void> setSavedExamFocusIds(Set<String> examIds) {
    final clean = examIds.where((e) => e != 'citizen_india').toList();
    if (clean.isEmpty) return Future.value();
    return _prefs.setStringList(_kSavedExamIds, clean);
  }

  List<String> getSavedCustomTags() => List<String>.unmodifiable(
      _prefs.getStringList(_kSavedCustomTags) ?? const []);

  Future<List<String>> addSavedCustomTag(String tag) async {
    final cleaned = tag.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return getSavedCustomTags();
    final lower = cleaned.toLowerCase();
    final existing = getSavedCustomTags();
    if (existing.any((t) => t.toLowerCase() == lower)) return existing;
    final next = [...existing, cleaned];
    await _prefs.setStringList(_kSavedCustomTags, next);
    return next;
  }

  Future<List<String>> deleteSavedCustomTag(String tag) async {
    final lower = tag.trim().toLowerCase();
    final next = getSavedCustomTags()
        .where((t) => t.toLowerCase() != lower)
        .toList();
    await _prefs.setStringList(_kSavedCustomTags, next);
    return next;
  }

  Map<String, dynamic> exportBackupPreferences() {
    final reader = getReaderPreferences();
    return {
      'onboardingCompleted': isOnboardingCompleted,
      'activeExamId': activeExamId,
      'appThemeMode': themeMode.index,
      'isDarkMode': isDarkMode,
      'isTriageMode': isTriageMode,
      'isBackgroundSyncEnabled': isBackgroundSyncEnabled,
      'lastNotifiedEpoch': lastNotifiedEpoch,
      'ttsVoiceName': ttsVoiceName,
      'ttsVoiceLocale': ttsVoiceLocale,
      'preferredAiApp': preferredAiApp,
      'searchHistory': getSearchHistory(),
      'savedExamFocusIds': getSavedExamFocusIds(),
      'savedCustomTags': getSavedCustomTags(),
      'readerPreferences': {
        'surfaceTheme': reader.surfaceTheme.index,
        'fontStyle': reader.fontStyle.index,
        'fontSize': reader.fontSize,
        'lineHeight': reader.lineHeight,
        'autoMarkReadOnScroll': reader.autoMarkReadOnScroll,
      },
    };
  }

  Future<void> importBackupPreferences(
    Map<String, dynamic> data, {
    bool replaceHistory = false,
  }) async {
    if (data['onboardingCompleted'] is bool) {
      await setOnboardingCompleted(data['onboardingCompleted'] as bool);
    }
    if (data['activeExamId'] is String) {
      await setActiveExamId(data['activeExamId'] as String);
    }
    if (data['appThemeMode'] is int) {
      final idx = data['appThemeMode'] as int;
      await setThemeMode(
        AppThemeMode.values[idx.clamp(0, AppThemeMode.values.length - 1)],
      );
    } else if (data['isDarkMode'] is bool) {
      await setDarkMode(data['isDarkMode'] as bool);
    }
    if (data['isTriageMode'] is bool) {
      await setTriageMode(data['isTriageMode'] as bool);
    }
    if (data['isBackgroundSyncEnabled'] is bool) {
      await setBackgroundSyncEnabled(data['isBackgroundSyncEnabled'] as bool);
    }
    if (data['lastNotifiedEpoch'] is int) {
      await setLastNotifiedEpoch(data['lastNotifiedEpoch'] as int);
    }
    final voiceName = data['ttsVoiceName'] as String?;
    final voiceLocale = data['ttsVoiceLocale'] as String?;
    if (voiceName != null && voiceLocale != null) {
      await setTtsVoice(name: voiceName, locale: voiceLocale);
    }
    if (data['preferredAiApp'] is String) {
      await setPreferredAiApp(data['preferredAiApp'] as String);
    }
    if (data['savedExamFocusIds'] is List) {
      final saved = (data['savedExamFocusIds'] as List)
          .map((e) => e.toString())
          .toSet();
      if (saved.isNotEmpty) {
        await setSavedExamFocusIds(saved);
      }
    }
    if (data['savedCustomTags'] is List) {
      final incoming = (data['savedCustomTags'] as List)
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (replaceHistory) {
        await _prefs.setStringList(_kSavedCustomTags, incoming);
      } else {
        for (final t in incoming) {
          await addSavedCustomTag(t);
        }
      }
    }
    if (data['searchHistory'] is List) {
      final incoming = (data['searchHistory'] as List)
          .map((e) => e.toString().trim())
          .where((e) => e.length >= 2)
          .toList();
      if (replaceHistory) {
        await _prefs.setStringList(_kSearchHistory, incoming.take(12).toList());
      } else {
        final merged = <String>[...incoming];
        for (final existing in getSearchHistory()) {
          if (!merged.any((m) => m.toLowerCase() == existing.toLowerCase())) {
            merged.add(existing);
          }
        }
        await _prefs.setStringList(_kSearchHistory, merged.take(12).toList());
      }
    }
    final readerMap = data['readerPreferences'];
    if (readerMap is Map<String, dynamic>) {
      final themeIdx = (readerMap['surfaceTheme'] as num?)?.toInt() ?? 1;
      final fontIdx = (readerMap['fontStyle'] as num?)?.toInt() ?? 0;
      await saveReaderPreferences(
        ReaderPreferences(
          surfaceTheme: ReaderSurfaceTheme.values[
              themeIdx.clamp(0, ReaderSurfaceTheme.values.length - 1)],
          fontStyle: ReaderFontStyle
              .values[fontIdx.clamp(0, ReaderFontStyle.values.length - 1)],
          fontSize: (readerMap['fontSize'] as num?)?.toDouble() ?? 17.5,
          lineHeight: (readerMap['lineHeight'] as num?)?.toDouble() ?? 1.65,
          autoMarkReadOnScroll:
              readerMap['autoMarkReadOnScroll'] as bool? ?? true,
        ),
      );
    }
  }

  ReaderPreferences getReaderPreferences() {
    final themeIdx = _prefs.getInt(_kReaderSurfaceTheme) ?? 1;
    final fontIdx = _prefs.getInt(_kReaderFontStyle) ?? 0;

    return ReaderPreferences(
      surfaceTheme: ReaderSurfaceTheme
          .values[themeIdx.clamp(0, ReaderSurfaceTheme.values.length - 1)],
      fontStyle: ReaderFontStyle
          .values[fontIdx.clamp(0, ReaderFontStyle.values.length - 1)],
      fontSize: _prefs.getDouble(_kReaderFontSize) ?? 17.5,
      lineHeight: _prefs.getDouble(_kReaderLineHeight) ?? 1.65,
      autoMarkReadOnScroll: _prefs.getBool(_kAutoMarkRead) ?? true,
    );
  }

  Future<void> saveReaderPreferences(ReaderPreferences prefs) async {
    await _prefs.setInt(_kReaderSurfaceTheme, prefs.surfaceTheme.index);
    await _prefs.setInt(_kReaderFontStyle, prefs.fontStyle.index);
    await _prefs.setDouble(_kReaderFontSize, prefs.fontSize);
    await _prefs.setDouble(_kReaderLineHeight, prefs.lineHeight);
    await _prefs.setBool(_kAutoMarkRead, prefs.autoMarkReadOnScroll);
  }
}
