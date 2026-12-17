// [FLOW] LocalFlow is near-black with a #800000 accent. LocalSend and OLED stay teal.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/flow/theme/local_flow_background.dart';
import 'package:localsend_app/flow/theme/local_flow_dialog_blur.dart';
import 'package:localsend_app/flow/theme/local_flow_theme.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';

void main() {
  test('LocalSend keeps the teal scheme', () {
    final theme = getTheme(ColorMode.localsend, Colors.red, Brightness.light, null, isTv: false);
    final teal = ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.light);
    expect(theme.colorScheme.primary, teal.primary);
    expect(theme.scaffoldBackgroundColor, isNot(Colors.transparent));
  });

  test('LocalFlow is near-black, neutral, and accented only by #800000', () {
    for (final brightness in Brightness.values) {
      final theme = getTheme(ColorMode.localflow, Colors.teal, brightness, null, isTv: false);
      final scheme = theme.colorScheme;

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, Colors.transparent);
      expect(localFlowPaintsGrid(theme), isTrue);
      expect(scheme.primary, localFlowAccent);
      expect(scheme.onPrimary, Colors.white);
      expect(scheme.inversePrimary, localFlowAccent);
      expect(scheme.surface, localFlowBackground);
      expect(scheme.surfaceDim, localFlowBackground);
      expect(scheme.surfaceContainerLowest, localFlowBackground);
      expect(scheme.surfaceTint, Colors.transparent);
      expect(scheme.warning, scheme.onSurface);
      expect(_level(localFlowBackground), inInclusiveRange(12, 24));

      final surfaces = [
        scheme.surfaceContainerLow,
        scheme.surfaceContainer,
        scheme.surfaceContainerHigh,
        scheme.surfaceContainerHighest,
        scheme.secondaryContainer,
        scheme.primaryContainer,
      ];
      for (final color in surfaces) {
        expect(_level(color) - _level(scheme.surface), inInclusiveRange(1, 40), reason: '$color is too far from the background');
      }

      for (final color in [
        scheme.primaryContainer,
        scheme.secondary,
        scheme.secondaryContainer,
        scheme.tertiary,
        scheme.tertiaryContainer,
        scheme.error,
        scheme.errorContainer,
        scheme.onError,
        scheme.surfaceContainer,
        scheme.outline,
      ]) {
        expect(_channelSpread(color), lessThan(4), reason: '$color should be neutral');
      }
    }
  });

  test('OLED without a system palette stays on the LocalSend teal', () {
    final theme = getTheme(ColorMode.oled, Colors.teal, Brightness.dark, null, isTv: false);
    final teal = ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark);
    expect(theme.colorScheme.primary, teal.primary);
    expect(theme.colorScheme.surface, Colors.black);
  });

  test('menu divider is teal on light LocalSend and grey on LocalFlow', () {
    final localsend = getTheme(ColorMode.localsend, Colors.teal, Brightness.light, null, isTv: false);
    final localflow = getTheme(ColorMode.localflow, Colors.teal, Brightness.light, null, isTv: false);

    expect(popupMenuDividerColor(localsend), Colors.teal.shade100);
    expect(popupMenuDividerColor(localflow), Colors.grey.shade700);
  });

  testWidgets('LocalFlow paints the grid and blurs it behind a dialog', (tester) async {
    localFlowDialogDepth.value = 0;
    addTearDown(() => localFlowDialogDepth.value = 0);
    await tester.pumpWidget(
      MaterialApp(
        theme: getTheme(ColorMode.localflow, Colors.teal, Brightness.dark, null, isTv: false),
        navigatorObservers: [LocalFlowDialogBlur()],
        home: LocalFlowPageBackground(
          child: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () {
                  unawaited(
                    showDialog<void>(
                      context: context,
                      builder: (_) => const AlertDialog(title: Text('Hi')),
                    ),
                  );
                },
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    );

    expect(find.byKey(localFlowGridKey), findsOneWidget);
    expect(_dialogBlurEnabled(tester), isFalse);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Hi'), findsOneWidget);
    expect(_dialogBlurEnabled(tester), isTrue);
  });

  testWidgets('teal theme has no LocalFlow grid or dialog blur', (tester) async {
    localFlowDialogDepth.value = 0;
    addTearDown(() => localFlowDialogDepth.value = 0);
    await tester.pumpWidget(
      MaterialApp(
        theme: getTheme(ColorMode.localsend, Colors.teal, Brightness.light, null, isTv: false),
        navigatorObservers: [LocalFlowDialogBlur()],
        home: LocalFlowPageBackground(
          child: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () {
                  unawaited(
                    showDialog<void>(
                      context: context,
                      builder: (_) => const AlertDialog(title: Text('Hi')),
                    ),
                  );
                },
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    );

    expect(find.byKey(localFlowGridKey), findsNothing);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(_dialogBlurEnabled(tester), isFalse);
  });

  testWidgets('opening a dialog keeps the current home tab', (tester) async {
    localFlowDialogDepth.value = 0;
    addTearDown(() => localFlowDialogDepth.value = 0);
    final controller = PageController(initialPage: 2);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: getTheme(ColorMode.localflow, Colors.teal, Brightness.dark, null, isTv: false),
        navigatorObservers: [LocalFlowDialogBlur()],
        home: LocalFlowPageBackground(
          child: PageView(
            controller: controller,
            children: [
              const Text('receive'),
              const Text('send'),
              Builder(
                builder: (context) {
                  return TextButton(
                    onPressed: () {
                      unawaited(
                        showDialog<void>(
                          context: context,
                          builder: (_) => const AlertDialog(title: Text('Hi')),
                        ),
                      );
                    },
                    child: const Text('settings'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('settings'), findsOneWidget);

    await tester.tap(find.text('settings'));
    await tester.pumpAndSettle();

    expect(find.text('Hi'), findsOneWidget);
    expect(find.text('settings'), findsOneWidget);
    expect(controller.page, 2);
  });

  testWidgets('leaving LocalFlow and coming back keeps the current home tab', (tester) async {
    await tester.pumpWidget(const _TabHost());

    expect(find.text('settings'), findsOneWidget);

    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();
    expect(find.text('settings'), findsOneWidget);
    expect(tester.state<_TabHostState>(find.byType(_TabHost)).controller.page, 2);

    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();
    expect(find.text('settings'), findsOneWidget);
    expect(tester.state<_TabHostState>(find.byType(_TabHost)).controller.page, 2);
  });
}

bool _dialogBlurEnabled(WidgetTester tester) {
  return tester.widget<ImageFiltered>(find.byType(ImageFiltered)).enabled;
}

class _TabHost extends StatefulWidget {
  const _TabHost();

  @override
  State<_TabHost> createState() => _TabHostState();
}

class _TabHostState extends State<_TabHost> {
  ColorMode mode = ColorMode.localflow;
  final controller = PageController(initialPage: 2);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: getTheme(mode, Colors.teal, Brightness.dark, null, isTv: false),
      home: LocalFlowPageBackground(
        child: Column(
          children: [
            TextButton(
              onPressed: () {
                setState(() {
                  mode = mode == ColorMode.localflow ? ColorMode.localsend : ColorMode.localflow;
                });
              },
              child: const Text('toggle'),
            ),
            Expanded(
              child: PageView(
                controller: controller,
                children: const [
                  Text('receive'),
                  Text('send'),
                  Text('settings'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

int _level(Color color) => (color.r * 255).round();

int _channelSpread(Color color) {
  final channels = [_level(color), (color.g * 255).round(), (color.b * 255).round()];
  channels.sort();
  return channels.last - channels.first;
}
