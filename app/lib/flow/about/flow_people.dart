import 'package:localsend_app/gen/strings.g.dart';

/// Fork contributors. Names here are shown above the original list.
const flowContributors = <String>[];

/// Fork packagers by distribution channel. A channel listed here is shown above channels that exist only upstream.
const flowPackagers = <String, List<String>>{};

/// Fork translators by locale. A locale listed here is shown above locales that exist only upstream.
const flowTranslators = <AppLocale, List<String>>{};

List<String> mergeFlowContributors(List<String> original) {
  return _mergeNames(flowContributors, original);
}

Map<String, List<String>> mergeFlowPackagers(Map<String, List<String>> original) {
  return _mergeGroups(flowPackagers, original);
}

Map<AppLocale, List<String>> mergeFlowTranslators(Map<AppLocale, List<String>> original) {
  return _mergeGroups(flowTranslators, original);
}

Map<K, List<String>> _mergeGroups<K>(Map<K, List<String>> flow, Map<K, List<String>> original) {
  final keys = <K>[...flow.keys, ...original.keys.where((key) => !flow.containsKey(key))];
  return {for (final key in keys) key: _mergeNames(flow[key] ?? const [], original[key] ?? const [])};
}

List<String> _mergeNames(List<String> flow, List<String> original) {
  final seen = <String>{};
  final merged = <String>[];
  for (final name in [...flow, ...original]) {
    if (seen.add(name)) {
      merged.add(name);
    }
  }
  return merged;
}
