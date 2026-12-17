import 'dart:convert';

import 'package:localsend_app/model/changelog.dart';
import 'package:localsend_app/util/changelog.dart';

/// Bundled fork changelog. Loaded by path so `assets.gen.dart` stays untouched.
const flowChangelogAsset = 'lib/flow/CHANGELOG.md';

final _flowHeading = RegExp(r'^(\d+\.\d+\.\d+) flow-(\d+)(?: \(([^)]+)\))?$');

/// Parses `## 1.19.2 flow-1` sections, with an optional date as in the upstream changelog.
/// The card title stays `1.19.2 flow-1`.
List<ChangelogRelease> parseFlowChangelog(String markdown) {
  return [
    for (final section in markdown.split(RegExp(r'^## ', multiLine: true)).skip(1)) _parseFlowSection(const LineSplitter().convert(section.trim())),
  ];
}

ChangelogRelease _parseFlowSection(List<String> lines) {
  final heading = _flowHeading.firstMatch(lines.first);
  if (heading == null) {
    throw FormatException('Fork changelog heading must look like "1.19.2 flow-1" or "1.19.2 flow-1 (2026-12-16)", got "${lines.first}"');
  }
  final title = '${heading.group(1)} flow-${heading.group(2)}';
  final body = lines.skip(1).join('\n');
  final parsed = parseChangelog('## 0.0.0\n$body').single;
  return ChangelogRelease(
    version: title,
    date: DateTime.tryParse(heading.group(3) ?? '') ?? parsed.date,
    notes: parsed.notes,
    entries: parsed.entries,
  );
}

/// Upstream version of a fork title (`1.19.2 flow-1` → `1.19.2`) or the title itself.
String flowBaseVersion(String title) => _flowHeading.firstMatch(title)?.group(1) ?? title;

/// Build counter in a fork title (`1.19.2 flow-10` → `10`).
int flowBuild(String title) => int.parse(_flowHeading.firstMatch(title)!.group(2)!);

/// Inserts each fork release immediately above the upstream release of the same version.
/// Higher `flow-N` comes first (`flow-10` above `flow-2`).
List<ChangelogRelease> mergeChangelogs(List<ChangelogRelease> upstream, List<ChangelogRelease> flow) {
  final byBase = <String, List<ChangelogRelease>>{};
  for (final release in flow) {
    byBase.putIfAbsent(flowBaseVersion(release.version), () => []).add(release);
  }
  for (final releases in byBase.values) {
    releases.sort((a, b) => flowBuild(b.version).compareTo(flowBuild(a.version)));
  }

  final merged = <ChangelogRelease>[];
  final used = <String>{};
  for (final release in upstream) {
    final extra = byBase[release.version];
    if (extra != null) {
      merged.addAll(extra);
      used.add(release.version);
    }
    merged.add(release);
  }

  final missing = byBase.keys.where((base) => !used.contains(base)).toList()
    ..sort((a, b) {
      if (isNewerVersion(a, b)) {
        return -1;
      }
      if (isNewerVersion(b, a)) {
        return 1;
      }
      return 0;
    });
  for (final base in missing) {
    final insertAt = merged.indexWhere((release) => isNewerVersion(base, flowBaseVersion(release.version)));
    final extras = byBase[base]!;
    if (insertAt == -1) {
      merged.addAll(extras);
    } else {
      merged.insertAll(insertAt, extras);
    }
  }
  return merged;
}

/// `1.19.2 (f1)` from the highest `flow-N` of [upstreamVersion], or [fallback] when that version has none.
String flowVersionLabel(String upstreamVersion, String flowMarkdown, {required String fallback}) {
  final builds = [
    for (final release in parseFlowChangelog(flowMarkdown))
      if (flowBaseVersion(release.version) == upstreamVersion) flowBuild(release.version),
  ];
  if (builds.isEmpty) {
    return fallback;
  }
  builds.sort();
  return '$upstreamVersion (f${builds.last})';
}
