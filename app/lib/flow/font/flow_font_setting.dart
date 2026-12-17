import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/flow/font/flow_font.dart';
import 'package:localsend_app/flow/font/flow_font_page.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:routerino/routerino.dart';

/// General settings row. Opens the system font list on desktop, Android, and iOS.
class FlowFontSetting extends StatelessWidget {
  const FlowFontSetting();

  @override
  Widget build(BuildContext context) {
    final family = context.ref.watch(flowFontFamilyProvider);
    final theme = Theme.of(context);
    final borderRadius = theme.inputDecorationTheme.borderRadius;
    final systemFamily = systemFontPreviewFamily(theme.textTheme.bodyMedium, family);
    final nameStyle = systemFamily == null ? theme.textTheme.titleMedium : theme.textTheme.titleMedium?.copyWith(fontFamily: systemFamily);
    final previewStyle = (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(fontFamily: family);
    final chosen = family != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          const Expanded(child: Text(flowFontLabel)),
          const SizedBox(width: 10),
          SizedBox(
            width: 150,
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: chosen ? theme.colorScheme.primaryContainer : theme.inputDecorationTheme.fillColor,
                shape: RoundedRectangleBorder(borderRadius: borderRadius),
                side: chosen ? BorderSide(color: theme.colorScheme.primary, width: 2) : null,
                foregroundColor: theme.colorScheme.onSurface,
              ),
              onPressed: () => context.push(() => const FlowFontPage()),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      family ?? flowFontSystemLabel,
                      style: nameStyle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      flowFontPreview,
                      style: previewStyle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
