import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';
import 'package:localsend_app/model/persistence/quick_save_mode.dart';
import 'package:localsend_app/provider/persistence_provider.dart';
import 'package:localsend_app/widget/dialogs/favorite_edit_dialog.dart';
import 'package:mockito/mockito.dart';
import 'package:refena_flutter/refena_flutter.dart';

import '../mocks.mocks.dart';

Finder _field(String hint) {
  return find.byWidgetPredicate((widget) => widget is TextField && widget.decoration?.hintText == hint);
}

const _favorite = FavoriteDevice(
  id: 'device-id',
  fingerprint: 'fingerprint',
  ip: '192.168.1.2',
  port: 53317,
  alias: 'Nearby device',
);

void main() {
  late MockPersistenceService persistence;

  setUp(() {
    persistence = MockPersistenceService();
    when(persistence.getFavorites()).thenReturn([_favorite]);
    when(persistence.setFavorites(any)).thenAnswer((_) async {});
  });

  Future<void> openEditor(WidgetTester tester, {FavoriteDevice favorite = _favorite}) async {
    await tester.pumpWidget(
      RefenaScope(
        overrides: [persistenceProvider.overrideWithValue(persistence)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => FavoriteEditDialog(favorite: favorite),
              ),
              child: const Text('Edit favorite'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Edit favorite'));
    await tester.pumpAndSettle();
  }

  testWidgets('a flow needs a name, then saves with its icon', (tester) async {
    await openEditor(tester);

    final flows = flowLabels;
    await tester.ensureVisible(find.text(flows.add));
    await tester.tap(find.text(flows.add));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.general.confirm));
    await tester.pumpAndSettle();

    expect(find.text(flows.nameRequired), findsOneWidget);
    verifyNever(persistence.setFavorites(any));

    await tester.enterText(_field(flows.name), 'Photos');
    await tester.ensureVisible(find.byTooltip(flows.icon));
    await tester.tap(find.byTooltip(flows.icon));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.ac_unit));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.general.confirm));
    await tester.pumpAndSettle();

    final saved = verify(persistence.setFavorites(captureAny)).captured.single as List<FavoriteDevice>;
    final flow = saved.single.flows.single;
    expect(flow.name, 'Photos');
    expect(flow.directory, isNull);
    expect(flow.filter, isNull);
    expect(flow.action, isNull);
    expect(flow.passReceivedFile, isFalse);
    expect(flow.icon, Icons.ac_unit.codePoint);
    expect(find.byType(FavoriteEditDialog), findsNothing);
  });

  testWidgets('at most three flows, and one can be removed', (tester) async {
    await openEditor(tester);

    final flows = flowLabels;
    for (var i = 0; i < maxFavoriteFlows; i++) {
      await tester.ensureVisible(find.text(flows.add));
      await tester.tap(find.text(flows.add));
      await tester.pumpAndSettle();
    }

    expect(find.text(flows.add), findsNothing);
    expect(find.byTooltip(flows.remove), findsNWidgets(3));
    expect(find.byIcon(Icons.arrow_upward), findsNothing);
    expect(find.byIcon(Icons.arrow_downward), findsNothing);

    await tester.ensureVisible(find.byTooltip(flows.remove).first);
    await tester.tap(find.byTooltip(flows.remove).first);
    await tester.pumpAndSettle();

    expect(find.byTooltip(flows.remove), findsNWidgets(2));
    expect(find.text(flows.add), findsOneWidget);
    expect(tester.widget<Icon>(find.byIcon(Icons.delete_outline).first).color, Colors.red);
  });

  testWidgets('a filter stays inactive until quick save is on', (tester) async {
    await openEditor(tester);

    final flows = flowLabels;
    await tester.ensureVisible(find.text(flows.add));
    await tester.tap(find.text(flows.add));
    await tester.pumpAndSettle();

    final filter = tester.widget<TextField>(_field(flows.filter));
    expect(filter.enabled, isFalse);
    final hint = tester.widget<Text>(find.text(flows.quickSaveHint));
    expect(hint.style?.color, Colors.orange);
  });

  testWidgets('the same filter cannot be saved on two flows', (tester) async {
    when(persistence.getQuickSave()).thenReturn(QuickSaveMode.on);
    await openEditor(tester);

    final flows = flowLabels;
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text(flows.add));
      await tester.tap(find.text(flows.add));
      await tester.pumpAndSettle();
    }

    final names = _field(flows.name);
    final filters = _field(flows.filter);
    await tester.enterText(names.at(0), 'Photos');
    await tester.enterText(names.at(1), 'Docs');
    await tester.enterText(filters.at(0), 'photo.jpg');
    await tester.enterText(filters.at(1), 'photo.jpg');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(t.general.confirm));
    await tester.tap(find.text(t.general.confirm));
    await tester.pumpAndSettle();

    expect(find.text(flows.filterDuplicate), findsWidgets);
    verifyNever(persistence.setFavorites(any));
  });

  testWidgets('passing the received file stays inactive until an action is set', (tester) async {
    await openEditor(tester);

    final flows = flowLabels;
    await tester.ensureVisible(find.text(flows.add));
    await tester.tap(find.text(flows.add));
    await tester.pumpAndSettle();

    final tile = find.widgetWithText(SwitchListTile, flows.passReceivedFile);
    await tester.ensureVisible(tile);
    final pass = tester.widget<SwitchListTile>(tile);
    expect(pass.onChanged, isNull);
    expect(pass.value, isFalse);
  });

  testWidgets('a flow with an action can pass the received file', (tester) async {
    const device = FavoriteDevice(
      id: 'device-id',
      fingerprint: 'fingerprint',
      ip: '192.168.1.2',
      port: 53317,
      alias: 'Nearby device',
      flows: [FavoriteFlow(name: 'Photos', action: r'C:\app.exe')],
    );
    when(persistence.getFavorites()).thenReturn([device]);
    await openEditor(tester, favorite: device);

    final flows = flowLabels;
    final tile = find.widgetWithText(SwitchListTile, flows.passReceivedFile);
    await tester.ensureVisible(tile);
    expect(tester.widget<SwitchListTile>(tile).onChanged, isNotNull);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(t.general.confirm));
    await tester.tap(find.text(t.general.confirm));
    await tester.pumpAndSettle();

    final saved = verify(persistence.setFavorites(captureAny)).captured.single as List<FavoriteDevice>;
    final flow = saved.single.flows.single;
    expect(flow.action, r'C:\app.exe');
    expect(flow.passReceivedFile, isTrue);
  });
}
