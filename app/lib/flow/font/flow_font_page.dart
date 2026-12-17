import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localsend_app/flow/font/flow_font.dart';
import 'package:localsend_app/flow/font/system_font_families.dart';
import 'package:localsend_app/provider/tv_provider.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:localsend_app/widget/tv_focus_ring.dart';
import 'package:refena_flutter/refena_flutter.dart';

class FlowFontPage extends StatefulWidget {
  const FlowFontPage({super.key});

  @override
  State<FlowFontPage> createState() => _FlowFontPageState();
}

class _FlowFontPageState extends State<FlowFontPage> {
  List<String>? _families;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final families = await loadSystemFontFamilies();
    if (!mounted) {
      return;
    }
    setState(() => _families = families);
  }

  @override
  Widget build(BuildContext context) {
    final selected = context.ref.watch(flowFontFamilyProvider);
    final isTv = context.ref.watch(tvProvider);
    final families = _families;
    return Scaffold(
      appBar: AppBar(title: const Text(flowFontLabel)),
      body: ResponsiveListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        itemCount: 1 + (families == null ? 1 : families.length),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _FontTile(
              name: null,
              selected: selected,
              autofocus: isTv,
            );
          }
          if (families == null) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final name = families[index - 1];
          return _FontTile(
            name: name,
            selected: selected,
            autofocus: false,
          );
        },
      ),
    );
  }
}

class _FontTile extends StatelessWidget {
  final String? name;
  final String? selected;
  final bool autofocus;

  const _FontTile({
    required this.name,
    required this.selected,
    required this.autofocus,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = name == selected;
    final systemFamily = systemFontPreviewFamily(theme.textTheme.bodyMedium, selected);
    final previewFamily = name ?? systemFamily;
    final nameStyle = systemFamily == null ? theme.textTheme.titleMedium : theme.textTheme.titleMedium?.copyWith(fontFamily: systemFamily);
    final previewStyle = (theme.textTheme.headlineMedium ?? const TextStyle()).copyWith(
      fontFamily: previewFamily,
      fontSize: 32,
      height: 1.15,
    );
    const radius = BorderRadius.all(Radius.circular(10));
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(color: active ? theme.colorScheme.primary : Colors.transparent, width: 2),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TvFocusRing.around(
        shape: shape,
        child: Material(
          color: active ? theme.colorScheme.primaryContainer : Colors.transparent,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            shape: shape,
            autofocus: autofocus,
            onTap: () => context.ref.notifier(flowFontFamilyProvider).setFamily(name),
            title: Text(name ?? flowFontSystemLabel, style: nameStyle),
            subtitle: Text(flowFontPreview, style: previewStyle),
            trailing: active ? Icon(Icons.check_circle, color: theme.colorScheme.primary) : null,
          ),
        ),
      ),
    );
  }
}
