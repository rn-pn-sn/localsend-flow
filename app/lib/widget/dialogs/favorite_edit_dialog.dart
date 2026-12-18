import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/flow/favorites/favorite_auto_accept_messages.dart';
import 'package:localsend_app/flow/favorites/favorite_color_picker.dart';
import 'package:localsend_app/flow/favorites/favorite_delete_button.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/favorite_flows_editor.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';
import 'package:localsend_app/provider/device_info_provider.dart';
import 'package:localsend_app/provider/favorites_provider.dart';
import 'package:localsend_app/provider/http_provider.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/widget/dialogs/error_dialog.dart';
import 'package:localsend_app/widget/dialogs/favorite_delete_dialog.dart';
import 'package:localsend_isolates/model/device.dart';
import 'package:localsend_isolates/rust/api/model.dart';
import 'package:localsend_isolates/util/rust.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:routerino/routerino.dart';

/// A dialog to add or edit a favorite device.
class FavoriteEditDialog extends StatefulWidget {
  final FavoriteDevice? favorite;
  final Device? prefilledDevice;

  const FavoriteEditDialog({
    this.favorite,
    this.prefilledDevice,
  });

  @override
  State<FavoriteEditDialog> createState() => _FavoriteEditDialogState();
}

class _FavoriteEditDialogState extends State<FavoriteEditDialog> with Refena {
  final _ipController = TextEditingController();
  final _portController = TextEditingController();
  final _aliasController = TextEditingController();
  bool _fetching = false;
  String? _error;
  String? _portError;
  int? _color;
  bool _autoAcceptMessages = false;
  List<FavoriteFlow> _flows = const [];
  String? _flowsError;

