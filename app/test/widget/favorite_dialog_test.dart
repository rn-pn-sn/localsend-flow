// [FLOW] Rewritten: the favorites dialog is a tile grid that edits on tap, not a send picker.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';
import 'package:localsend_app/provider/device_info_provider.dart';
import 'package:localsend_app/provider/http_provider.dart';
import 'package:localsend_app/provider/persistence_provider.dart';
import 'package:localsend_app/widget/dialogs/favorite_dialog.dart';
import 'package:localsend_app/widget/dialogs/favorite_edit_dialog.dart';
import 'package:localsend_isolates/model/device.dart';
import 'package:localsend_isolates/rust/api/http.dart';
import 'package:localsend_isolates/rust/api/model.dart' as rust;
import 'package:mockito/mockito.dart';
import 'package:refena_flutter/refena_flutter.dart';

import '../mocks.mocks.dart';

class _RecordingClient extends Mock implements RsHttpClient {
  bool registerCalled = false;

  @override
  Future<ResultWithPublicKeyRegisterResponseDto> register({
    required rust.ProtocolType protocol,
    required String ip,
    required int port,
    required rust.RegisterDto payload,
  }) async {
    registerCalled = true;
    throw StateError('register must not run from the favorites dialog');
  }
}

class _Http extends HttpClientCollection {
  _Http(this.client) : super(privateKey: '', certificate: '', discovery: client);

  final _RecordingClient client;

  @override
  RsHttpClient pinnedTo(String fingerprint) => client;
}

const _thisDevice = Device(
  signalingId: null,
  ip: '192.168.1.100',
  version: '2.0',
  port: 53317,
  alias: 'This device',
  https: false,
  fingerprint: 'TEST',
  deviceModel: null,
  deviceType: DeviceType.desktop,
  download: false,
  channels: [],
);

Future<void> _openFavorites(WidgetTester tester, List<FavoriteDevice> favorites, _RecordingClient client) async {
  final persistence = MockPersistenceService();
  when(persistence.getFavorites()).thenReturn(favorites);

  await tester.pumpWidget(
    RefenaScope(
      overrides: [
        persistenceProvider.overrideWithValue(persistence),
        deviceFullInfoProvider.overrideWithBuilder((ref) => _thisDevice),
        httpProvider.overrideWithBuilder((ref) => _Http(client)),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(context: context, builder: (_) => const FavoritesDialog()),
              child: const Text('Open favorites'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open favorites'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tapping a favorite opens the editor and does not contact the device', (tester) async {
    const favorite = FavoriteDevice(id: 'id', fingerprint: 'FAVORITE', ip: '192.168.1.2', port: 53317, alias: 'Favorite');
    final client = _RecordingClient();

    await _openFavorites(tester, const [favorite], client);
    await tester.tap(find.text('Favorite'));
    await tester.pumpAndSettle();

    expect(client.registerCalled, isFalse);
    expect(find.byType(FavoriteEditDialog), findsOneWidget);
    expect(find.byType(FavoritesDialog), findsOneWidget);
  });

  testWidgets('favorites are tiles with a type icon, name and IP, and no edit button', (tester) async {
    const phone = FavoriteDevice(
      id: 'phone',
      fingerprint: 'PHONE',
      ip: '10.0.0.2',
      port: 53317,
      alias: 'Phone',
      deviceType: DeviceType.mobile,
    );
    const savedBeforeType = FavoriteDevice(
      id: 'old',
      fingerprint: 'OLD',
      ip: '10.0.0.3',
      port: 53317,
      alias: 'Old laptop',
    );

    await _openFavorites(tester, const [phone, savedBeforeType], _RecordingClient());

    expect(find.byIcon(Icons.smartphone), findsOneWidget);
    expect(find.byIcon(Icons.devices), findsOneWidget);
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('10.0.0.2'), findsOneWidget);
    expect(find.text('Old laptop'), findsOneWidget);
    expect(find.text('10.0.0.3'), findsOneWidget);
    expect(find.byIcon(Icons.edit), findsNothing);
  });
}
