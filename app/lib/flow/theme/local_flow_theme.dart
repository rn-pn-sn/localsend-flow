import 'package:flutter/material.dart';

/// Brand accent. The only chromatic color in the LocalFlow scheme.
/// The in-app logo is painted with `colorScheme.primary`.
const Color localFlowAccent = Color(0xFF800000);

const String localFlowColorLabel = 'LocalFlow';

/// Marks a LocalFlow preset on the theme. The grid and the dialog blur follow it.
class LocalFlowChrome extends ThemeExtension<LocalFlowChrome> {
  /// False after a theme animation has left LocalFlow. The lerped theme would
  /// otherwise keep this extension, and the grid would stay on the next scheme.
  final bool shown;

  const LocalFlowChrome({this.shown = true});

  static LocalFlowChrome? of(ThemeData theme) => theme.extension<LocalFlowChrome>();

  @override
  LocalFlowChrome copyWith({bool? shown}) => LocalFlowChrome(shown: shown ?? this.shown);

  @override
  LocalFlowChrome lerp(ThemeExtension<LocalFlowChrome>? other, double t) {
    if (other is! LocalFlowChrome) {
      return t < 0.5 ? this : const LocalFlowChrome(shown: false);
    }
    return t < 0.5 ? this : other;
  }
}

bool localFlowPaintsGrid(ThemeData theme) => LocalFlowChrome.of(theme)?.shown ?? false;

/// True when [scheme] is a LocalFlow preset. Other schemes stay untouched.
bool isLocalFlowScheme(ColorScheme scheme) => scheme.primary == localFlowAccent;

/// Solid cover used where a transparent LocalFlow scaffold would leave a hole.
Color localFlowPageCover(ThemeData theme) {
  if (isLocalFlowScheme(theme.colorScheme)) {
    return localFlowBackground;
  }
  return theme.scaffoldBackgroundColor;
}

/// Page background. A step above pure black, still near-black.
const Color localFlowBackground = Color(0xFF121212);

const Color _ink = Color(0xFFE6E6E6);
const Color _inkMuted = Color(0xFFB0B0B0);
const Color _icon = Color(0xFFA3A3A3);

/// Surfaces climb in small steps. Material's monochrome tones jump from black
/// to roughly `#474747` on tiles and `#919191` on outlines.
const Color _surface1 = Color(0xFF1A1A1A);
const Color _surface2 = Color(0xFF202020);
const Color _surface3 = Color(0xFF262626);
const Color _surface4 = Color(0xFF2C2C2C);
const Color _surface5 = Color(0xFF323232);
const Color _surface6 = Color(0xFF383838);
const Color _outlineQuiet = Color(0xFF454545);
const Color _outline = Color(0xFF6A6A6A);

/// Near-black in both brightnesses. Neutrals stay in a tight band so adjacent
/// surfaces don't jump in brightness. [primary] is [localFlowAccent].
/// [brightness] is ignored so a light theme slot stays on this scheme too.
ColorScheme localFlowColorScheme(Brightness brightness) {
  assert(
    brightness == Brightness.light || brightness == Brightness.dark,
    'LocalFlow ignores brightness and stays near-black',
  );
  // Material's monochrome scheme still paints error in red. Remap it onto neutrals.
  final neutral = ColorScheme.fromSeed(
    seedColor: const Color(0xFF808080),
    brightness: Brightness.dark,
    dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
  );
  return neutral.copyWith(
    primary: localFlowAccent,
    onPrimary: Colors.white,
    primaryContainer: _surface6,
    onPrimaryContainer: _ink,
    primaryFixed: _surface6,
    primaryFixedDim: _surface5,
    onPrimaryFixed: _ink,
    onPrimaryFixedVariant: _inkMuted,
    secondary: _icon,
    onSecondary: localFlowBackground,
    secondaryContainer: _surface5,
    onSecondaryContainer: _ink,
    secondaryFixed: _surface6,
    secondaryFixedDim: _surface5,
    onSecondaryFixed: _ink,
    onSecondaryFixedVariant: _inkMuted,
    tertiary: _inkMuted,
    onTertiary: localFlowBackground,
    tertiaryContainer: _surface6,
    onTertiaryContainer: _ink,
    tertiaryFixed: _surface6,
    tertiaryFixedDim: _surface5,
    onTertiaryFixed: _ink,
    onTertiaryFixedVariant: _inkMuted,
    inversePrimary: localFlowAccent,
    error: _ink,
    onError: Colors.black,
    errorContainer: _surface3,
    onErrorContainer: _ink,
    surface: localFlowBackground,
    surfaceDim: localFlowBackground,
    surfaceBright: _surface4,
    surfaceContainerLowest: localFlowBackground,
    surfaceContainerLow: _surface1,
    surfaceContainer: _surface2,
    surfaceContainerHigh: _surface3,
    surfaceContainerHighest: _surface4,
    onSurface: _ink,
    onSurfaceVariant: _inkMuted,
    outline: _outline,
    outlineVariant: _outlineQuiet,
    inverseSurface: _ink,
    onInverseSurface: localFlowBackground,
    surfaceTint: Colors.transparent,
    // ignore: deprecated_member_use
    background: localFlowBackground,
    // ignore: deprecated_member_use
    onBackground: _ink,
    // ignore: deprecated_member_use
    surfaceVariant: _surface4,
  );
}

/// Light LocalSend menus stay [Colors.teal.shade100].
/// Dark menus, including LocalFlow, stay [Colors.grey.shade700].
Color popupMenuDividerColor(ThemeData theme) {
  if (theme.brightness != Brightness.light) {
    return Colors.grey.shade700;
  }
  return Colors.teal.shade100;
}
