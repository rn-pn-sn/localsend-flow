import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:localsend_app/flow/favorites/flow_action_icon_linux.dart';
import 'package:localsend_app/flow/favorites/flow_action_icon_windows.dart';
import 'package:localsend_app/flow/receive/flow_action_open.dart';
import 'package:logging/logging.dart';

final _logger = Logger('FlowActionIcon');

/// PNG bytes for [action], or null when this platform has no icon for it.
/// A desktop [action] is a file path. An Android [action] is a package name.
Future<Uint8List?> extractFlowActionIcon(String action) async {
  try {
    if (Platform.isAndroid) {
      final bytes = await flowActionAndroidChannel.invokeMethod<Uint8List>('appIcon', {'package': action});
      if (bytes == null || bytes.isEmpty) {
        return null;
      }
      return bytes;
    }
    if (!File(action).existsSync()) {
      return null;
    }
    if (Platform.isWindows) {
      return windowsFileIcon(action);
    }
    if (Platform.isLinux) {
      return linuxFileIcon(action);
    }
    if (Platform.isMacOS) {
      final bytes = await flowActionMacChannel.invokeMethod<Uint8List>('flowActionIcon', action);
      if (bytes == null || bytes.isEmpty) {
        return null;
      }
      return bytes;
    }
    return null;
  } catch (e, st) {
    _logger.warning('Reading a flow action icon failed', e, st);
    return null;
  }
}
