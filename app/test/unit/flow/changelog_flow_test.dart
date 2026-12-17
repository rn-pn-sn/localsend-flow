import 'dart:io';

import 'package:localsend_app/flow/changelog.dart';
import 'package:localsend_app/model/changelog.dart';
import 'package:test/test.dart';

void main() {
  test('parseFlowChangelog keeps the flow-N title and categorizes entries', () {
    final releases = parseFlowChangelog('''
## 1.19.2 flow-1

Favorites and settings.

- feat: show favorites as a tile grid
- fix: keep a wrapped
  note together
''');

    expect(releases.single.version, '1.19.2 flow-1');
    expect(releases.single.date, isNull);
    expect(releases.single.notes, 'Favorites and settings.');
    expect(releases.single.entries.map((entry) => entry.category), [ChangelogCategory.feature, ChangelogCategory.fix]);
    expect(releases.single.entries.last.text, 'keep a wrapped note together');
  });

  test('parseFlowChangelog keeps a heading date off the card title', () {
    final releases = parseFlowChangelog('''
## 1.19.2 flow-10 (2026-12-17)

- fix: hide a save option
''');

    expect(releases.single.version, '1.19.2 flow-10');
    expect(releases.single.date, DateTime(2026, 12, 17));
    expect(releases.single.entries.single.category, ChangelogCategory.fix);
    expect(releases.single.entries.single.text, 'hide a save option');
  });

  test('mergeChangelogs places higher flow-N above the matching upstream release', () {
    final upstream = [
      _release('1.19.2'),
      _release('1.19.1'),
    ];
    final flow = parseFlowChangelog('''
## 1.19.2 flow-2

- feat: second

## 1.19.2 flow-10

- feat: tenth

## 1.19.2 flow-1

- feat: first

## 1.20.0 flow-1

- feat: newer base
''');

    expect(mergeChangelogs(upstream, flow).map((release) => release.version), [
      '1.20.0 flow-1',
      '1.19.2 flow-10',
      '1.19.2 flow-2',
      '1.19.2 flow-1',
      '1.19.2',
      '1.19.1',
    ]);
  });

  test('flowVersionLabel prints (fN) only for the running upstream version', () {
    const markdown = '''
## 1.19.3 flow-1

- feat: next

## 1.19.2 flow-2

- feat: second

## 1.19.2 flow-10 (2026-12-17)

- feat: tenth
''';

    expect(flowVersionLabel('1.19.2', markdown, fallback: '1.19.2 (67)'), '1.19.2 (f10)');
    expect(flowVersionLabel('1.19.3', markdown, fallback: '1.19.3 (67)'), '1.19.3 (f1)');
    expect(flowVersionLabel('1.19.1', markdown, fallback: '1.19.1 (67)'), '1.19.1 (67)');
  });

  test('bundled fork changelog parses into unique releases and a version label', () {
    final markdown = File('lib/flow/CHANGELOG.md').readAsStringSync();
    final releases = parseFlowChangelog(markdown);
    final versions = releases.map((release) => release.version).toList();

    expect(versions.toSet(), hasLength(versions.length));
    final builds = versions.map(flowBuild).toList()..sort();
    expect(flowVersionLabel('1.19.2', markdown, fallback: '1.19.2 (67)'), '1.19.2 (f${builds.last})');
  });
}

ChangelogRelease _release(String version) {
  return ChangelogRelease(version: version, date: null, notes: '', entries: const []);
}
