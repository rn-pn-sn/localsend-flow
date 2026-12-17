import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/favorite_flow_icon_picker.dart';
import 'package:localsend_app/flow/favorites/favorite_flow_mark.dart';
import 'package:localsend_app/flow/favorites/flow_action_icon_cache.dart';
import 'package:localsend_app/flow/favorites/flow_action_picker.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/flow_action_open.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/util/native/macos_channel.dart';
import 'package:localsend_app/util/native/pick_directory_path.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// Up to [maxFavoriteFlows] named flows. Order is the order they were added.
class FavoriteFlowsEditor extends StatefulWidget {
  final List<FavoriteFlow> initialFlows;
  final bool enabled;
  final String? errorText;
  final ValueChanged<List<FavoriteFlow>> onChanged;

  const FavoriteFlowsEditor({
    required this.initialFlows,
    required this.onChanged,
    this.enabled = true,
    this.errorText,
  });

  @override
  State<FavoriteFlowsEditor> createState() => _FavoriteFlowsEditorState();
}

class _FavoriteFlowsEditorState extends State<FavoriteFlowsEditor> {
  late final List<FavoriteFlow> _flows;
  late final List<TextEditingController> _names;
  late final List<TextEditingController> _filters;

  @override
  void initState() {
    super.initState();
    _flows = [...widget.initialFlows.take(maxFavoriteFlows)];
    _names = [for (final flow in _flows) TextEditingController(text: flow.name)];
    _filters = [for (final flow in _flows) TextEditingController(text: flow.filter ?? '')];
  }

  @override
  void dispose() {
    for (final controller in _names) {
      controller.dispose();
    }
    for (final controller in _filters) {
      controller.dispose();
    }
    super.dispose();
  }

  void _emit() {
    widget.onChanged([
      for (var i = 0; i < _flows.length; i++) _flows[i].copyWith(name: _names[i].text, filter: _filters[i].text),
    ]);
  }

  void _add() {
    if (_flows.length >= maxFavoriteFlows) {
      return;
    }
    setState(() {
      _flows.add(const FavoriteFlow(name: ''));
      _names.add(TextEditingController());
      _filters.add(TextEditingController());
    });
    _emit();
  }

  void _remove(int index) {
    setState(() {
      _names.removeAt(index).dispose();
      _filters.removeAt(index).dispose();
      _flows.removeAt(index);
    });
    _emit();
  }

  Future<void> _pickFolder(int index) async {
    final directory = await pickDirectoryPath();
    if (directory == null || !mounted) {
      return;
    }
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      await persistDestinationFolderAccess(directory);
    }
    if (!mounted) {
      return;
    }
    setState(() => _flows[index] = _flows[index].copyWith(directory: directory));
    _emit();
  }

  void _clearFolder(int index) {
    setState(() => _flows[index] = _flows[index].copyWith(directory: null));
    _emit();
  }

  void _onFilterChanged() {
    setState(() {});
    _emit();
  }

  void _clearFilter(int index) {
    _filters[index].clear();
    _onFilterChanged();
  }

  /// The first flow keeps the text. A later flow with the same text shows the error.
  String? _duplicateFilterError(int index) {
    final value = favoriteFlowFilter(_filters[index].text);
    if (value == null) {
      return null;
    }
    for (var earlier = 0; earlier < index; earlier++) {
      if (favoriteFlowFilter(_filters[earlier].text) == value) {
        return flowLabels.filterDuplicate;
      }
    }
    return null;
  }

  Future<void> _pickIcon(int index) {
    return showFavoriteFlowIconPicker(
      context: context,
      selected: favoriteFlowIcon(_flows[index].icon)?.codePoint,
      onSelected: (codePoint) {
        setState(() => _flows[index] = _flows[index].copyWith(icon: codePoint));
        _emit();
      },
    );
  }

  Future<void> _pickAction(int index) async {
    final current = favoriteFlowAction(_flows[index].action);
    final picked = await pickFlowAction(context);
    if (picked == null || !mounted) {
      return;
    }
    if (current != null && current != picked) {
      await releaseFlowActionAccess(current);
    }
    if (!mounted) {
      return;
    }
    setState(() => _flows[index] = _flows[index].copyWith(action: picked));
    _emit();
  }

  Future<void> _clearAction(int index) async {
    final current = favoriteFlowAction(_flows[index].action);
    if (current != null) {
      await releaseFlowActionAccess(current);
    }
    if (!mounted) {
      return;
    }
    setState(() => _flows[index] = _flows[index].copyWith(action: null, passReceivedFile: false));
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final strings = flowLabels;
    final settings = context.watch(settingsProvider);
    final quickSaveEnabled = settings.quickSave || settings.quickSaveFromFavorites;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(strings.title),
        const SizedBox(height: 8),
        for (var i = 0; i < _flows.length; i++) ...[
          _FlowCard(
            name: _names[i],
            filter: _filters[i],
            flow: _flows[i],
            enabled: widget.enabled,
            quickSaveEnabled: quickSaveEnabled,
            filterError: _duplicateFilterError(i),
            onNameChanged: _emit,
            onFilterChanged: _onFilterChanged,
            onPickFolder: () => _pickFolder(i),
            onClearFolder: () => _clearFolder(i),
            onClearFilter: () => _clearFilter(i),
            onPickIcon: () => _pickIcon(i),
            onPickAction: () => _pickAction(i),
            onClearAction: () => _clearAction(i),
            onPassReceivedFile: (value) {
              setState(() => _flows[i] = _flows[i].copyWith(passReceivedFile: value));
              _emit();
            },
            onRejectDuplicates: (value) {
              setState(() => _flows[i] = _flows[i].copyWith(rejectDuplicates: value));
              _emit();
            },
            onRemove: () => _remove(i),
          ),
          const SizedBox(height: 8),
        ],
        if (_flows.length < maxFavoriteFlows)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: widget.enabled ? _add : null,
            icon: const Icon(Icons.add),
            label: Text(strings.add),
          ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(widget.errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        if (_flows.isNotEmpty && !quickSaveEnabled)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(strings.quickSaveHint, style: const TextStyle(color: Colors.orange)),
          ),
      ],
    );
  }
}

