import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Copy for the ongoing notification. Pure functions so the strings are testable
/// and so the notification and the in-app HUD can never drift apart.
class RecordingNotification {
  const RecordingNotification._();

  static const idleTitle = 'MileLog · watching for drives';
  static const recordingTitle = 'Recording drive';

  static String text({required bool recording, required double miles}) => recording
      ? '${miles.toStringAsFixed(1)} mi · tap to mark business or personal'
      : 'Waiting for a drive — no GPS use while parked';

  static String title({required bool recording}) =>
      recording ? recordingTitle : idleTitle;
}

/// Thin wrapper over the Android foreground service.
///
/// Why a foreground service at all: a location-type service is the only thing
/// that keeps the process alive with the screen off, which is exactly the
/// failure the incumbents' one-star reviews describe. The service also owns the
/// notification, so "is it recording?" is answerable from the lock screen.
abstract class LiveRecordingService {
  Future<void> start();
  Future<void> update({required bool recording, required double miles});
  Future<void> stop();
  bool get isSupported;
}

class ForegroundRecordingService implements LiveRecordingService {
  static const int _serviceId = 7109;
  static const String _channelId = 'milelog_tracking';
  static const String _channelName = 'Drive recording';

  bool _initialized = false;
  bool _running = false;

  @override
  bool get isSupported => Platform.isAndroid || Platform.isIOS;

  void _init() {
    if (_initialized) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: _channelId,
        channelName: _channelName,
        channelDescription:
            'Shows live miles while MileLog records a drive.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
        visibility: NotificationVisibility.VISIBILITY_PUBLIC,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        // No periodic Dart task: the location stream drives everything. The
        // service exists to keep the process alive and own the notification.
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: true,
        allowWakeLock: true,
        allowWifiLock: false,
        allowAutoRestart: true,
      ),
    );
    _initialized = true;
  }

  @override
  Future<void> start() async {
    if (!isSupported) return;
    _init();
    if (_running || await FlutterForegroundTask.isRunningService) {
      _running = true;
      return;
    }
    final result = await FlutterForegroundTask.startService(
      serviceId: _serviceId,
      serviceTypes: const [ForegroundServiceTypes.location],
      notificationTitle: RecordingNotification.title(recording: false),
      notificationText: RecordingNotification.text(recording: false, miles: 0),
      notificationButtons: const [NotificationButton(id: 'stop', text: 'Stop')],
    );
    _running = result is ServiceRequestSuccess;
  }

  @override
  Future<void> update({required bool recording, required double miles}) async {
    if (!_running) return;
    try {
      await FlutterForegroundTask.updateService(
        notificationTitle: RecordingNotification.title(recording: recording),
        notificationText: RecordingNotification.text(recording: recording, miles: miles),
      );
    } catch (_) {
      // Updating a dead notification is not worth crashing a recording over.
    }
  }

  @override
  Future<void> stop() async {
    if (!isSupported || !_running) return;
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } catch (_) {
      // ignore
    }
    _running = false;
  }
}

/// Used in tests and on platforms without a service.
class NoopRecordingService implements LiveRecordingService {
  int starts = 0;
  int stops = 0;
  final List<String> updates = <String>[];

  @override
  bool get isSupported => false;

  @override
  Future<void> start() async => starts++;

  @override
  Future<void> update({required bool recording, required double miles}) async {
    updates.add('${RecordingNotification.title(recording: recording)}|'
        '${RecordingNotification.text(recording: recording, miles: miles)}');
  }

  @override
  Future<void> stop() async => stops++;
}
