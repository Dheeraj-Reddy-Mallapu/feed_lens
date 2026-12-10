import 'dart:ui';

import 'package:feed_lens/core/db/app_database.dart';
import 'package:feed_lens/core/models/feed_models.dart';
import 'package:feed_lens/core/network/dio_client.dart';
import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

const String _periodicSyncUniqueName = 'feedlens_periodic_3h_sync';
const String _periodicSyncTaskName = 'syncExamFeedsTask';
const String _notificationChannelId = 'feedlens_exam_updates';
const String _notificationChannelName = 'Exam & Civic News Updates';

@pragma('vm:entry-point')
void feedLensBackgroundDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      DartPluginRegistrant.ensureInitialized();
      await BackgroundSyncService.runBackgroundSyncJob();
      return true;
    } catch (e) {
      debugPrint('FeedLens background sync error: $e');
      return false;
    }
  });
}

class BackgroundSyncService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static bool get _isMobileWorkmanagerSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> initialize({required bool enabled}) async {
    if (_initialized) return;
    _initialized = true;

    await _initNotifications();

    if (!_isMobileWorkmanagerSupported) return;

    await Workmanager().initialize(feedLensBackgroundDispatcher);
    if (enabled) {
      await schedulePeriodicSync();
    }
  }

  static Future<void> _initNotifications() async {
    if (kIsWeb) return;
    const androidInit = AndroidInitializationSettings('@drawable/ic_notification');
    const darwinInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );
    try {
      await _notifications.initialize(settings: initSettings);
    } catch (_) {
      // Ignore on unsupported desktop/test runners
    }
  }

  static Future<void> requestNotificationPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final androidImpl = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();
    } catch (_) {}
  }

  static Future<void> schedulePeriodicSync() async {
    if (!_isMobileWorkmanagerSupported) return;
    try {
      await Workmanager().registerPeriodicTask(
        _periodicSyncUniqueName,
        _periodicSyncTaskName,
        frequency: const Duration(hours: 3),
        flexInterval: const Duration(minutes: 30),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        constraints: Constraints(networkType: NetworkType.connected),
      );
    } catch (_) {}
  }

  static Future<void> cancelPeriodicSync() async {
    if (!_isMobileWorkmanagerSupported) return;
    try {
      await Workmanager().cancelByUniqueName(_periodicSyncUniqueName);
    } catch (_) {}
  }

  static Future<void> setEnabled(bool enabled) async {
    if (enabled) {
      await requestNotificationPermission();
      await schedulePeriodicSync();
    } else {
      await cancelPeriodicSync();
    }
  }

  @visibleForTesting
  static bool isWithinNotificationWindow(DateTime localTime) =>
      localTime.hour >= 6 && localTime.hour < 22;

  @visibleForTesting
  static ({String title, String body, List<String> inboxLines})
      formatNotificationContent({
    required List<ExamFeedArticle> articles,
    required String examLabel,
  }) {
    final top = articles.first;
    if (articles.length == 1) {
      final topTags = top.syllabusTags.take(2).join(' · ');
      return (
        title: top.title,
        body: top.rssSummary.isNotEmpty
            ? top.rssSummary
            : (topTags.isNotEmpty ? topTags : examLabel),
        inboxLines: const [],
      );
    }
    return (
      title: '${articles.length} new updates · $examLabel',
      body: top.title,
      inboxLines: articles.take(5).map((a) => '• ${a.title}').toList(),
    );
  }

  static Future<void> runBackgroundSyncJob() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    if (!settings.isOnboardingCompleted || !settings.isBackgroundSyncEnabled) {
      return;
    }

    final db = AppDatabase();
    try {
      final exams = await db.select(db.exams).get();
      final selectedExams = exams.where((e) => e.isSelected).toList();
      final selectedExamIds = selectedExams.map((e) => e.id).toList();
      if (selectedExamIds.isEmpty) return;

      final now = DateTime.now();
      final sinceEpoch = settings.lastNotifiedEpoch ??
          (now.subtract(const Duration(hours: 8)).millisecondsSinceEpoch ~/
              1000);

      final repo = FeedRepository(db: db, dio: DioClient.create());
      // Always sync RSS items even during quiet hours (10 PM - 6 AM) so
      // overnight stories are ready for the 6 AM morning brief.
      await repo.syncFeeds(examIds: selectedExamIds);

      if (!isWithinNotificationWindow(now)) {
        return;
      }

      final freshArticles = await db.getUnreadHighYieldSince(
        sinceEpoch: sinceEpoch,
        examIds: selectedExamIds,
        limit: 6,
      );

      if (freshArticles.isNotEmpty) {
        await _initNotifications();
        final examLabel = selectedExams.map((e) => e.shortName).join(' · ');
        final content = formatNotificationContent(
          articles: freshArticles,
          examLabel: examLabel,
        );

        final StyleInformation style;
        if (freshArticles.length == 1) {
          style = BigTextStyleInformation(
            content.body,
            contentTitle: content.title,
            summaryText: examLabel,
          );
        } else {
          style = InboxStyleInformation(
            content.inboxLines,
            contentTitle: '${freshArticles.length} new updates',
            summaryText: '$examLabel · Tap to read',
          );
        }

        final androidDetails = AndroidNotificationDetails(
          _notificationChannelId,
          _notificationChannelName,
          channelDescription:
              'Periodic updates for new exam and civic news articles',
          icon: '@drawable/ic_notification',
          color: const Color(0xFF1D266F),
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          styleInformation: style,
          autoCancel: true,
          ongoing: false,
        );

        await _notifications.show(
          id: 1001,
          title: content.title,
          body: content.body,
          notificationDetails: NotificationDetails(android: androidDetails),
        );
      }

      await settings.setLastNotifiedEpoch(
        now.millisecondsSinceEpoch ~/ 1000,
      );
    } finally {
      await db.close();
    }
  }
}
