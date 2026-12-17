import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:logging/logging.dart';

final _logger = Logger('SystemFonts');

const _listTimeout = Duration(seconds: 60);

const _windowsFontScript =
    r'[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false; '
    'Add-Type -AssemblyName System.Drawing; '
    r'[System.Drawing.FontFamily]::Families | ForEach-Object { $_.Name }';

List<String>? _cachedFamilies;

/// Installed font families, sorted. Cached after a query that finishes.
/// A failed command is not cached, so opening the page again retries.
///
/// Android reads the font config Skia uses (`fonts.xml` and customization files),
/// then registers font files that config never names. Nothing's NType and NDot
/// are such files: they sit in `/system/fonts` without a family name.
/// iOS asks `UIFont.familyNames` through the delegate channel.
Future<List<String>> loadSystemFontFamilies() async {
  final cached = _cachedFamilies;
  if (cached != null) {
    return cached;
  }
  try {
    final families = await _query();
    _cachedFamilies = families;
    return families;
  } catch (e, stack) {
    _logger.warning('Could not list system fonts', e, stack);
    return const [];
  }
}

Future<List<String>> _query() async {
  if (checkPlatform([TargetPlatform.windows])) {
    final families = parseFontFamilyListing(
      await _run('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', _windowsFontScript]),
    );
    // GDI lists a vertical '@Name' twin for many families. Those are not UI fonts.
    return [
      for (final name in families)
        if (!name.startsWith('@')) name,
    ];
  }
  if (checkPlatform([TargetPlatform.linux])) {
    return parseFontFamilyListing(await _run('fc-list', [':', 'family']));
  }
  if (checkPlatform([TargetPlatform.macOS])) {
    return _queryMac();
  }
  if (checkPlatform([TargetPlatform.android])) {
    return _queryAndroid();
  }
  if (checkPlatform([TargetPlatform.iOS])) {
    return _queryIos();
  }
  return const [];
}

const _androidFontConfigs = [
  '/system/etc/fonts.xml',
  '/system/etc/system_fonts.xml',
  '/product/etc/fonts_customization.xml',
  '/system_ext/etc/fonts_customization.xml',
  '/vendor/etc/fonts_customization.xml',
];

const _iosFontChannel = MethodChannel('ios-delegate-channel');

const _androidFontDirs = [
  '/system/fonts',
  '/product/fonts',
  '/system_ext/fonts',
  '/vendor/fonts',
];

/// CJK fallback files are much larger. Brand UI fonts are not.
const _maxUnlistedFontBytes = 4 * 1024 * 1024;

Future<List<String>> _queryAndroid() async {
  final names = <String>{};
  final files = <String>{};
  final seen = <String>{};
  for (final path in _androidFontConfigs) {
    await _readAndroidFontConfig(path, names, files, seen);
  }
  await _loadUnlistedAndroidFonts(names, files);
  return _sorted(names);
}

Future<void> _readAndroidFontConfig(String path, Set<String> names, Set<String> files, Set<String> seen) async {
  if (!seen.add(path)) {
    return;
  }
  final file = File(path);
  final String xml;
  try {
    if (!file.existsSync()) {
      return;
    }
    xml = await file.readAsString();
  } catch (e, stack) {
    _logger.warning('Could not read $path', e, stack);
    return;
  }
  final config = parseAndroidFontConfig(xml);
  names.addAll(config.families);
  files.addAll(config.files);
  final directory = path.contains('/') ? path.substring(0, path.lastIndexOf('/')) : '';
  for (final include in config.includes) {
    final resolved = include.startsWith('/') || directory.isEmpty ? include : '$directory/$include';
    await _readAndroidFontConfig(resolved, names, files, seen);
  }
}

