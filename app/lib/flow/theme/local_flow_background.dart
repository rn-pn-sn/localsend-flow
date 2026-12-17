import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:localsend_app/flow/theme/local_flow_dialog_blur.dart';
import 'package:localsend_app/flow/theme/local_flow_theme.dart';
import 'package:routerino/routerino.dart';

const localFlowGridKey = ValueKey<String>('local-flow-grid');

final _dialogBlur = ImageFilter.blur(sigmaX: 8, sigmaY: 8);

/// Opaque near-black page with a faint neutral grid.
/// On any other theme the grid stays hidden and the dialog blur stays off.
/// While a dialog is open on LocalFlow, the page and the grid blur together.
///
/// The frame around [child] does not change shape when the theme or a dialog
/// changes. Inserting it only then used to reparent the home [PageView], which
/// built itself again on the first tab.
class LocalFlowPageBackground extends StatelessWidget {
  final Widget child;

  const LocalFlowPageBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    final paints = localFlowPaintsGrid(Theme.of(context));
    return ValueListenableBuilder<int>(
      valueListenable: localFlowDialogDepth,
      builder: (context, dialogs, child) {
        return ColoredBox(
          color: paints ? localFlowBackground : Colors.transparent,
          child: ImageFiltered(
            enabled: paints && dialogs > 0,
            imageFilter: _dialogBlur,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: _LocalFlowGrid(shown: paints),
                  ),
                ),
                child!,
              ],
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _LocalFlowGrid extends StatelessWidget {
  final bool shown;

  const _LocalFlowGrid({required this.shown});

  @override
  Widget build(BuildContext context) {
    if (!shown) {
      return const SizedBox.shrink();
    }
    return const RepaintBoundary(
      child: CustomPaint(
        key: localFlowGridKey,
        painter: _LocalFlowGridPainter(),
        child: SizedBox.expand(),
      ),
    );
  }
}

class _LocalFlowGridPainter extends CustomPainter {
  const _LocalFlowGridPainter();

  static const _step = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x09FFFFFF)
      ..strokeWidth = 1;
    for (double x = 0.5; x <= size.width; x += _step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0.5; y <= size.height; y += _step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Keeps the route name of the page and paints the LocalFlow grid behind it.
class LocalFlowPageTransition extends RouterinoTransition {
  const LocalFlowPageTransition(this.inner);

  final RouterinoTransition inner;

  @override
  PageRoute<T> getRoute<T, W extends Widget>(SimpleWidgetBuilder<W> builder) {
    final settings = RouteSettings(name: W.toString());
    Widget page() => LocalFlowPageBackground(child: builder());
    final transition = inner;
    if (transition is RouterinoCupertinoTransition) {
      return CupertinoPageRoute<T>(builder: (_) => page(), settings: settings);
    }
    if (transition is RouterinoNoTransition) {
      return PageRouteBuilder<T>(
        pageBuilder: (_, _, _) => page(),
        settings: settings,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      );
    }
    if (transition is RouterinoFadeTransition) {
      return PageRouteBuilder<T>(
        pageBuilder: (_, animation, _) {
          return FadeTransition(opacity: animation, child: page());
        },
        settings: settings,
        transitionDuration: transition.duration,
        reverseTransitionDuration: transition.duration,
      );
    }
    return MaterialPageRoute<T>(builder: (_) => page(), settings: settings);
  }
}
