import 'package:flutter/material.dart';
import 'package:localsend_app/provider/persistence_provider.dart';
import 'package:refena_flutter/refena_flutter.dart';

const String flowFontLabel = 'Font';

const String flowFontSystemLabel = 'System';

const String flowFontPreview = 'LocalFont...';

/// Chosen system font, or null for the locale font from the LocalSend theme.
final flowFontFamilyProvider = NotifierProvider<FlowFontFamilyNotifier, String?>((ref) {
  return FlowFontFamilyNotifier();
});

class FlowFontFamilyNotifier extends Notifier<String?> {
  @override
  String? init() {
    return ref.read(persistenceProvider).getFlowFontFamily();
  }

  Future<void> setFamily(String? family) async {
    final trimmed = family?.trim();
    final stored = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    await ref.read(persistenceProvider).setFlowFontFamily(stored);
    state = stored;
  }
}

/// Puts [family] on the theme text styles. The previous family stays first in
/// [TextStyle.fontFamilyFallback] so CJK glyphs still resolve.
ThemeData applyFlowFont(ThemeData theme, String? family) {
  final selected = family?.trim();
  if (selected == null || selected.isEmpty) {
    return theme;
  }
  return theme.copyWith(
    textTheme: _applyFamily(theme.textTheme, selected),
    primaryTextTheme: _applyFamily(theme.primaryTextTheme, selected),
  );
}

TextTheme _applyFamily(TextTheme textTheme, String selected) {
  final sample = textTheme.bodyMedium ?? textTheme.bodyLarge;
  final previous = sample?.fontFamily;
  final existing = sample?.fontFamilyFallback ?? const <String>[];
  final fallback = <String>[
    if (previous != null && previous != selected) previous,
    for (final name in existing)
      if (name != selected && name != previous) name,
  ];
  return textTheme.apply(
    fontFamily: selected,
    fontFamilyFallback: fallback.isEmpty ? null : fallback,
  );
}

/// Family for the system-row preview. Null keeps the current theme font, which
/// is the locale font when nothing is chosen. Otherwise the first fallback is
/// that locale font.
String? systemFontPreviewFamily(TextStyle? style, String? selected) {
  if (selected == null) {
    return null;
  }
  final fallback = style?.fontFamilyFallback;
  if (fallback != null && fallback.isNotEmpty) {
    return fallback.first;
  }
  final current = style?.fontFamily;
  if (current == null || current == selected) {
    return null;
  }
  return current;
}
