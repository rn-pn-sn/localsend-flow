import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/favorite_color_picker.dart';
import 'package:localsend_app/provider/persistence_provider.dart';
import 'package:localsend_isolates/isolate.dart';
import 'package:refena_flutter/refena_flutter.dart';

const String flowDeviceColorLabel = 'Device color';

/// ARGB color this device announces. Null means no color.
final flowDeviceColorProvider = NotifierProvider<FlowDeviceColorNotifier, int?>((ref) {
  return FlowDeviceColorNotifier();
});

class FlowDeviceColorNotifier extends Notifier<int?> {
  @override
  int? init() => ref.read(persistenceProvider).getFlowDeviceColor();

  Future<void> setColor(int? color) async {
    await ref.read(persistenceProvider).setFlowDeviceColor(color);
    state = color;
    ref.redux(parentIsolateProvider).dispatch(IsolateSyncDeviceColorAction(color));
  }
}

/// Settings row under the device name.
class FlowDeviceColorSetting extends StatelessWidget {
  const FlowDeviceColorSetting();

  @override
  Widget build(BuildContext context) {
    final color = context.ref.watch(flowDeviceColorProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(flowDeviceColorLabel),
          const SizedBox(height: 5),
          FavoriteColorPicker(
            color: color,
            showLabel: false,
            onChanged: (color) {
              unawaited(context.ref.notifier(flowDeviceColorProvider).setColor(color));
            },
          ),
        ],
      ),
    );
  }
}
