import 'dart:io';

import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/flow_action.dart';
import 'package:localsend_app/model/persistence/receive_history_entry.dart';
import 'package:localsend_app/provider/network/server/server_provider.dart';
import 'package:localsend_app/util/native/channel/android_channel.dart';
import 'package:localsend_app/widget/dialogs/error_dialog.dart';
import 'package:path/path.dart' as p;
import 'package:refena_flutter/refena_flutter.dart';

/// A favorite with at least one flow asks where to save the file.
/// A text message keeps its own screen.
bool favoriteAsksForFlow({required bool isMessage, required bool hasFlows}) {
  return !isMessage && hasFlows;
}

/// The folder a chosen flow saves into, when it has one.
/// A flow without a folder and the regular accept ([flow] is null) keep the session folder.
String? receiveFlowDirectory(FavoriteFlow? flow) => favoriteFlowDirectory(flow?.directory);

/// The flow quick save should accept into, or null when the user must choose.
///
/// Only one incoming file is considered, and its name must equal one filter character for character.
/// Two files or more never match. Quick save must be on. A message never matches.
FavoriteFlow? receiveFlowForQuickSave({
  required bool isMessage,
  required bool quickSave,
  required List<FavoriteFlow> flows,
  required List<String> fileNames,
}) {
  if (isMessage || !quickSave || fileNames.length != 1) {
    return null;
  }
  final name = fileNames.single;
  for (final flow in flows) {
    final filter = favoriteFlowFilter(flow.filter);
    if (filter != null && filter == name) {
      return flow;
    }
  }
  return null;
}

/// The directory a saved file lives in.
/// A content URI and a missing path stay missing, so the caller keeps its fallback folder.
String? folderOfSavedFile(String? path) {
  if (path == null || path.isEmpty || path.startsWith('content://')) {
    return null;
  }
  final folder = p.dirname(path);
  if (folder == '.' || folder == path) {
    return path;
  }
  return folder;
}

/// The first saved file's folder. Used when a session still remembers the settings folder.
String? folderOfSavedFiles(Iterable<String?> paths) {
  for (final path in paths) {
    final folder = folderOfSavedFile(path);
    if (folder != null) {
      return folder;
    }
  }
  return null;
}

/// The newest history entry that was saved to a folder. Messages and entries without a path are skipped.
String? latestReceivedFolder(Iterable<ReceiveHistoryEntry> entries) {
  for (final entry in entries) {
    if (entry.isMessage) {
      continue;
    }
    final folder = folderOfSavedFile(entry.path);
    if (folder != null) {
      return folder;
    }
  }
  return null;
}

/// The incoming name that already occupies this flow's folder, or null when the transfer may proceed.
///
/// A switched-off flow returns null, so the file is numbered as usual.
/// A gallery save without a flow folder is not written under this name.
/// A SAF folder is asked whether the display name is already there. Android otherwise
/// saves the collision as a second file. Checking does not create directories.
///
/// [contentNameTaken] replaces the SAF query in tests.
Future<String?> receiveFlowDuplicateName({
  required FavoriteFlow flow,
  required String? sessionDirectory,
  required bool saveToGallery,
  required Iterable<String> fileNames,
  Future<bool> Function(String parentUri, String name)? contentNameTaken,
}) async {
  if (!flow.rejectDuplicates) {
    return null;
  }
  final directory = receiveFlowDirectory(flow);
  if (directory == null && saveToGallery) {
    return null;
  }
  final folder = directory ?? sessionDirectory;
  if (folder == null || folder.isEmpty) {
    return null;
  }
  if (folder.startsWith('content://')) {
    final taken = contentNameTaken ?? _contentNameTaken;
    for (final name in fileNames) {
      final relative = _relativeContentName(name);
      if (relative == null) {
        continue;
      }
      try {
        if (await taken(folder, relative)) {
          return name;
        }
      } catch (_) {
        continue;
      }
    }
    return null;
  }
  for (final name in fileNames) {
    final path = _firstSavePath(folder, name);
    if (path == null) {
      continue;
    }
    try {
      if (FileSystemEntity.typeSync(path, followLinks: false) != FileSystemEntityType.notFound) {
        return name;
      }
    } catch (_) {
      continue;
    }
  }
  return null;
}

/// Tells the receiver why the flow declined the file. The sender still sees the usual rejection.
Future<void> showReceiveFlowDuplicateDialog(BuildContext context, String fileName) {
  return showDialog<void>(
    context: context,
    builder: (_) => ErrorDialog(error: flowLabels.duplicateBlocked(name: fileName)),
  );
}

Future<bool> _contentNameTaken(String parentUri, String name) {
  return contentChildExists(parentUri: parentUri, name: name);
}

/// The relative SAF name, or null when it tries to leave the folder.
String? _relativeContentName(String fileName) {
  final parts = fileName.replaceAll('\\', '/').split('/');
  if (parts.any((part) => part == '..')) {
    return null;
  }
  final components = [
    for (final part in parts)
      if (part != '.' && part.isNotEmpty) part,
  ];
  if (components.isEmpty) {
    return null;
  }
  return components.join('/');
}

/// The path a first save attempt would use, or null when the name is not a file inside [directory].
String? _firstSavePath(String directory, String fileName) {
  final parts = p.split(fileName.replaceAll('\\', '/'));
  if (parts.any((part) => part == '..' || p.rootPrefix(part).isNotEmpty)) {
    return null;
  }
  final components = [
    for (final part in parts)
      if (part != '.' && part.isNotEmpty) part,
  ];
  if (components.isEmpty) {
    return null;
  }
  final path = p.normalize(p.join(directory, p.joinAll(components)));
  final parent = p.normalize(directory);
  if (path != parent && !p.isWithin(parent, path)) {
    return null;
  }
  return path;
}

/// Points the session at the flow folder and turns gallery save off, so the file lands in that folder.
/// Also remembers the flow action for this session. The usual accept and a flow without an action clear it.
/// A missing folder leaves the session folder as it is.
void applyReceiveFlowChoice(Ref ref, FavoriteFlow? flow) {
  rememberReceiveFlowAction(
    sessionId: ref.read(serverProvider)?.session?.sessionId,
    action: flow?.action,
    passReceivedFile: flow?.passReceivedFile ?? false,
  );
  final directory = receiveFlowDirectory(flow);
  if (directory == null) {
    return;
  }
  ref.notifier(serverProvider).setSessionDestinationDir(directory);
  ref.notifier(serverProvider).setSessionSaveToGallery(false);
}
