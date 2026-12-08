import 'dart:ui';

import 'package:feed_lens/core/db/app_database.dart';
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
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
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
    await Workmanager().registerPeriodicTask(
      _periodicSyncUniqueName,
      _periodicSyncTaskName,
      frequency: const Duration(hours: 3),
      flexInterval: const Duration(minutes: 30),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  static Future<void> cancelPeriodicSync() async {
    if (!_isMobileWorkmanagerSupported) return;
    await Workmanager().cancelByUniqueName(_periodicSyncUniqueName);
  }

  static Future<void> setEnabled(bool enabled) async {
    if (enabled) {
      await requestNotificationPermission();
      await schedulePeriodicSync();
    } else {
      await cancelPeriodicSync();
    }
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

      final sinceEpoch = settings.lastNotifiedEpoch ??
          (DateTime.now()
                  .subtract(const Duration(hours: 3))
                  .millisecondsSinceEpoch ~/
              1000);

      final repo = FeedRepository(db: db, dio: DioClient.create());
      // Fetch RSS feed items only; full article extraction happens on demand
      await repo.syncFeeds(examIds: selectedExamIds);

      final freshArticles = await db.getUnreadHighYieldSince(
        sinceEpoch: sinceEpoch,
        examIds: selectedExamIds,
        limit: 6,
      );

      if (freshArticles.isNotEmpty) {
        await _initNotifications();
        final examLabel = selectedExams.map((e) => e.shortName).join(' · ');
        final top = freshArticles.first;
        final topTags = top.syllabusTags.take(2).join(' · ');

        late final String title;
        late final String body;
        late final StyleInformation style;

        if (freshArticles.length == 1) {
          title = '${top.sourceTitle}${topTags.isNotEmpty ? ' · $topTags' : ''}';
          body = top.title;
          final bigBody = top.rssSummary.isNotEmpty
              ? '${top.title}\n\n${top.rssSummary}'
              : top.title;
          style = BigTextStyleInformation(
            bigBody,
            contentTitle: title,
            summaryText: examLabel,
          );
        } else {
          title = '${freshArticles.length} new updates · $examLabel';
          body = '${top.sourceTitle}: ${top.title}';
          final lines = freshArticles.take(5).map((a) {
            final publisher = a.sourcePublisher.isNotEmpty
                ? a.sourcePublisher
                : a.sourceTitle;
            return '• [$publisher] ${a.title}';
          }).toList();
          style = InboxStyleInformation(
            lines,
            contentTitle: '${freshArticles.length} New Updates',
            summaryText: '$examLabel · Tap to read',
          );
        }

        final androidDetails = AndroidNotificationDetails(
          _notificationChannelId,
          _notificationChannelName,
          channelDescription:
              'Periodic updates for new exam and civic news articles',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          styleInformation: style,
          autoCancel: true,
          ongoing: false,
        );

        await _notifications.show(
          id: 1001,
          title: title,
          body: body,
          notificationDetails: NotificationDetails(android: androidDetails),
        );
      }

      await settings.setLastNotifiedEpoch(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
    } finally {
      await db.close();
    }
  }
}