/// Font files the config does not mention. Skia will not resolve them by name
/// until [FontLoader] registers the bytes.
Future<void> _loadUnlistedAndroidFonts(Set<String> families, Set<String> listedFiles) async {
  final pending = <String, List<Uint8List>>{};
  for (final dir in _androidFontDirs) {
    final directory = Directory(dir);
    if (!directory.existsSync()) {
      continue;
    }
    for (final entity in directory.listSync()) {
      if (entity is! File) {
        continue;
      }
      final base = entity.uri.pathSegments.last;
      final lower = base.toLowerCase();
      if (!_fontFile.hasMatch(lower) || listedFiles.contains(lower)) {
        continue;
      }
      try {
        if (entity.lengthSync() > _maxUnlistedFontBytes) {
          continue;
        }
        final bytes = await entity.readAsBytes();
        final family = readOpenTypeFamilyName(bytes);
        if (family == null || families.contains(family)) {
          continue;
        }
        pending.putIfAbsent(family, () => []).add(bytes);
      } catch (e, stack) {
        _logger.warning('Could not read $base', e, stack);
      }
    }
  }
  for (final entry in pending.entries) {
    try {
      final loader = FontLoader(entry.key);
      for (final bytes in entry.value) {
        loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
      families.add(entry.key);
    } catch (e, stack) {
      _logger.warning('Could not load font family ${entry.key}', e, stack);
    }
  }
}

final _fontFile = RegExp(r'\.(ttf|otf|ttc)$');

Future<List<String>> _queryIos() async {
  final raw = await _iosFontChannel.invokeMethod<List<dynamic>>('systemFontFamilies');
  return _sorted({
    for (final item in raw ?? const <dynamic>[])
      if (item is String && item.trim().isNotEmpty) item.trim(),
  });
}

Future<List<String>> _queryMac() async {
  String output = '';
  try {
    output = await _run('system_profiler', ['-json', 'SPFontsDataType']);
  } catch (e, stack) {
    _logger.warning('Could not list system fonts as JSON', e, stack);
  }
  final parsed = parseMacSystemProfilerFonts(output);
  final trimmed = output.trimLeft();
  if (parsed.isNotEmpty || trimmed.startsWith('{') || trimmed.startsWith('[')) {
    return parsed;
  }
  return parseMacSystemProfilerFonts(await _run('system_profiler', ['SPFontsDataType']));
}

Future<String> _run(String executable, List<String> arguments) async {
  final result = await Process.run(
    executable,
    arguments,
    stdoutEncoding: null,
    stderrEncoding: null,
  ).timeout(_listTimeout);
  final stdout = decodeFontListOutput(_asBytes(result.stdout));
  if (result.exitCode != 0) {
    final stderr = decodeFontListOutput(_asBytes(result.stderr)).trim();
    final detail = stderr.isEmpty ? '' : ': ${stderr.length > 300 ? stderr.substring(0, 300) : stderr}';
    _logger.warning('$executable exited ${result.exitCode}$detail');
    if (stdout.trim().isEmpty) {
      throw ProcessException(executable, arguments, 'exit ${result.exitCode}', result.exitCode);
    }
  }
  return stdout;
}

List<int> _asBytes(Object? value) {
  if (value is List<int>) {
    return value;
  }
  return const [];
}

/// PowerShell on Windows writes UTF-16 when the pipe is not a console.
String decodeFontListOutput(List<int> bytes) {
  if (bytes.isEmpty) {
    return '';
  }
  if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
    return _decodeUtf16Le(bytes.sublist(2));
  }
  var zeros = 0;
  final sample = bytes.length < 64 ? bytes.length : 64;
  for (var i = 1; i < sample; i += 2) {
    if (bytes[i] == 0) {
      zeros++;
    }
  }
  if (sample > 4 && zeros > sample ~/ 4) {
    return _decodeUtf16Le(bytes);
  }
  return utf8.decode(bytes, allowMalformed: true);
}

