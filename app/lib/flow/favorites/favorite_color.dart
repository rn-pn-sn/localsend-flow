import 'package:flutter/material.dart';

const String favoriteColorLabel = 'Color';

const String favoriteColorNoneLabel = 'None';

/// Eight colors that stay distinct on light and dark panels.
const List<int> favoriteColorPalette = <int>[
  0xFFD32F2F,
  0xFFF57C00,
  0xFFFBC02D,
  0xFF388E3C,
  0xFF00897B,
  0xFF1976D2,
  0xFF7B1FA2,
  0xFFC2185B,
];

/// Favorite color wins. Otherwise the color the device announced. Otherwise none.
int? deviceHighlightColor({required int? announced, required int? favorite}) => favorite ?? announced;

/// Black or white, whichever stays readable on [argb].
Color deviceHighlightOnColor(int argb) {
  final brightness = ThemeData.estimateBrightnessForColor(Color(argb));
  return brightness == Brightness.dark ? Colors.white : Colors.black;
}

const _tileFillAlpha = 0.18;
const _tileBorderAlpha = 0.85;
const _washAlpha = 0.12;

/// Paints a favorite color over [child]. A null [color] returns [child] unchanged.
///
/// Tiles use a translucent fill and a border. [wash] sits behind the child at a
/// lower alpha so a full screen stays readable and a transparent scaffold still
/// shows the page behind it.
class FavoriteColorHighlight extends StatelessWidget {
  final int? color;
  final Widget child;
  final BorderRadius borderRadius;
  final bool wash;

  const FavoriteColorHighlight({
    required this.color,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.wash = false,
  });

  @override
  Widget build(BuildContext context) {
    final argb = color;
    if (argb == null) {
      return child;
    }
    final paint = Color(argb);
    if (wash) {
      return Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: paint.withValues(alpha: _washAlpha)),
          child,
        ],
      );
    }
    return Stack(
      // A fixed-width parent is wider than the tile's content. Pass that width
      // through so the tile fills the highlight instead of leaving a strip.
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: paint.withValues(alpha: _tileFillAlpha),
                borderRadius: borderRadius,
                border: Border.all(color: paint.withValues(alpha: _tileBorderAlpha), width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
