import 'package:flutter/material.dart';

/// An upstream advanced setting that stays on screen.
///
/// While [enabled] is false the control is visible but cannot be changed.
/// The stored value is left as it is.
class AdvancedSetting extends StatelessWidget {
  final bool enabled;
  final Widget child;

  const AdvancedSetting({
    required this.enabled,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (enabled) {
      return child;
    }

    return Semantics(
      enabled: false,
      child: Opacity(
        opacity: 0.5,
        child: ExcludeFocus(
          child: IgnorePointer(child: child),
        ),
      ),
    );
  }
}