String _decodeUtf16Le(List<int> bytes) {
  final units = <int>[];
  final end = bytes.length - (bytes.length % 2);
  for (var i = 0; i < end; i += 2) {
    units.add(bytes[i] | (bytes[i + 1] << 8));
  }
  return String.fromCharCodes(units);
}

/// One family per line, or `fc-list` rows (`/path: Family, Other`).
List<String> parseFontFamilyListing(String output) {
  final names = <String>{};
  for (final raw in output.split('\n')) {
    var line = raw.replaceAll('\uFEFF', '').trim();
    if (line.isEmpty) {
      continue;
    }
    if (line.startsWith('/') || line.startsWith('\\')) {
      final colon = line.indexOf(':');
      if (colon != -1) {
        line = line.substring(colon + 1).trim();
      }
    } else if (_windowsPath.hasMatch(line)) {
      // Skip the drive colon in `C:\Windows\Fonts\arial.ttf: Arial`.
      final colon = line.indexOf(':', 2);
      if (colon != -1) {
        line = line.substring(colon + 1).trim();
      }
    }
    final style = line.toLowerCase().indexOf(':style=');
    if (style != -1) {
      line = line.substring(0, style).trim();
    }
    for (final part in line.split(',')) {
      final name = part.trim();
      if (name.isNotEmpty) {
        names.add(name);
      }
    }
  }
  return _sorted(names);
}

final _windowsPath = RegExp(r'^[A-Za-z]:[\\/]');

/// `system_profiler -json` or the plain text report (`Family: Name`).
List<String> parseMacSystemProfilerFonts(String output) {
  final trimmed = output.trim();
  if (trimmed.isEmpty) {
    return const [];
  }
  if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
    try {
      final names = <String>{};
      void walk(Object? node) {
        if (node is Map) {
          for (final entry in node.entries) {
            if (entry.key.toString().toLowerCase() == 'family' && entry.value is String) {
              final name = (entry.value as String).trim();
              if (name.isNotEmpty) {
                names.add(name);
              }
            } else {
              walk(entry.value);
            }
          }
        } else if (node is List) {
          for (final item in node) {
            walk(item);
          }
        }
      }

      walk(jsonDecode(trimmed));
      return _sorted(names);
    } catch (_) {
      return const [];
    }
  }

  final names = <String>{};
  for (final match in RegExp(r'^\s*Family:\s*(.+?)\s*$', multiLine: true).allMatches(output)) {
    final name = match.group(1)!.trim();
    if (name.isNotEmpty) {
      names.add(name);
    }
  }
  return _sorted(names);
}

/// Named `<family>` and `<alias>` entries. Unnamed families are fallback-only.
/// [includes] are the paths from `<include>`.
/// [files] are the font filenames the config already covers, lowercase.
({List<String> families, List<String> includes, Set<String> files}) parseAndroidFontConfig(String xml) {
  final stripped = xml.replaceAll(_xmlComment, '');
  final families = <String>{};
  for (final match in _androidNamedTag.allMatches(stripped)) {
    final name = _xmlAttr(match.group(2) ?? '', 'name');
    if (name.isNotEmpty) {
      families.add(name);
    }
  }
  final includes = <String>[];
  for (final match in _androidInclude.allMatches(stripped)) {
    final path = _xmlAttr(match.group(1) ?? '', 'file');
    final resolved = path.isNotEmpty ? path : _xmlAttr(match.group(1) ?? '', 'path');
    final src = resolved.isNotEmpty ? resolved : _xmlAttr(match.group(1) ?? '', 'src');
    if (src.isNotEmpty) {
      includes.add(src);
    }
  }
  final files = <String>{};
  for (final match in _androidFontFile.allMatches(stripped)) {
    final raw = match.group(1)!.trim();
    if (raw.isEmpty) {
      continue;
    }
    final slash = raw.lastIndexOf('/');
    files.add((slash == -1 ? raw : raw.substring(slash + 1)).toLowerCase());
  }
  return (families: _sorted(families), includes: includes, files: files);
}