class _FlowCard extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController filter;
  final FavoriteFlow flow;
  final bool enabled;
  final bool quickSaveEnabled;
  final String? filterError;
  final VoidCallback onNameChanged;
  final VoidCallback onFilterChanged;
  final VoidCallback onPickFolder;
  final VoidCallback onClearFolder;
  final VoidCallback onClearFilter;
  final VoidCallback onPickIcon;
  final VoidCallback onPickAction;
  final VoidCallback onClearAction;
  final ValueChanged<bool> onPassReceivedFile;
  final ValueChanged<bool> onRejectDuplicates;
  final VoidCallback onRemove;

  const _FlowCard({
    required this.name,
    required this.filter,
    required this.flow,
    required this.enabled,
    required this.quickSaveEnabled,
    required this.filterError,
    required this.onNameChanged,
    required this.onFilterChanged,
    required this.onPickFolder,
    required this.onClearFolder,
    required this.onClearFilter,
    required this.onPickIcon,
    required this.onPickAction,
    required this.onClearAction,
    required this.onPassReceivedFile,
    required this.onRejectDuplicates,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final strings = flowLabels;
    final directory = favoriteFlowDirectory(flow.directory);
    final action = favoriteFlowAction(flow.action);
    final radius = Theme.of(context).inputDecorationTheme.borderRadius;
    final filterEnabled = enabled && quickSaveEnabled;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: radius,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                FavoriteFlowMark(flow: flow, offerPicker: true, onPickIcon: enabled ? onPickIcon : null),
                Expanded(
                  child: TextFormField(
                    controller: name,
                    enabled: enabled,
                    decoration: InputDecoration(isDense: true, hintText: strings.name),
                    onChanged: (_) => onNameChanged(),
                  ),
                ),
                IconButton(
                  tooltip: strings.remove,
                  onPressed: enabled ? onRemove : null,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      alignment: Alignment.centerLeft,
                      backgroundColor: Theme.of(context).inputDecorationTheme.fillColor,
                      shape: RoundedRectangleBorder(borderRadius: radius),
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                    ),
                    onPressed: enabled ? onPickFolder : null,
                    child: Row(
                      children: [
                        const Icon(Icons.folder_outlined, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            directory ?? strings.notSet,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (directory != null)
                  IconButton(
                    tooltip: strings.clear,
                    visualDensity: VisualDensity.compact,
                    onPressed: enabled ? onClearFolder : null,
                    icon: const Icon(Icons.clear),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: filter,
                    enabled: filterEnabled,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: strings.filter,
                      errorText: filterError,
                      prefixIcon: const Icon(Icons.filter_alt_outlined, size: 18),
                      prefixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                    onChanged: (_) => onFilterChanged(),
                  ),
                ),
                if (filter.text.trim().isNotEmpty)
                  IconButton(
                    tooltip: strings.clearFilter,
                    visualDensity: VisualDensity.compact,
                    onPressed: filterEnabled ? onClearFilter : null,
                    icon: const Icon(Icons.clear),
                  ),
              ],
            ),
            if (flowActionSupported) ...[
              Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: strings.action,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          alignment: Alignment.centerLeft,
                          backgroundColor: Theme.of(context).inputDecorationTheme.fillColor,
                          shape: RoundedRectangleBorder(borderRadius: radius),
                          foregroundColor: Theme.of(context).colorScheme.onSurface,
                        ),
                        onPressed: enabled ? onPickAction : null,
                        child: Row(
                          children: [
                            const Icon(Icons.play_arrow, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                action == null ? strings.notSet : flowActionCaption(action),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (action != null)
                    IconButton(
                      tooltip: strings.clearAction,
                      visualDensity: VisualDensity.compact,
                      onPressed: enabled ? onClearAction : null,
                      icon: const Icon(Icons.clear),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                dense: true,
                title: Text(strings.passReceivedFile),
                value: action != null && flow.passReceivedFile,
                onChanged: enabled && action != null ? onPassReceivedFile : null,
              ),
            ],
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              dense: true,
              title: Text(strings.rejectDuplicates),
              value: flow.rejectDuplicates,
              onChanged: enabled ? onRejectDuplicates : null,
            ),
          ],
        ),
      ),
    );
  }
}
