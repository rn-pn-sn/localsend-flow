import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter/widgets.dart';
import 'package:localsend_app/util/fingerprint_alphabet.dart';

part 'favorite_flow.mapper.dart';

const int maxFavoriteFlows = 3;

/// A named save target on a favorite device.
///
/// [directory] is optional. When it is missing, a file accepted into this flow
/// uses the session's current folder. [icon] is a code point from [iconAlphabet].
/// [filter] is one exact incoming file name. It is optional, and two flows of the
/// same device cannot share it. [action] runs after a file accepted into this flow
/// is saved. On desktop it is an absolute path. On Android it is a package name.
/// It is optional, and a blank value is the same as none.
/// [passReceivedFile] hands the saved files to that action. It stays off unless
/// an action is set, and absent means off.
/// [rejectDuplicates] declines a transfer into this flow when the incoming name
/// is already taken. Absent means off, so an older favorite still numbers the file.
@MappableClass()
class FavoriteFlow with FavoriteFlowMappable {
  final String name;
  final String? directory;
  final int? icon;
  final String? filter;
  final String? action;
  final bool passReceivedFile;
  final bool rejectDuplicates;

  const FavoriteFlow({
    required this.name,
    this.directory,
    this.icon,
    this.filter,
    this.action,
    this.passReceivedFile = false,
    this.rejectDuplicates = false,
  });

  static const fromJson = FavoriteFlowMapper.fromJson;
}

/// A blank folder is the same as no folder.
String? favoriteFlowDirectory(String? directory) {
  final trimmed = directory?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

/// A blank filter is the same as no filter. The remaining text is compared as typed.
String? favoriteFlowFilter(String? filter) {
  final trimmed = filter?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

/// A blank action is the same as no action.
String? favoriteFlowAction(String? action) {
  final trimmed = action?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

/// The alphabet icon for [codePoint], or null when it is unset or no longer in the alphabet.
IconData? favoriteFlowIcon(int? codePoint) {
  if (codePoint == null) {
    return null;
  }
  for (final icon in iconAlphabet) {
    if (icon.codePoint == codePoint) {
      return icon;
    }
  }
  return null;
}

bool favoriteFlowsHaveNames(List<FavoriteFlow> flows) {
  return flows.every((flow) => flow.name.trim().isNotEmpty);
}

/// The same filter text cannot be used by two flows. Comparison is exact after trimming.
bool favoriteFlowFiltersAreUnique(List<FavoriteFlow> flows) {
  final seen = <String>{};
  for (final flow in flows) {
    final filter = favoriteFlowFilter(flow.filter);
    if (filter != null && !seen.add(filter)) {
      return false;
    }
  }
  return true;
}

/// Names trimmed, blank folders, filters and actions cleared, icons outside the alphabet dropped. At most [maxFavoriteFlows].
List<FavoriteFlow> normalizeFavoriteFlows(List<FavoriteFlow> flows) {
  return [
    for (final flow in flows.take(maxFavoriteFlows))
      FavoriteFlow(
        name: flow.name.trim(),
        directory: favoriteFlowDirectory(flow.directory),
        icon: favoriteFlowIcon(flow.icon)?.codePoint,
        filter: favoriteFlowFilter(flow.filter),
        action: favoriteFlowAction(flow.action),
        passReceivedFile: favoriteFlowAction(flow.action) != null && flow.passReceivedFile,
        rejectDuplicates: flow.rejectDuplicates,
      ),
  ];
}
