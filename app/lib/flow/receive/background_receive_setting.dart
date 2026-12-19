import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/background_receive.dart';
import 'package:localsend_app/flow/receive/flow_action_overlay.dart';
import 'package:localsend_app/provider/tv_provider.dart';
import 'package:localsend_app/widget/tv_focus_ring.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// Android receive setting. Keeps the process alive and posts a notification for a request.
class BackgroundReceiveSetting extends StatefulWidget {
  const BackgroundReceiveSetting({super.key});

  @override
  State<BackgroundReceiveSetting> createState() => _BackgroundReceiveSettingState();
}

class _BackgroundReceiveSettingState extends State<BackgroundReceiveSetting> {
  bool _enabled = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      isBackgroundReceiveEnabled().then((enabled) {
        if (mounted) {
          setState(() => _enabled = enabled);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = flowLabels;
    return _SettingRow(
      label: labels.backgroundReceive,
      description: labels.backgroundReceiveDescription,
      child: _toggle(context),
    );
  }

  Widget _toggle(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = theme.inputDecorationTheme.borderRadius;
    final toggle = Switch(
      value: _enabled,
      onChanged: _onChanged,
      activeTrackColor: theme.colorScheme.primary,
      activeThumbColor: theme.colorScheme.onPrimary,
      inactiveThumbColor: theme.colorScheme.outline,
      inactiveTrackColor: theme.colorScheme.surface,
    );
    if (!context.watch(tvProvider)) {
      return Stack(
        children: [
          Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              color: theme.inputDecorationTheme.fillColor,
              borderRadius: borderRadius,
            ),
          ),
          Positioned.fill(child: Center(child: toggle)),
        ],
      );
    }
    return InkWell(
      onTap: () => _onChanged(!_enabled),
      borderRadius: borderRadius,
      child: TvFocusRing(
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        child: Ink(
          height: 50,
          decoration: BoxDecoration(
            color: theme.inputDecorationTheme.fillColor,
            borderRadius: borderRadius,
          ),
          child: Center(child: ExcludeFocus(child: toggle)),
        ),
      ),
    );
  }

  Future<void> _onChanged(bool enabled) async {
    setState(() => _enabled = enabled);
    await setBackgroundReceiveEnabled(enabled);
    if (enabled) {
      await ensureFlowActionOverlay();
    }
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final String description;
  final Widget child;

  const _SettingRow({required this.label, required this.description, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(width: 150, child: child),
        ],
      ),
    );
  }
}
