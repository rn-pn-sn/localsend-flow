import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';
import 'package:localsend_app/provider/persistence_provider.dart';
import 'package:localsend_app/provider/window_dimensions_provider.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/util/native/tray_helper.dart';
import 'package:logging/logging.dart';

final _logger = Logger('WindowsLocalFlowStartup');

PersistenceService? _persistence;
bool _startHidden = false;
bool _pending = false;
bool _scheduled = false;

/// Windows plus LocalFlow: a transparent scaffold can leave the hidden startup resize on an empty frame.
bool shouldDeferWindowsLocalFlowPlacement({
  required bool isWindows,
  required ColorMode colorMode,
}) {
  return isWindows && colorMode == ColorMode.localflow;
}

/// Remembers that size and show wait until LocalFlow has painted an opaque frame.
void deferWindowsLocalFlowStartup({
  required PersistenceService persistence,
  required bool startHidden,
}) {
  _persistence = persistence;
  _startHidden = startHidden;
  _pending = true;
  _scheduled = false;
}

/// After the first frame, applies the saved placement and shows the window unless startup was hidden.
void scheduleWindowsLocalFlowStartup() {
  if (!_pending || _scheduled) {
    return;
  }
  _scheduled = true;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(completeWindowsLocalFlowStartup());
  });
}

/// Sizes the window, then shows it unless [startHidden] was set. Safe to call more than once.
Future<void> completeWindowsLocalFlowStartup() async {
  if (!_pending) {
    return;
  }
  _pending = false;
  final persistence = _persistence;
  if (persistence == null) {
    return;
  }

  try {
    await WindowDimensionsController(persistence).initDimensionsConfiguration();
    if (_startHidden) {
      await hideToTray();
    } else {
      await showFromTray();
    }
  } catch (e) {
    _logger.warning('Failed to finish LocalFlow window startup', e);
  }
}

/// Clears deferred startup. Tests only.
@visibleForTesting
void resetWindowsLocalFlowStartup() {
  _persistence = null;
  _startHidden = false;
  _pending = false;
  _scheduled = false;
}

/// Whether startup is still waiting for the first opaque frame. Tests only.
@visibleForTesting
bool get windowsLocalFlowStartupPending => _pending;

/// Current Windows + LocalFlow check used by [preInit].
bool shouldDeferWindowsLocalFlowStartup(ColorMode colorMode) {
  return shouldDeferWindowsLocalFlowPlacement(
    isWindows: checkPlatform([TargetPlatform.windows]),
    colorMode: colorMode,
  );
}
