import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';

/// Switch for copying a short message from this favorite without a receive screen.
class FavoriteAutoAcceptMessages extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  const FavoriteAutoAcceptMessages({
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final labels = flowLabels;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(labels.autoAcceptMessages),
      subtitle: Text(labels.autoAcceptMessagesDescription),
      value: value,
      onChanged: enabled ? onChanged : null,
    );
  }
}
