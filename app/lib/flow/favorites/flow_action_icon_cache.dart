import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/flow_action_icon.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final _logger = Logger('FlowActionIconCache');

final _memory = <String, Uint8List>{};
final _labels = <String, String>{};

class _CacheEntry {
  final String file;
  final int? mtime;
  final String? label;

  const _CacheEntry({required this.file, required this.mtime, required this.label});
}

/// The cached icon for [action], if startup or a later pick already stored it.
Uint8List? flowActionIconBytes(String? action) {
  final value = favoriteFlowAction(action);
  if (value == null) {
    return null;
  }
  return _memory[value];
}

/// The app label stored with an Android action. A file path has none.
String? flowActionLabel(String? action) {
  final value = favoriteFlowAction(action);
  if (value == null) {
    return null;
  }
  return _labels[value];
}

/// The text under an action: an app label, otherwise the file name.
String flowActionCaption(String? action) {
  final value = favoriteFlowAction(action);
  if (value == null) {
    return '';
  }
  final label = flowActionLabel(value);
  if (label != null && label.isNotEmpty) {
    return label;
  }
  if (value.contains('/') || value.contains(r'\')) {
    return p.basename(value);
  }
  return value;
}

/// Reads every saved action icon into memory. A missing file is extracted once and kept on disk.
/// Called at startup so a later preview does not wait on the shell.
Future<void> loadFlowActionIcons(List<FavoriteDevice> favorites) async {
  final actions = <String>{
    for (final device in favorites)
      for (final flow in device.flows)
        ?favoriteFlowAction(flow.action),
  };
  if (actions.isEmpty) {
    return;
  }
  try {
    final dir = await _cacheDirectory();
    final index = await _readIndex(dir);
    for (final action in actions) {
      final bytes = await _bytesFor(dir, index, action);
      final label = index[action]?.label;
      if (label != null && label.isNotEmpty) {
        _labels[action] = label;
      }
      if (bytes != null) {
        _memory[action] = bytes;
      }
    }
  } catch (e, st) {
    _logger.warning('Loading flow action icons failed', e, st);
  }
}

/// Extracts [action] now and keeps the PNG, so the card updates before the next launch.
Future<void> cacheFlowActionIcon(String action, {String? label}) async {
  final value = favoriteFlowAction(action);
  if (value == null) {
    return;
  }
  if (label != null && label.isNotEmpty) {
    _labels[value] = label;
  }
  try {
    final dir = await _cacheDirectory();
    final index = await _readIndex(dir);
    final bytes = await _bytesFor(dir, index, value, label: label);
    if (bytes != null) {
      _memory[value] = bytes;
    }
  } catch (e, st) {
    _logger.warning('Caching a flow action icon failed', e, st);
  }
}

/// Loads an icon into memory without writing the disk cache. The app picker uses this for rows.
Future<Uint8List?> peekFlowActionIcon(String action) async {
  final value = favoriteFlowAction(action);
  if (value == null) {
    return null;
  }
  final cached = _memory[value];
  if (cached != null) {
    return cached;
  }
  final bytes = await extractFlowActionIcon(value);
  if (bytes != null) {
    _memory[value] = bytes;
  }
  return bytes;
}

/// A path tracks the file's modification time. A package name does not.
bool flowActionTracksFile(String action) => action.contains('/') || action.contains(r'\');

Future<Uint8List?> _bytesFor(Directory dir, Map<String, _CacheEntry> index, String action, {String? label}) async {
  final entry = index[action];
  final mtime = _mtime(action);
  if (entry != null && entry.mtime == mtime) {
    final file = File(p.join(dir.path, entry.file));
    if (file.existsSync()) {
      if (label != null && label.isNotEmpty && label != entry.label) {
        index[action] = _CacheEntry(file: entry.file, mtime: entry.mtime, label: label);
        await _writeIndex(dir, index);
      }
      return file.readAsBytes();
    }
  }
  if (flowActionTracksFile(action) && mtime == null) {
    return null;
  }
  final bytes = await extractFlowActionIcon(action);
  if (bytes == null || bytes.isEmpty) {
    return null;
  }
  final name = '${sha1.convert(utf8.encode(action))}.png';
  await File(p.join(dir.path, name)).writeAsBytes(bytes, flush: true);
  index[action] = _CacheEntry(file: name, mtime: mtime, label: label ?? entry?.label);
  await _writeIndex(dir, index);
  return bytes;
}

int? _mtime(String action) {
  if (!flowActionTracksFile(action)) {
    return null;
  }
  final file = File(action);
  if (!file.existsSync()) {
    return null;
  }
  return file.lastModifiedSync().millisecondsSinceEpoch;
}

Future<Directory> _cacheDirectory() async {
  final support = await getApplicationSupportDirectory();
  final dir = Directory(p.join(support.path, 'flow_action_icons'));
  await dir.create(recursive: true);
  return dir;
}

Future<Map<String, _CacheEntry>> _readIndex(Directory dir) async {
  final file = File(p.join(dir.path, 'index.json'));
  if (!file.existsSync()) {
    return {};
  }
  final decoded = jsonDecode(await file.readAsString());
  if (decoded is! Map) {
    return {};
  }
  final index = <String, _CacheEntry>{};
  for (final entry in decoded.entries) {
    final value = entry.value;
    if (value is! Map || value['file'] is! String) {
      continue;
    }
    index[entry.key.toString()] = _CacheEntry(
      file: value['file'] as String,
      mtime: value['mtime'] as int?,
      label: value['label'] as String?,
    );
  }
  return index;
}

Future<void> _writeIndex(Directory dir, Map<String, _CacheEntry> index) async {
  final encoded = <String, Map<String, Object?>>{
    for (final entry in index.entries) entry.key: {'file': entry.value.file, 'mtime': entry.value.mtime, 'label': entry.value.label},
  };
  await File(p.join(dir.path, 'index.json')).writeAsString(jsonEncode(encoded));
}
