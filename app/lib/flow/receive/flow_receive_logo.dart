import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/provider/local_ip_provider.dart';
import 'package:localsend_app/provider/network/server/server_provider.dart';
import 'package:localsend_app/util/ui/snackbar.dart';
import 'package:localsend_isolates/isolate.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// What a tap on the receive-tab logo should do.
enum FlowReceiveLogoAction { start, restart }

FlowReceiveLogoAction flowReceiveLogoAction({required bool serverRunning}) {
  return serverRunning ? FlowReceiveLogoAction.restart : FlowReceiveLogoAction.start;
}

/// Tapping the receive-tab logo starts a stopped server or restarts a running one.
class FlowReceiveLogo extends StatefulWidget {
  final Widget child;
  final Future<void> Function()? onActivate;

  const FlowReceiveLogo({
    required this.child,
    this.onActivate,
    super.key,
  });

  @override
  State<FlowReceiveLogo> createState() => _FlowReceiveLogoState();
}

class _FlowReceiveLogoState extends State<FlowReceiveLogo> with Refena {
  bool _busy = false;

  Future<void> _activate() async {
    if (_busy) {
      return;
    }
    _busy = true;
    try {
      final override = widget.onActivate;
      if (override != null) {
        await override();
        return;
      }
      await _startOrRestart();
    } catch (e) {
      if (mounted) {
        context.showSnackBar(e.toString());
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _startOrRestart() async {
    final server = ref.notifier(serverProvider);
    final action = flowReceiveLogoAction(serverRunning: ref.read(serverProvider) != null);
    if (action == FlowReceiveLogoAction.start) {
      await server.startServerFromSettings();
      return;
    }

    final newServerState = await server.restartServerFromSettings();
    if (newServerState != null) {
      ref.redux(parentIsolateProvider).dispatch(IsolateDiscoveryRestartAction());
      unawaited(ref.redux(localIpProvider).dispatchAsync(FetchLocalIpAction()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final running = widget.onActivate != null ? true : ref.watch(serverProvider) != null;
    return Tooltip(
      message: running ? t.general.restart : t.general.start,
      child: GestureDetector(
        key: const ValueKey('flow-receive-logo'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          unawaited(_activate());
        },
        child: widget.child,
      ),
    );
  }
}
