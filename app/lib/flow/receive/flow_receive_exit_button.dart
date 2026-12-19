import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/util/native/exit_helper.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/widget/custom_icon_button.dart';

/// Power button on the left of the receive tab. Quits the app, same as tray Exit.
class FlowReceiveExitButton extends StatelessWidget {
  final Future<void> Function()? onExit;

  const FlowReceiveExitButton({this.onExit, super.key});

  @override
  Widget build(BuildContext context) {
    final label = checkPlatform([TargetPlatform.windows]) ? t.tray.closeWindows : t.tray.close;
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Tooltip(
          message: label,
          child: CustomIconButton(
            key: const ValueKey('flow-exit-btn'),
            onPressed: () async {
              final exit = onExit ?? exitApp;
              await exit();
            },
            child: const Icon(Icons.power_settings_new),
          ),
        ),
      ),
    );
  }
}
