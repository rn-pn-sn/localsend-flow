import 'dart:io';

import 'package:flutter/services.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:logging/logging.dart';

final _log = Logger('ClipboardNotice');

const _windowsChannel = MethodChannel('org.localsend.localsend_flow/clipboard_notice');
const _macChannel = MethodChannel('main-delegate-channel');
const _androidChannel = MethodChannel('org.localsend.localsend_flow/localsend');

/// How long the notice stays up. A repeat replaces it and starts this again.
const clipboardNoticeTimeoutMs = 4000;

int? _linuxNoticeId;

/// Shows [text] without writing it to the notification history and without opening the app.
/// Desktop plays the system notification sound. Mobile vibrates.
Future<void> showClipboardNotice(String text) async {
  try {
    if (Platform.isWindows) {
      await _windowsChannel.invokeMethod<void>('show', text);
    } else if (Platform.isLinux) {
      await _showLinuxNotice(text);
    } else if (Platform.isMacOS) {
      await _macChannel.invokeMethod<void>('showClipboardNotice', text);
    } else if (Platform.isAndroid) {
      await _androidChannel.invokeMethod<void>('showClipboardNotice', {
        'channel': flowLabels.autoAcceptMessages,
        'text': text,
      });
    } else if (Platform.isIOS) {
      await HapticFeedback.vibrate();
    }
  } catch (error, stack) {
    _log.warning('Could not show the clipboard notice', error, stack);
  }
}

Future<void> _showLinuxNotice(String text) async {
  final result = await Process.run('gdbus', [
    'call',
    '--session',
    '--dest',
    'org.freedesktop.Notifications',
    '--object-path',
    '/org/freedesktop/Notifications',
    '--method',
    'org.freedesktop.Notifications.Notify',
    'LocalFlow',
    '${_linuxNoticeId ?? 0}',
    '',
    'LocalFlow',
    text,
    '[]',
    '{"transient": <true>, "sound-name": <"message-new-instant">}',
    '$clipboardNoticeTimeoutMs',
  ]);
  if (result.exitCode != 0) {
    _log.warning('Clipboard notice was not shown: ${result.stderr}');
    return;
  }
  final id = RegExp(r'uint32\s+(\d+)').firstMatch(result.stdout.toString());
  if (id != null) {
    _linuxNoticeId = int.parse(id.group(1)!);
  }
}
