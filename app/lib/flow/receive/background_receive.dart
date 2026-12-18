import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:localsend_app/flow/brand/flow_app_name.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/background_receive_choice.dart';
import 'package:localsend_app/flow/receive/flow_action.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_isolates/util/foreground_service.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _logger = Logger('BackgroundReceive');

const _prefsKey = 'flow_background_receive';

/// True once the user has turned background receive on. Read when the activity is destroyed:
/// the server and discovery stay up, so a closed app can still take a file.
bool _keepsProcess = false;

/// Whether closing the activity should leave the process listening.
bool backgroundReceiveKeepsProcess() => _keepsProcess;
const _channel = MethodChannel('org.localsend.localsend_flow/localsend');

final _silentSessions = <String>{};

/// A tap both opens the app and dismisses the request notice. Wait long enough for that resume
/// to land before putting the listening notice back; a swipe leaves the app in the background.
const _restoreAfterAlert = Duration(milliseconds: 500);

bool _alertDismissHandlerReady = false;

/// The setting is absent until the user turns it on.
Future<bool> isBackgroundReceiveEnabled() async {
  if (!checkPlatform([TargetPlatform.android])) {
    return false;
  }
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_prefsKey) ?? false;
}

/// Saves the setting. The listening notice appears later, when the app leaves the foreground.
Future<void> setBackgroundReceiveEnabled(bool enabled) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_prefsKey, enabled);
  _keepsProcess = enabled;
  if (enabled) {
    ForegroundService.ensureNotificationPermission();
    _armBackgroundReceive();
  } else {
    ForegroundService.setBackgroundListen(channelName: null, title: null, text: null);
  }
}

/// Arms the listening notice when the setting is already on.
/// Called during startup, while the process is still in the foreground, so nothing is posted yet.
Future<void> restoreBackgroundReceive() async {
  if (!checkPlatform([TargetPlatform.android])) {
    return;
  }
  _ensureAlertDismissHandler();
  _keepsProcess = await isBackgroundReceiveEnabled();
  if (!_keepsProcess) {
    return;
  }
  ForegroundService.ensureNotificationPermission();
  _armBackgroundReceive();
  final state = WidgetsBinding.instance.lifecycleState;
  if (state == AppLifecycleState.inactive || state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
    ForegroundService.setBackgroundListenShown(true);
  }
}

/// Posts the listening notice when focus leaves, and removes it when focus returns.
void onBackgroundReceiveLifecycle(AppLifecycleState state) {
  if (!checkPlatform([TargetPlatform.android])) {
    return;
  }
  if (state == AppLifecycleState.detached) {
    return;
  }
  final inBackground = state == AppLifecycleState.inactive || state == AppLifecycleState.hidden || state == AppLifecycleState.paused;
  if (!inBackground) {
    unawaited(_cancelRequestAlert());
  }
  ForegroundService.setBackgroundListenShown(inBackground);
}

/// True when the app is not on screen. A missing lifecycle state counts as still in front.
bool get appIsInBackground {
  final state = WidgetsBinding.instance.lifecycleState;
  return state != null && state != AppLifecycleState.resumed;
}

/// The name shown in a notification: one file, a message, or a count.
String backgroundFileLabel({required bool isMessage, required String? message, required List<String> names}) {
  if (isMessage) {
    final text = (message ?? '').trim();
    if (text.length <= 80) {
      return text;
    }
    return '${text.substring(0, 80)}…';
  }
  if (names.length == 1) {
    return names.single;
  }
  return flowLabels.backgroundFiles(count: names.length);
}

/// Result of [takeBackgroundReceive].
class BackgroundReceiveTakeover {
  final bool handled;
  final bool suppressQuickSave;

  const BackgroundReceiveTakeover({this.handled = false, this.suppressQuickSave = false});
}

/// Handles an incoming request when background receive is on and the app is not in front.
/// [handled] means the caller must stop: the file was accepted or declined here.
/// [suppressQuickSave] means the request still needs the usual screen, without auto-accept.
Future<BackgroundReceiveTakeover> takeBackgroundReceive({
  required bool enabled,
  required bool inBackground,
  required bool isFavorite,
  required bool quickSave,
  required bool duplicate,
  required FavoriteFlow? matchedFlow,
  required String sessionId,
  required String senderAlias,
  required String fileLabel,
  required void Function(FavoriteFlow? flow) applyFlow,
  required Future<void> Function() accept,
  required void Function() decline,
}) async {
  final choice = backgroundReceiveChoice(
    enabled: enabled,
    inBackground: inBackground,
    isFavorite: isFavorite,
    quickSave: quickSave,
    duplicate: duplicate,
  );
  switch (choice) {
    case BackgroundReceiveChoice.usual:
      return const BackgroundReceiveTakeover();
    case BackgroundReceiveChoice.declineDuplicate:
      decline();
      await _alert(flowLabels.duplicateBlocked(name: fileLabel));
      return const BackgroundReceiveTakeover(handled: true);
    case BackgroundReceiveChoice.silent:
      _silentSessions.add(sessionId);
      applyFlow(matchedFlow);
      await accept();
      return const BackgroundReceiveTakeover(handled: true);
    case BackgroundReceiveChoice.ask:
      await ForegroundService.setBackgroundListenSuppressed(true);
      await _alert(flowLabels.backgroundIncoming(sender: senderAlias, name: fileLabel));
      return const BackgroundReceiveTakeover(suppressQuickSave: true);
  }
}

/// Notifies about a silent session and reports whether the caller should skip the usual page reset.
/// A successful session with an action that opened shows nothing.
Future<bool> finishBackgroundReceive({
  required String sessionId,
  required bool ranFlowAction,
  required bool hasError,
  required String fileLabel,
}) async {
  if (!_silentSessions.remove(sessionId)) {
    return false;
  }
  if (hasError) {
    await _alert(flowLabels.backgroundTransferFailed(name: fileLabel));
  } else if (!ranFlowAction) {
    await _alert(flowLabels.backgroundReceived(name: fileLabel));
  } else if (consumeFlowActionOpenFailed()) {
    await _alert(flowLabels.actionFailed);
  }
  return true;
}

void _armBackgroundReceive() {
  final labels = flowLabels;
  ForegroundService.setBackgroundListen(
    channelName: labels.backgroundReceive,
    title: labels.backgroundActive,
    text: labels.backgroundOpenHint,
  );
}

void _ensureAlertDismissHandler() {
  if (_alertDismissHandlerReady) {
    return;
  }
  _alertDismissHandlerReady = true;
  _channel.setMethodCallHandler((call) async {
    if (call.method == 'backgroundReceiveAlertDismissed') {
      _restoreListeningAfterAlert();
    }
  });
}

void _restoreListeningAfterAlert() {
  unawaited(_restoreListeningLater());
}

Future<void> _restoreListeningLater() async {
  await Future<void>.delayed(_restoreAfterAlert);
  await ForegroundService.setBackgroundListenSuppressed(false);
}

Future<void> _cancelRequestAlert() async {
  try {
    await _channel.invokeMethod<void>('cancelBackgroundReceiveAlert');
  } catch (e, st) {
    _logger.warning('Could not dismiss the request notification', e, st);
  }
}

Future<void> _alert(String body) async {
  try {
    await _channel.invokeMethod<void>('showBackgroundReceiveAlert', {
      'channel': flowLabels.backgroundReceive,
      'title': flowAppName,
      'body': body,
    });
  } catch (e, st) {
    _logger.warning('Could not show the background receive notification', e, st);
  }
}
