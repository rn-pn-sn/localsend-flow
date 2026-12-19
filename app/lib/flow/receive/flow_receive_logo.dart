import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/provider/local_ip_provider.dart';
import 'package:localsend_app/provider/network/server/server_provider.dart';
import 'package:localsend_app/widget/rotating_widget.dart';
import 'package:localsend_isolates/isolate.dart';
import 'package:refena_flutter/refena_flutter.dart';

const flowReceiveLogoSpinDuration = Duration(seconds: 15);
const flowReceiveLogoRestartSpinDuration = Duration(seconds: 2);

/// What a tap on the receive-tab logo should do.
enum FlowReceiveLogoAction { start, restart }

FlowReceiveLogoAction flowReceiveLogoAction({required bool serverRunning}) {
  return serverRunning ? FlowReceiveLogoAction.restart : FlowReceiveLogoAction.start;
}

/// Tapping the receive-tab logo starts a stopped server or restarts a running one.
class FlowReceiveLogo extends StatefulWidget {
  final Widget child;
  final bool spinning;
  final bool animationsEnabled;
  final Future<void> Function()? onActivate;
  final Future<bool> Function()? restartOverride;

  const FlowReceiveLogo({
    required this.child,
    this.spinning = false,
    this.animationsEnabled = true,
    this.onActivate,
    this.restartOverride,
    super.key,
  });

  @override
  State<FlowReceiveLogo> createState() => _FlowReceiveLogoState();
}

class _FlowReceiveLogoState extends State<FlowReceiveLogo> with Refena {
  bool _busy = false;
  bool _hovered = false;
  bool _restarting = false;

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
      final restartOverride = widget.restartOverride;
      if (restartOverride != null) {
        await _restart(restartOverride);
        return;
      }
      await _startOrRestart();
    } catch (e) {
      if (mounted) {
        await _showNotice(e.toString());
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

    await _restart(() async {
      final newServerState = await server.restartServerFromSettings();
      if (newServerState == null) {
        return false;
      }
      ref.redux(parentIsolateProvider).dispatch(IsolateDiscoveryRestartAction());
      unawaited(ref.redux(localIpProvider).dispatchAsync(FetchLocalIpAction()));
      return true;
    });
  }

  Future<void> _restart(Future<bool> Function() restart) async {
    if (widget.animationsEnabled) {
      setState(() => _restarting = true);
    }
    try {
      final ok = await restart();
      if (!mounted) {
        return;
      }
      await _showNotice(ok ? flowLabels.serverRestarted : flowLabels.serverRestartFailed);
    } catch (_) {
      if (mounted) {
        await _showNotice(flowLabels.serverRestartFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _restarting = false);
      }
    }
  }

  Future<void> _showNotice(String text) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    final controller = messenger.showSnackBar(SnackBar(content: Text(text)));
    await controller.closed;
  }

  @override
  Widget build(BuildContext context) {
    final restarting = _restarting && widget.animationsEnabled;
    final spinning = widget.animationsEnabled && (restarting || widget.spinning);
    final glow = Theme.of(context).colorScheme.primary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        key: const ValueKey('flow-receive-logo'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          unawaited(_activate());
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: glow.withValues(alpha: 0.55),
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ]
                : const [],
          ),
          child: RotatingWidget(
            duration: restarting ? flowReceiveLogoRestartSpinDuration : flowReceiveLogoSpinDuration,
            spinning: spinning,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
