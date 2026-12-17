import 'dart:io';

import 'package:localsend_app/flow/brand/flow_app_name.dart';
import 'package:path/path.dart' as p;

final _appNameGetter = RegExp(r"String get appName => '[^']*';");

/// Native spellings of the upstream name. Longer forms come first so a shorter stem does not leave a suffix.
const _nativeBrandNames = <String>[
  '\u0D32\u0D4B\u0D15\u0D4D\u0D15\u0D7D\u0D38\u0D46\u0D28\u0D4D\u0D31\u0D3F\u0D28\u0D4D\u200C',
  '\u0D32\u0D4B\u0D15\u0D4D\u0D15\u0D7D\u0D38\u0D46\u0D7B\u0D21\u0D3F\u0D28\u0D46',
  '\u0D32\u0D4B\u0D15\u0D4D\u0D15\u0D7D \u0D38\u0D46\u0D7B\u0D21\u0D4D',
  '\u0D32\u0D4B\u0D15\u0D4D\u0D15\u0D7D\u0D38\u0D46\u0D7B\u0D21\u0D4D\u200C',
  '\u0D32\u0D4B\u0D15\u0D4D\u0D15\u0D7D\u0D38\u0D46\u0D7B\u0D21\u0D4D',
  '\u09B2\u09CB\u0995\u09BE\u09B2 \u09B8\u09C7\u09A8\u09CD\u09A1\u0995\u09C7',
  '\u09B2\u09CB\u0995\u09BE\u09B2\u09B8\u09C7\u09A8\u09CD\u09A1',
  '\u0644\u0648\u06A9\u0627\u0644\u200C\u0633\u0646\u062F',
];

/// Rewrites generated slang strings after `fvm dart run slang`.
/// Locale JSON stays as upstream left it. Running this again changes nothing.
void main() {
  final gen = _genDir();
  final files = gen.listSync().whereType<File>().where((file) {
    final name = p.basename(file.path);
    return name.startsWith('strings_') && name.endsWith('.g.dart');
  }).toList();
  if (files.isEmpty) {
    stderr.writeln('No generated string files in ${gen.path}.');
    exitCode = 1;
    return;
  }

  var changed = 0;
  for (final file in files) {
    final source = file.readAsStringSync();
    var branded = source;
    for (final name in _nativeBrandNames) {
      branded = branded.replaceAll(name, flowAppName);
    }
    branded = branded.replaceAll(upstreamAppName, flowAppName).replaceAll(_appNameGetter, "String get appName => '$flowAppName';");
    if (branded == source) {
      continue;
    }
    file.writeAsStringSync(branded);
    changed++;
  }
  stdout.writeln('LocalFlow brand: $changed of ${files.length} generated string files.');
}

Directory _genDir() {
  final fromScript = Directory(p.normalize(p.join(p.dirname(Platform.script.toFilePath()), '..', '..', '..', 'gen')));
  if (fromScript.existsSync()) {
    return fromScript;
  }
  final fromCwd = Directory(p.join(Directory.current.path, 'lib', 'gen'));
  if (fromCwd.existsSync()) {
    return fromCwd;
  }
  stderr.writeln('Generated strings directory not found.');
  exit(1);
}
