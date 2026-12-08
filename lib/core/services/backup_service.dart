import 'dart:convert';
import 'dart:io';

import 'package:feed_lens/core/repositories/feed_repository.dart';
import 'package:feed_lens/core/services/settings_service.dart';
import 'package:flutter/services.dart';

class BackupRestoreSummary {
  const BackupRestoreSummary({
    required this.sourcesRestored,
    required this.articlesRestored,
    required this.exportedAt,
  });

  final int sourcesRestored;
  final int articlesRestored;
  final DateTime? exportedAt;
}

class BackupService {
  static const MethodChannel _channel =
      MethodChannel('com.dheeru.feedlens/backup');
  static const int currentBackupVersion = 1;

  static Uint8List encodeBackupPayload({
    required Map<String, dynamic> settingsData,
    required Map<String, dynamic> databaseSnapshot,
    DateTime? exportedAt,
  }) {
    final envelope = {
      'app': 'feed_lens',
      'version': currentBackupVersion,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'settings': settingsData,
      'database': databaseSnapshot,
    };
    final jsonBytes = utf8.encode(jsonEncode(envelope));
    return Uint8List.fromList(gzip.encode(jsonBytes));
  }

  static Map<String, dynamic> decodeBackupPayload(Uint8List rawBytes) {
    List<int> jsonBytes;
    if (rawBytes.length >= 2 && rawBytes[0] == 0x1f && rawBytes[1] == 0x8b) {
      jsonBytes = gzip.decode(rawBytes);
    } else {
      jsonBytes = rawBytes;
    }
    final decoded = jsonDecode(utf8.decode(jsonBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup file format is invalid.');
    }
    if (decoded['app'] != 'feed_lens' || decoded['database'] is! Map) {
      throw const FormatException('This file is not a valid FeedLens backup.');
    }
    return decoded;
  }

  static Future<Uint8List> buildFullBackupBytes({
    required FeedRepository repository,
    required SettingsService settings,
  }) async {
    final dbSnapshot = await repository.exportBackupSnapshot();
    final settingsData = settings.exportBackupPreferences();
    return encodeBackupPayload(
      settingsData: settingsData,
      databaseSnapshot: dbSnapshot,
    );
  }

  static Future<BackupRestoreSummary> restoreFromBackupBytes({
    required Uint8List bytes,
    required FeedRepository repository,
    required SettingsService settings,
    required bool replaceExisting,
  }) async {
    final decoded = decodeBackupPayload(bytes);
    final dbMap = Map<String, dynamic>.from(decoded['database'] as Map);
    final counts = await repository.importBackupSnapshot(
      dbMap,
      replaceExisting: replaceExisting,
    );

    final settingsRaw = decoded['settings'];
    if (settingsRaw is Map) {
      await settings.importBackupPreferences(
        Map<String, dynamic>.from(settingsRaw),
        replaceHistory: replaceExisting,
      );
    }

    final exportedAtRaw = decoded['exportedAt']?.toString();
    return BackupRestoreSummary(
      sourcesRestored: counts.sourcesRestored,
      articlesRestored: counts.articlesRestored,
      exportedAt:
          exportedAtRaw != null ? DateTime.tryParse(exportedAtRaw) : null,
    );
  }

  static Future<String?> saveFileViaPicker({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/gzip',
  }) async {
    return _channel.invokeMethod<String>('saveFile', {
      'fileName': fileName,
      'mimeType': mimeType,
      'bytes': bytes,
    });
  }

  static Future<Uint8List?> pickFileViaPicker({
    String mimeType = '*/*',
  }) async {
    return _channel.invokeMethod<Uint8List>('pickFile', {
      'mimeType': mimeType,
    });
  }
}
