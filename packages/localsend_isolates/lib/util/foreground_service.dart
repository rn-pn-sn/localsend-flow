import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:localsend_isolates/util/future_queue.dart';
import 'package:logging/logging.dart';

final _logger = Logger('ForegroundService');

const _channelId = 'localsend_foreground_service';

/// Separate from [_channelId]. That channel was already created at low importance, which Android
/// will not change, and the listening notice has to peek when the app loses focus.
/// The first listen channel played a sound. Android will not mute a channel that already exists,
/// so this id is new and the old one is deleted on startup.
const _listenChannelId = 'flow_background_active_v2';

const _serviceId = 1;

/// Monochrome launcher art. The adaptive icon does not draw as a notification small icon.
const _notificationIcon = NotificationIcon(metaDataName: 'org.localsend.localsend_flow.notification_icon');

/// Notifications cannot sensibly be redrawn as often as transfer progress arrives.
const _updateInterval = Duration(milliseconds: 500);

/// An Android foreground service that keeps the app process alive.
class ForegroundService {
  ForegroundService._();

  /// Start, update and stop must not overlap, otherwise they would read a [_running] flag that
  /// a still pending action is about to change.
  static final _queue = FutureQueue(
    onError: (e, st) => _logger.warning('Foreground service operation failed', e, st),
  );

  static bool _running = false;
  static bool _transferUsingService = false;
  static bool _askedNotificationPermission = false;
  static DateTime? _lastUpdate;
  static String? _lastTitle;
  static String? _lastText;

  /// [FLOW] While set, [stop] keeps the service and restores this text when the notice should be showing.
  static ({String channelName, String title, String text})? _backgroundListen;

  /// [FLOW] False while the app is in front. The notice is posted only after focus leaves.
  static bool _listenVisible = false;

  /// [FLOW] True while a request heads-up is on screen, so the two notices are not shown together.
  static bool _listenSuppressed = false;

  /// The service exists on Android only. On iOS the app keeps running in the background anyway,
  /// and on desktop there is nothing to keep alive.
  static bool get _isSupported => defaultTargetPlatform == TargetPlatform.android;

  /// Whether the service is currently keeping the process alive.
  static bool get isRunning => _running;

  /// Whether [updateNotification] would actually forward an update right now.
  /// Lets callers skip building a text that gets throttled away anyway.
  static bool get shouldUpdateNotification {
    if (!_isSupported || !_running) {
      return false;
    }
    final lastUpdate = _lastUpdate;
    return lastUpdate == null || DateTime.now().difference(lastUpdate) >= _updateInterval;
  }

  /// Starts the service and shows the notification. Does nothing if it is already running.
  ///
  /// [channelName] is shown in the Android notification settings and is only read the first time
  /// the service starts, because the notification channel is created once per app installation.
  static void start({
    required String channelName,
    required String title,
    required String text,
  }) {
    if (!_isSupported) {
      return;
    }

    _lastUpdate = null;
    _lastTitle = null;
    _lastText = null;
    _queue.add(() async {
      if (_running) {
        // [FLOW] The transfer joined a service that background receive already started.
        _transferUsingService = true;
        return;
      }

      final started = await _startNow(channelName: channelName, title: title, text: text);
      if (started) {
        _transferUsingService = true;
      }
    });
  }

  /// [FLOW] Pins the listening notification, or clears it.
  /// A null [title] releases the pin. The notice stays hidden until [setBackgroundListenShown]
  /// says the app has left the foreground, and while [setBackgroundListenSuppressed] is set.
  /// A transfer that is already running keeps its own text until it ends.
  static void setBackgroundListen({required String? channelName, required String? title, required String? text}) {
    if (!_isSupported) {
      return;
    }

    _queue.add(() async {
      if (title == null || text == null || channelName == null) {
        _backgroundListen = null;
        _listenSuppressed = false;
        await _applyListenVisibility();
        return;
      }

      _backgroundListen = (channelName: channelName, title: title, text: text);
      await _applyListenVisibility();
    });
  }

  /// [FLOW] Shows or hides the listening notice as the app gains and loses focus.
  /// Coming back to the foreground also ends a request-alert suppression.
  static void setBackgroundListenShown(bool shown) {
    if (!_isSupported) {
      return;
    }

    _queue.add(() async {
      _listenVisible = shown;
      if (!shown) {
        _listenSuppressed = false;
      }
      await _applyListenVisibility();
    });
  }

  /// [FLOW] Hides the listening notice while a request heads-up is up, then brings it back.
  /// The returned future completes once the notice has actually been removed or restored.
  static Future<void> setBackgroundListenSuppressed(bool suppressed) {
    if (!_isSupported) {
      return Future<void>.value();
    }

    final done = Completer<void>();
    _queue.add(() async {
      try {
        _listenSuppressed = suppressed;
        await _applyListenVisibility();
      } finally {
        if (!done.isCompleted) {
          done.complete();
        }
      }
    });
    return done.future;
  }

  /// [FLOW] Asks for notification permission once, while the user is still in the app.
  static void ensureNotificationPermission() {
    if (!_isSupported) {
      return;
    }

    _queue.add(_requestNotificationPermission);
  }

