import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/favorite_color.dart';

/// Palette for a favorite's highlight color, including a choice for no color.
class FavoriteColorPicker extends StatelessWidget {
  final int? color;
  final ValueChanged<int?> onChanged;
  final bool enabled;
  final bool showLabel;

  const FavoriteColorPicker({
    required this.color,
    required this.onChanged,
    this.enabled = true,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          const Text(favoriteColorLabel),
          const SizedBox(height: 5),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Swatch(
              label: favoriteColorNoneLabel,
              selected: color == null,
              enabled: enabled,
              onTap: () => onChanged(null),
              child: const Icon(Icons.block, size: 18),
            ),
            for (final value in favoriteColorPalette)
              _Swatch(
                label: favoriteColorLabel,
                selected: color == value,
                enabled: enabled,
                fill: Color(value),
                onTap: () => onChanged(value),
              ),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final Color? fill;
  final Widget? child;
  final VoidCallback onTap;

  const _Swatch({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.fill,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: Material(
        color: fill ?? Colors.transparent,
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? outline : outline.withValues(alpha: 0.35),
            width: selected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 36,
            height: 36,
            child: child == null ? null : Center(child: child),
          ),
        ),
      ),
    );
  }
}
