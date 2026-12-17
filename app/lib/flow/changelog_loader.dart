import 'package:flutter/services.dart' show rootBundle;
import 'package:localsend_app/flow/changelog.dart';
import 'package:localsend_app/gen/assets.gen.dart';
import 'package:localsend_app/model/changelog.dart';
import 'package:localsend_app/util/changelog.dart';

/// Upstream changelog with fork releases placed above the matching version.
Future<List<ChangelogRelease>> loadMergedChangelog() async {
  final upstream = parseChangelog(await rootBundle.loadString(Assets.changelog));
  try {
    final flow = parseFlowChangelog(await rootBundle.loadString(flowChangelogAsset));
    return mergeChangelogs(upstream, flow);
  } catch (_) {
    return upstream;
  }
}
