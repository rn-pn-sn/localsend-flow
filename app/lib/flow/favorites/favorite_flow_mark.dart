import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/flow_action_icon_cache.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';

/// True when the flow has an action icon or an alphabet icon to draw.
bool favoriteFlowHasMark(FavoriteFlow flow) {
  return flowActionIconBytes(flow.action) != null || favoriteFlowIcon(flow.icon) != null;
}

/// The action icon when one is cached, otherwise the alphabet icon.
/// [offerPicker] keeps the alphabet button in the editor. It stays inactive when [onPickIcon] is null.
/// A cached action icon replaces that button.
class FavoriteFlowMark extends StatelessWidget {
  final FavoriteFlow flow;
  final double size;
  final bool offerPicker;
  final VoidCallback? onPickIcon;

  const FavoriteFlowMark({required this.flow, this.size = 24, this.offerPicker = false, this.onPickIcon});

  @override
  Widget build(BuildContext context) {
    final bytes = flowActionIconBytes(flow.action);
    if (bytes != null) {
      final image = Image.memory(bytes, width: size, height: size, fit: BoxFit.contain, gaplessPlayback: true);
      if (offerPicker) {
        return SizedBox(width: 48, height: 48, child: Center(child: image));
      }
      return image;
    }
    final icon = favoriteFlowIcon(flow.icon);
    if (offerPicker) {
      return IconButton(
        tooltip: flowLabels.icon,
        onPressed: onPickIcon,
        icon: Icon(icon ?? Icons.block),
      );
    }
    if (icon == null) {
      return const SizedBox.shrink();
    }
    return Icon(icon, size: size);
  }
}
