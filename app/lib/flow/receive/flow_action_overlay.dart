import 'package:flutter/foundation.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:logging/logging.dart';
import 'package:permission_handler/permission_handler.dart';

final _logger = Logger('FlowActionOverlay');

/// Android blocks opening another app while LocalFlow is in the background,
/// unless the user has allowed display over other apps.
Future<void> ensureFlowActionOverlay() async {
  if (kIsWeb || !checkPlatform([TargetPlatform.android])) {
    return;
  }
  try {
    if (await Permission.systemAlertWindow.isGranted) {
      return;
    }
    await Permission.systemAlertWindow.request();
  } catch (e, st) {
    _logger.warning('Could not ask for display over other apps', e, st);
  }
}
