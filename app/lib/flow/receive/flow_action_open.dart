import 'dart:io';

import 'package:flutter/services.dart';
import 'package:localsend_app/flow/brand/flow_app_name.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/flow_action_open_windows.dart' deferred as flow_action_windows;
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

final _logger = Logger('FlowActionOpen');

const flowActionMacChannel = MethodChannel('main-delegate-channel');
const flowActionAndroidChannel = MethodChannel('org.localsend.localsend_flow/localsend');

/// Desktop can open a chosen file. Android can launch an installed app. iOS can do neither.
bool get flowActionSupported {
  return checkPlatformIsDesktop() || checkPlatform([TargetPlatform.android]);
}

/// Opens [action]. A desktop value is a file path. An Android value is a package name.
/// [files] are the saved paths to hand over. An empty list launches the action alone.
Future<bool> openFlowAction(String action, [List<String> files = const []]) async {
  try {
    if (checkPlatform([TargetPlatform.android])) {
      final launched = await flowActionAndroidChannel.invokeMethod<bool>('launchApp', {
        'package': action,
        'files': files,
        'deferredChannel': flowLabels.backgroundReceive,
        'deferredTitle': flowAppName,
        'deferredBody': flowLabels.actionTapToRun,
      });
      return launched ?? false;
    }
    if (checkPlatform([TargetPlatform.macOS])) {
      return await flowActionMacChannel.invokeMethod<bool>('openFlowAction', {'path': action, 'files': files}) ?? false;
    }
    if (checkPlatform([TargetPlatform.linux])) {
      return await _openLinux(action, files);
    }
    if (checkPlatform([TargetPlatform.windows])) {
      // Loaded only on Windows: the launcher binds Win32 and must not open kernel32 on Linux tests.
      await flow_action_windows.loadLibrary();
      return flow_action_windows.openWindowsFlowAction(action, files);
    }
    return false;
  } catch (e, st) {
    _logger.warning('Opening a flow action failed', e, st);
    return false;
  }
}

/// Keeps a security-scoped bookmark so a later launch can still open [path].
Future<void> saveFlowActionAccess(String path) async {
  if (!checkPlatform([TargetPlatform.macOS])) {
    return;
  }
  try {
    await flowActionMacChannel.invokeMethod<void>('saveFlowActionAccess', path);
  } catch (e, st) {
    _logger.warning('Saving access for a flow action failed', e, st);
  }
}

/// Drops the bookmark for [path] when the action is cleared or replaced.
Future<void> releaseFlowActionAccess(String path) async {
  if (!checkPlatform([TargetPlatform.macOS])) {
    return;
  }
  try {
    await flowActionMacChannel.invokeMethod<void>('forgetFlowActionAccess', path);
  } catch (e, st) {
    _logger.warning('Releasing access for a flow action failed', e, st);
  }
}

/// `xdg-open` does not run a binary, so an executable is started on its own.
/// A `.desktop` file stays with `xdg-open` even when it has an execute bit.
/// Saved [files] go to the executable, or to `gio launch` for a `.desktop` file.
/// Any other target cannot take them, so the launch fails instead of opening the action alone.
Future<bool> _openLinux(String path, List<String> files) async {
  final file = File(path);
  if (!file.existsSync()) {
    return false;
  }
  final desktop = path.toLowerCase().endsWith('.desktop');
  final executable = (file.statSync().mode & 0x49) != 0;
  if (files.isNotEmpty) {
    if (executable && !desktop) {
      await Process.start(path, files, mode: ProcessStartMode.detached, workingDirectory: p.dirname(path));
      return true;
    }
    if (desktop) {
      await Process.start('gio', ['launch', path, ...files], mode: ProcessStartMode.detached);
      return true;
    }
    return false;
  }
  if (executable && !desktop) {
    await Process.start(path, const [], mode: ProcessStartMode.detached, workingDirectory: p.dirname(path));
  } else {
    await Process.start('xdg-open', [path], mode: ProcessStartMode.detached);
  }
  return true;
}
