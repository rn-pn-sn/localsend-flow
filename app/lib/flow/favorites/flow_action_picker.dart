import 'dart:async';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/flow_action_icon_cache.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/flow_action_open.dart';
import 'package:localsend_app/flow/receive/flow_action_overlay.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:logging/logging.dart';

final _logger = Logger('FlowActionPicker');

class _InstalledApp {
  final String packageName;
  final String label;

  const _InstalledApp(this.packageName, this.label);
}

/// Asks for the action this device can store.
/// Desktop returns an absolute path. Android returns a package name. Cancelling returns null.
Future<String?> pickFlowAction(BuildContext context) async {
  if (checkPlatform([TargetPlatform.android])) {
    final app = await _pickInstalledApp(context);
    if (app == null) {
      return null;
    }
    await cacheFlowActionIcon(app.packageName, label: app.label);
    await ensureFlowActionOverlay();
    return app.packageName;
  }
  if (!checkPlatformIsDesktop()) {
    return null;
  }
  final file = await openFile();
  final path = file?.path;
  if (path == null || path.isEmpty) {
    return null;
  }
  await saveFlowActionAccess(path);
  await cacheFlowActionIcon(path);
  return path;
}

Future<_InstalledApp?> _pickInstalledApp(BuildContext context) async {
  final apps = await _launchableApps();
  if (!context.mounted || apps.isEmpty) {
    return null;
  }
  return showDialog<_InstalledApp>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(flowLabels.action),
        content: SizedBox(
          width: 360,
          height: 420,
          child: ListView.builder(
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final app = apps[index];
              return ListTile(
                leading: _AppIcon(packageName: app.packageName),
                title: Text(app.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.pop(context, app),
              );
            },
          ),
        ),
      );
    },
  );
}

Future<List<_InstalledApp>> _launchableApps() async {
  try {
    final raw = await flowActionAndroidChannel.invokeMethod<List<dynamic>>('listLaunchableApps');
    if (raw == null) {
      return const [];
    }
    return [
      for (final entry in raw)
        if (entry is Map && entry['package'] is String && entry['label'] is String)
          _InstalledApp(entry['package'] as String, entry['label'] as String),
    ];
  } catch (e, st) {
    _logger.warning('Listing installed apps failed', e, st);
    return const [];
  }
}

class _AppIcon extends StatefulWidget {
  final String packageName;

  const _AppIcon({required this.packageName});

  @override
  State<_AppIcon> createState() => _AppIconState();
}

class _AppIconState extends State<_AppIcon> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final bytes = await peekFlowActionIcon(widget.packageName);
    if (!mounted) {
      return;
    }
    setState(() => _bytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes == null) {
      return const SizedBox(width: 24, height: 24, child: Icon(Icons.android, size: 24));
    }
    return Image.memory(bytes, width: 24, height: 24, gaplessPlayback: true);
  }
}