  static Future<void> _applyListenVisibility() async {
    final listen = _backgroundListen;
    final show = listen != null && _listenVisible && !_listenSuppressed;
    if (!show) {
      if (_running && !_transferUsingService) {
        await _stopNow();
      }
      return;
    }

    if (!_running) {
      await _startNow(channelName: listen.channelName, title: listen.title, text: listen.text, headsUp: true);
      return;
    }

    if (_transferUsingService) {
      return;
    }
    if (_lastTitle == listen.title && _lastText == listen.text) {
      return;
    }
    await _updateNow(title: listen.title, text: listen.text);
  }

  /// Updates the notification.
  /// Throttled to [_updateInterval]; calls before the service is running are dropped.
  ///
  /// The [title] can change while the service runs, because what the service is keeping alive
  /// may change without it ever stopping.
  static void updateNotification({required String title, required String text}) {
    if (!_isSupported) {
      return;
    }

    final now = DateTime.now();
    final lastUpdate = _lastUpdate;
    if (lastUpdate != null && now.difference(lastUpdate) < _updateInterval) {
      return;
    }
    _lastUpdate = now;

    if (title == _lastTitle && text == _lastText) {
      return;
    }
    _lastTitle = title;
    _lastText = text;

    _queue.add(() async {
      if (!_running) {
        return;
      }

      final result = await FlutterForegroundTask.updateService(notificationTitle: title, notificationText: text);
      if (result is ServiceRequestFailure) {
        _logger.warning('Could not update the foreground service', result.error);
      }
    });
  }

  /// Stops the service and removes the notification. Does nothing if it is not running.
  static void stop() {
    if (!_isSupported) {
      return;
    }

    _queue.add(() async {
      if (!_running) {
        return;
      }

      _transferUsingService = false;
      // [FLOW] Background receive keeps the process up and returns to the listening text
      // when that notice is supposed to be on screen.
      final listen = _backgroundListen;
      if (listen != null && _listenVisible && !_listenSuppressed) {
        if (_lastTitle != listen.title || _lastText != listen.text) {
          await _updateNow(title: listen.title, text: listen.text);
        }
        return;
      }

      await _stopNow();
    });
  }

  static Future<bool> _startNow({
    required String channelName,
    required String title,
    required String text,
    bool headsUp = false,
  }) async {
    await _requestNotificationPermission();
    _configure(channelName: channelName, headsUp: headsUp);

    final result = await FlutterForegroundTask.startService(
      serviceId: _serviceId,
      serviceTypes: const [ForegroundServiceTypes.dataSync],
      notificationTitle: title,
      notificationText: text,
      notificationIcon: _notificationIcon,
    );

    if (result is ServiceRequestFailure) {
      // Most likely the app was in the background (Android 12+ forbids starting a foreground
      // service from there). Whatever the service was meant to protect is unaffected.
      _logger.warning('Could not start the foreground service', result.error);
      return false;
    }

    _running = true;
    _lastTitle = title;
    _lastText = text;
    return true;
  }

  static Future<void> _updateNow({required String title, required String text}) async {
    _lastUpdate = DateTime.now();
    _lastTitle = title;
    _lastText = text;
    final result = await FlutterForegroundTask.updateService(notificationTitle: title, notificationText: text);
    if (result is ServiceRequestFailure) {
      _logger.warning('Could not update the foreground service', result.error);
    }
  }

  static Future<void> _stopNow() async {
    _running = false;
    _transferUsingService = false;
    _lastUpdate = null;
    _lastTitle = null;
    _lastText = null;
    final result = await FlutterForegroundTask.stopService();
    if (result is ServiceRequestFailure) {
      _logger.warning('Could not stop the foreground service', result.error);
    }
  }

  static void _configure({required String channelName, required bool headsUp}) {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: headsUp ? _listenChannelId : _channelId,
        channelName: channelName,
        channelImportance: headsUp ? NotificationChannelImportance.HIGH : NotificationChannelImportance.LOW,
        priority: headsUp ? NotificationPriority.HIGH : NotificationPriority.LOW,
        // A fresh start still peeks. Later progress updates on the same notice stay quiet.
        onlyAlertOnce: true,
        playSound: false,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        // The work happens in the other isolates, so the service has nothing to do on its own.
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  /// Android 13+ needs this permission to show the notification.
  /// The service itself runs either way, so a missing permission is not treated as an error.
  ///
  /// Must not overlap with another permission request: Android cancels the pending dialog and
  /// reports an empty result, which the plugin surfaces as a `PermissionRequestCancelledException`.
  static Future<void> _requestNotificationPermission() async {
    if (_askedNotificationPermission) {
      return;
    }
    _askedNotificationPermission = true;
    try {
      // Only ask while the user has not decided yet. Once permanently denied, the permission can
      // only be changed in the system settings and asking again silently resolves to denied.
      if (await FlutterForegroundTask.checkNotificationPermission() == NotificationPermission.denied) {
        await FlutterForegroundTask.requestNotificationPermission();
      }
    } catch (e) {
      _logger.warning('Could not request the notification permission', e);
    }
  }
}
