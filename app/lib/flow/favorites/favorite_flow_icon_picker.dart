import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/util/fingerprint_alphabet.dart';

/// Picks an icon from the device-verification alphabet, or clears it.
Future<void> showFavoriteFlowIconPicker({
  required BuildContext context,
  required int? selected,
  required ValueChanged<int?> onSelected,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(flowLabels.icon),
        content: SizedBox(
          width: 320,
          height: 360,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6),
            itemCount: iconAlphabet.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return IconButton(
                  tooltip: flowLabels.noIcon,
                  onPressed: () {
                    onSelected(null);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.block),
                );
              }
              final icon = iconAlphabet[index - 1];
              final isSelected = icon.codePoint == selected;
              return IconButton(
                onPressed: () {
                  onSelected(icon.codePoint);
                  Navigator.pop(context);
                },
                icon: Icon(icon, color: isSelected ? Theme.of(context).colorScheme.primary : null),
              );
            },
          ),
        ),
      );
    },
  );
}