final _xmlComment = RegExp(r'<!--[\s\S]*?-->');
final _androidNamedTag = RegExp(r'<(family|alias)\b([^>]*)>', caseSensitive: false);
final _androidInclude = RegExp(r'<include\b([^>]*)>', caseSensitive: false);
final _androidFontFile = RegExp(r'<font\b[^>]*>([^<]+)</font>', caseSensitive: false);

String _xmlAttr(String attrs, String name) {
  final match = RegExp('\\b$name\\s*=\\s*"([^"]*)"', caseSensitive: false).firstMatch(attrs);
  return match?.group(1)?.trim() ?? '';
}

List<String> _sorted(Set<String> names) {
  final list = names.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return list;
}

/// Typographic family (name id 16), or the font family (name id 1) when that is absent.
String? readOpenTypeFamilyName(Uint8List bytes) {
  if (bytes.length < 12) {
    return null;
  }
  if (_u32(bytes, 0) == 0x74746366) {
    if (bytes.length < 16 || _u32(bytes, 8) == 0) {
      return null;
    }
    return _familyFromSfnt(bytes, _u32(bytes, 12));
  }
  return _familyFromSfnt(bytes, 0);
}

String? _familyFromSfnt(Uint8List bytes, int offset) {
  if (offset < 0 || offset + 12 > bytes.length) {
    return null;
  }
  final numTables = _u16(bytes, offset + 4);
  final directory = offset + 12;
  if (numTables > 128 || directory + numTables * 16 > bytes.length) {
    return null;
  }
  for (var i = 0; i < numTables; i++) {
    final record = directory + i * 16;
    if (_u32(bytes, record) != 0x6E616D65) {
      continue;
    }
    return _familyFromNameTable(bytes, _u32(bytes, record + 8), _u32(bytes, record + 12));
  }
  return null;
}

String? _familyFromNameTable(Uint8List bytes, int offset, int length) {
  if (offset < 0 || length < 6 || offset + length > bytes.length) {
    return null;
  }
  final count = _u16(bytes, offset + 2);
  final stringOffset = _u16(bytes, offset + 4);
  if (count > 256 || offset + 6 + count * 12 > bytes.length) {
    return null;
  }
  var bestScore = -1;
  var bestStart = 0;
  var bestLength = 0;
  for (var i = 0; i < count; i++) {
    final record = offset + 6 + i * 12;
    final platform = _u16(bytes, record);
    final language = _u16(bytes, record + 4);
    final nameId = _u16(bytes, record + 6);
    final nameLength = _u16(bytes, record + 8);
    final nameOffset = _u16(bytes, record + 10);
    if ((nameId != 16 && nameId != 1) || (platform != 0 && platform != 3)) {
      continue;
    }
    final score =
        (nameId == 16 ? 4 : 0) +
        (language == 0x409
            ? 2
            : language == 0
            ? 1
            : 0);
    if (score <= bestScore) {
      continue;
    }
    bestScore = score;
    bestStart = offset + stringOffset + nameOffset;
    bestLength = nameLength;
  }
  if (bestScore < 0 || bestStart < 0 || bestLength <= 0 || bestStart + bestLength > bytes.length) {
    return null;
  }
  final text = _decodeUtf16Be(bytes.sublist(bestStart, bestStart + bestLength)).trim();
  if (text.isEmpty) {
    return null;
  }
  return text;
}

int _u16(Uint8List bytes, int offset) => (bytes[offset] << 8) | bytes[offset + 1];

int _u32(Uint8List bytes, int offset) => (_u16(bytes, offset) << 16) | _u16(bytes, offset + 2);

String _decodeUtf16Be(Uint8List raw) {
  final units = <int>[];
  final end = raw.length - (raw.length % 2);
  for (var i = 0; i < end; i += 2) {
    units.add((raw[i] << 8) | raw[i + 1]);
  }
  return String.fromCharCodes(units);
}