  @override
  void initState() {
    super.initState();

    _ipController.text = widget.prefilledDevice?.ip ?? widget.favorite?.ip ?? '';
    _aliasController.text = widget.prefilledDevice?.alias ?? widget.favorite?.alias ?? '';
    _color = widget.favorite?.color;
    _autoAcceptMessages = widget.favorite?.autoAcceptMessages ?? false;
    _flows = widget.favorite?.flows ?? const [];

    ensureRef((ref) {
      _portController.text =
          widget.prefilledDevice?.port.toString() ?? widget.favorite?.port.toString() ?? ref.read(settingsProvider).port.toString();
    });
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _aliasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // [FLOW] Fill the window. The default dialog stays a narrow column with empty space around it.
    final panelWidth = MediaQuery.sizeOf(context).width - 48;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      constraints: BoxConstraints(minWidth: panelWidth, maxWidth: panelWidth),
      // [FLOW] The edit screen has no "Settings" title. Adding a favorite still names the dialog.
      title: widget.favorite == null ? Text(t.dialogs.favoriteEditDialog.titleAdd) : null,
      content: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.dialogs.favoriteEditDialog.name),
            const SizedBox(height: 5),
            TextFormField(
              controller: _aliasController,
              decoration: InputDecoration(
                hintText: t.dialogs.favoriteEditDialog.auto,
              ),
              enabled: !_fetching,
            ),
            const SizedBox(height: 16),
            Text(t.dialogs.favoriteEditDialog.ip),
            const SizedBox(height: 5),
            TextFormField(
              controller: _ipController,
              autofocus: widget.favorite == null && widget.prefilledDevice == null,
              enabled: !_fetching,
            ),
            const SizedBox(height: 16),
            Text(t.dialogs.favoriteEditDialog.port),
            const SizedBox(height: 5),
            TextFormField(
              controller: _portController,
              decoration: InputDecoration(errorText: _portError),
              enabled: !_fetching,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            // [FLOW] Optional highlight color. Null leaves nearby tiles and the receive screen uncolored.
            FavoriteColorPicker(
              color: _color,
              enabled: !_fetching,
              onChanged: (color) => setState(() => _color = color),
            ),
            const SizedBox(height: 16),
            // [FLOW] Short messages from this device are copied without a receive screen. A link still asks.
            FavoriteAutoAcceptMessages(
              value: _autoAcceptMessages,
              enabled: !_fetching,
              onChanged: (value) => setState(() => _autoAcceptMessages = value),
            ),
            const SizedBox(height: 16),
            // [FLOW] Named save targets for this device. A flow without a folder uses the usual destination.
            FavoriteFlowsEditor(
              initialFlows: widget.favorite?.flows ?? const [],
              enabled: !_fetching,
              errorText: _flowsError,
              onChanged: (flows) {
                _flows = flows;
                if (_flowsError != null && favoriteFlowsHaveNames(flows) && favoriteFlowFiltersAreUnique(flows)) {
                  setState(() => _flowsError = null);
                }
              },
            ),
            if (widget.favorite != null) ...[
              const SizedBox(height: 16),
              // [FLOW] Delete stays red and spans the dialog. The theme warning color is not red.
              FavoriteDeleteButton(
                onPressed: () async {
                  final result = await showDialog<bool>(
                    context: context,
                    builder: (_) => FavoriteDeleteDialog(widget.favorite!),
                  );

                  if (context.mounted && result == true) {
                    await context.ref.redux(favoritesProvider).dispatchAsync(RemoveFavoriteAction(deviceFingerprint: widget.favorite!.fingerprint));
                    if (context.mounted) {
                      context.pop();
                    }
                  }
                },
              ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Text(t.general.error, style: TextStyle(color: Theme.of(context).colorScheme.warning)),
                    if (_error != null) ...[
                      const SizedBox(width: 5),
                      InkWell(
                        onTap: () async {
                          await showDialog(
                            context: context,
                            builder: (_) => ErrorDialog(error: _error!),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Icon(Icons.info, color: Theme.of(context).colorScheme.warning, size: 20),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          child: Text(t.general.cancel),
        ),
        FilledButton(
          onPressed: _fetching
              ? null
              : () async {
                  if (_ipController.text.isEmpty) {
                    return;
                  }

                  final port = int.tryParse(_portController.text);
                  if (port == null || port < 1 || port > 65535) {
                    setState(() => _portError = t.dialogs.favoriteEditDialog.invalidPort);
                    return;
                  }
                  setState(() => _portError = null);

                  // [FLOW] A flow needs a name, and a filter name cannot be reused.
                  if (!favoriteFlowsHaveNames(_flows)) {
                    setState(() => _flowsError = flowLabels.nameRequired);
                    return;
                  }
                  if (!favoriteFlowFiltersAreUnique(_flows)) {
                    setState(() => _flowsError = flowLabels.filterDuplicate);
                    return;
                  }
                  final flows = normalizeFavoriteFlows(_flows);

                  if (widget.favorite != null) {
                    // Update existing favorite
                    final existingFavorite = widget.favorite!;
                    final trimmedNewAlias = _aliasController.text.trim();
                    if (trimmedNewAlias.isEmpty) {
                      return;
                    }

                    await ref
                        .redux(favoritesProvider)
                        .dispatchAsync(
                          UpdateFavoriteAction(
                            existingFavorite.copyWith(
                              ip: _ipController.text,
                              port: port,
                              alias: trimmedNewAlias,
                              customAlias: existingFavorite.customAlias || trimmedNewAlias != existingFavorite.alias,
                              color: _color,
                              autoAcceptMessages: _autoAcceptMessages,
                              flows: flows,
                            ),
                          ),
                        );
                    if (context.mounted) {
                      context.pop();
                    }
                  } else {
                    // Add new favorite
                    final ip = _ipController.text;
                    final https = ref.read(settingsProvider).https;
                    setState(() {
                      _fetching = true;
                    });

                    try {
                      final payload = ref.read(deviceFullInfoProvider).toRegisterDto();
                      // A device picked from the list is already known by its fingerprint,
                      // so nobody else answering on its address may be saved in its place.
                      // An address typed in by hand is trusted on first use.
                      final knownFingerprint = widget.prefilledDevice?.fingerprint;
                      final http = ref.read(httpProvider);
                      final response = await (knownFingerprint != null ? http.pinnedTo(knownFingerprint) : http.discovery).register(
                        protocol: https ? ProtocolType.https : ProtocolType.http,
                        ip: ip,
                        port: port,
                        payload: payload,
                      );

                      // Without encryption there is no certificate to pin, so the claimed fingerprint is all there is to compare.
                      if (knownFingerprint != null && response.fingerprint != knownFingerprint) {
                        throw StateError('The device at $ip:$port is not the selected device.');
                      }

                      final name = _aliasController.text.trim();

                      await ref
                          .redux(favoritesProvider)
                          .dispatchAsync(
                            AddFavoriteAction(
                              FavoriteDevice.fromValues(
                                fingerprint: response.fingerprint,
                                ip: _ipController.text,
                                port: port,
                                alias: name.isEmpty ? response.body.alias : name,
                                // [FLOW] Remember the type for the favorites tile. Editing name or IP leaves it in place via copyWith.
                                deviceType: widget.prefilledDevice?.deviceType ?? response.body.deviceType?.toDart(),
                                color: _color,
                                autoAcceptMessages: _autoAcceptMessages,
                                flows: flows,
                              ),
                            ),
                          );

                      if (context.mounted) {
                        context.pop();
                      }
                    } catch (e) {
                      if (!mounted) {
                        // The dialog was closed while the request was running.
                        return;
                      }
                      setState(() {
                        _fetching = false;
                        _error = e.toString();
                      });
                    }
                  }
                },
          child: Text(t.general.confirm),
        ),
      ],
    );
  }
}
