import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/favorite_color.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';
import 'package:localsend_app/util/device_type_ext.dart';

const _tileWidth = 110.0;
const _tileRadius = BorderRadius.all(Radius.circular(12));

/// Favorites as tiles: device-type icon, alias, then IP.
class FavoriteDevicesGrid extends StatelessWidget {
  final List<FavoriteDevice> favorites;
  final void Function(FavoriteDevice favorite) onTap;

  const FavoriteDevicesGrid({
    required this.favorites,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final favorite in favorites)
          SizedBox(
            width: _tileWidth,
            child: _FavoriteTile(
              favorite: favorite,
              onTap: () => onTap(favorite),
            ),
          ),
      ],
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final FavoriteDevice favorite;
  final VoidCallback onTap;

  const _FavoriteTile({required this.favorite, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tile = Material(
      color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.45),
      borderRadius: _tileRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_iconFor(favorite), size: 46),
              const SizedBox(height: 6),
              Text(
                favorite.alias,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                favorite.ip,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
    return FavoriteColorHighlight(
      color: favorite.color,
      borderRadius: _tileRadius,
      child: tile,
    );
  }
}

IconData _iconFor(FavoriteDevice favorite) {
  final deviceType = favorite.deviceType;
  if (deviceType == null) {
    return Icons.devices;
  }
  return deviceType.icon;
}
