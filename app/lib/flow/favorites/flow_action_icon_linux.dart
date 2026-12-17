import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

const _sizes = ['256x256', '128x128', '96x96', '64x64', '48x48', '32x32', '24x24', '22x22', '16x16'];
const _categories = ['apps', 'mimetypes', 'places'];

/// A PNG for [path], from its `.desktop` icon or from a desktop file of the same name.
/// An SVG-only icon and a file with no desktop entry return null.
Uint8List? linuxFileIcon(String path) {
  final iconName = _iconName(path);
  if (iconName == null || iconName.isEmpty) {
    return null;
  }
  final file = _iconFile(iconName);
  if (file == null) {
    return null;
  }
  return file.readAsBytesSync();
}

String? _iconName(String path) {
  final desktop = path.toLowerCase().endsWith('.desktop') ? File(path) : _desktopForExecutable(path);
  if (desktop == null || !desktop.existsSync()) {
    return null;
  }
  for (final line in desktop.readAsLinesSync()) {
    final trimmed = line.trim();
    if (trimmed.startsWith('Icon=')) {
      return trimmed.substring('Icon='.length).trim();
    }
  }
  return null;
}

File? _desktopForExecutable(String path) {
  final base = p.basename(path);
  for (final dir in _applicationDirs()) {
    final file = File(p.join(dir, '$base.desktop'));
    if (file.existsSync()) {
      return file;
    }
  }
  return null;
}

List<String> _applicationDirs() {
  final home = Platform.environment['HOME'] ?? '';
  final dataHome = Platform.environment['XDG_DATA_HOME'];
  final local = dataHome == null || dataHome.isEmpty ? p.join(home, '.local', 'share') : dataHome;
  final dataDirs = (Platform.environment['XDG_DATA_DIRS'] ?? '/usr/local/share:/usr/share').split(':');
  return [
    p.join(local, 'applications'),
    for (final dir in dataDirs)
      if (dir.isNotEmpty) p.join(dir, 'applications'),
  ];
}

File? _iconFile(String iconName) {
  if (iconName.startsWith('/')) {
    final file = File(iconName);
    if (file.existsSync() && iconName.toLowerCase().endsWith('.png')) {
      return file;
    }
    return null;
  }
  final name = iconName.toLowerCase().endsWith('.png') ? iconName.substring(0, iconName.length - 4) : iconName;
  for (final dir in _pixmapDirs()) {
    final file = File(p.join(dir, '$name.png'));
    if (file.existsSync()) {
      return file;
    }
  }
  for (final root in _iconRoots()) {
    for (final theme in _themes()) {
      for (final size in _sizes) {
        for (final category in _categories) {
          final file = File(p.join(root, theme, size, category, '$name.png'));
          if (file.existsSync()) {
            return file;
          }
        }
      }
    }
  }
  return null;
}

List<String> _pixmapDirs() {
  final dataDirs = (Platform.environment['XDG_DATA_DIRS'] ?? '/usr/local/share:/usr/share').split(':');
  return [
    for (final dir in dataDirs)
      if (dir.isNotEmpty) p.join(dir, 'pixmaps'),
  ];
}

List<String> _iconRoots() {
  final home = Platform.environment['HOME'] ?? '';
  final dataHome = Platform.environment['XDG_DATA_HOME'];
  final local = dataHome == null || dataHome.isEmpty ? p.join(home, '.local', 'share') : dataHome;
  final dataDirs = (Platform.environment['XDG_DATA_DIRS'] ?? '/usr/local/share:/usr/share').split(':');
  return [
    p.join(local, 'icons'),
    for (final dir in dataDirs)
      if (dir.isNotEmpty) p.join(dir, 'icons'),
  ];
}

List<String> _themes() {
  final theme = _gtkTheme();
  if (theme == null || theme.isEmpty || theme == 'hicolor') {
    return const ['hicolor'];
  }
  return [theme, 'hicolor'];
}

String? _gtkTheme() {
  final home = Platform.environment['HOME'];
  if (home == null || home.isEmpty) {
    return null;
  }
  final ini = File(p.join(home, '.config', 'gtk-3.0', 'settings.ini'));
  if (!ini.existsSync()) {
    return null;
  }
  for (final line in ini.readAsLinesSync()) {
    final trimmed = line.trim();
    if (trimmed.startsWith('gtk-icon-theme-name=')) {
      return trimmed.substring('gtk-icon-theme-name='.length).trim();
    }
  }
  return null;
}
