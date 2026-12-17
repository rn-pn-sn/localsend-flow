import 'package:flutter/material.dart';

/// How many [DialogRoute]s are open. The page background blurs while this is above zero.
final ValueNotifier<int> localFlowDialogDepth = ValueNotifier<int>(0);

/// Counts popup dialogs. Menus and bottom sheets are not [DialogRoute]s.
class LocalFlowDialogBlur extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is DialogRoute) {
      localFlowDialogDepth.value++;
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _close(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _close(route);
  }

  void _close(Route<dynamic> route) {
    if (route is DialogRoute && localFlowDialogDepth.value > 0) {
      localFlowDialogDepth.value--;
    }
  }
}
