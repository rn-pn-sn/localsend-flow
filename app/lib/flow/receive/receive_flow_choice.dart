import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/favorite_color.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/favorite_flow_mark.dart';
import 'package:localsend_app/flow/receive/receive_flow.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';
import 'package:localsend_app/provider/favorites_provider.dart';
import 'package:localsend_app/provider/network/server/server_provider.dart';
import 'package:localsend_app/provider/selection/selected_receiving_files_provider.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/util/favorites.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// Panels for each flow, then the usual save. Each panel accepts. Decline stays centered underneath.
class ReceiveFlowChoice extends StatelessWidget {
  final List<FavoriteFlow> flows;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const ReceiveFlowChoice({
    required this.flows,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final selectedFiles = context.watch(selectedReceivingFilesProvider);
    final colorMode = context.watch(settingsProvider.select((state) => state.colorMode));
    final enabled = selectedFiles.isNotEmpty;
    final scheme = Theme.of(context).colorScheme;
    final sender = context.watch(serverProvider.select((state) => state?.session?.sender));
    final favoriteColor = sender == null ? null : context.watch(favoritesProvider.select((favorites) => favorites.findDevice(sender)?.color));
    // Favorite color wins, then the color the sender announced. Neither leaves the theme accent.
    final highlight = deviceHighlightColor(announced: sender?.color, favorite: favoriteColor);
    final flowBackground = highlight == null ? scheme.primary : Color(highlight);
    final flowForeground = highlight == null ? scheme.onPrimary : deviceHighlightOnColor(highlight);
    final usualBackground = colorMode == ColorMode.yaru ? scheme.surface : scheme.error;
    final usualForeground = colorMode == ColorMode.yaru ? scheme.onSurface : scheme.onError;

    Future<void> choose(FavoriteFlow? flow) async {
      if (flow != null) {
        final session = context.ref.read(serverProvider)?.session;
        final duplicate = await receiveFlowDuplicateName(
          flow: flow,
          sessionDirectory: session?.destinationDirectory,
          saveToGallery: session?.saveToGallery ?? false,
          fileNames: selectedFiles.values,
        );
        if (!context.mounted) {
          return;
        }
        if (duplicate != null) {
          await showReceiveFlowDuplicateDialog(context, duplicate);
          if (!context.mounted) {
            return;
          }
          onDecline();
          return;
        }
      }
      if (!context.mounted) {
        return;
      }
      applyReceiveFlowChoice(context.ref, flow);
      onAccept();
    }

    return Column(
      children: [
        for (final flow in flows) ...[
          _Panel(
            leading: favoriteFlowHasMark(flow) ? FavoriteFlowMark(flow: flow, size: 40) : null,
            title: flow.name,
            background: flowBackground,
            foreground: flowForeground,
            onPressed: enabled ? () => choose(flow) : null,
          ),
          const SizedBox(height: 8),
        ],
        _Panel(
          leading: const Icon(Icons.check_circle),
          title: t.general.accept,
          background: usualBackground,
          foreground: usualForeground,
          onPressed: enabled ? () => choose(null) : null,
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              elevation: colorMode == ColorMode.yaru ? 0 : null,
              backgroundColor: usualBackground,
              foregroundColor: usualForeground,
            ),
            onPressed: onDecline,
            icon: const Icon(Icons.close),
            label: Text(t.general.decline),
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  final Widget? leading;
  final String title;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  const _Panel({
    required this.leading,
    required this.title,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withValues(alpha: 0.38),
          disabledForegroundColor: foreground.withValues(alpha: 0.38),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: foreground)),
            ),
          ],
        ),
      ),
    );
  }
}
