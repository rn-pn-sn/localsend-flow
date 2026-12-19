// [FLOW] Receive-tab exit and logo actions.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/flow/receive/flow_receive_exit_button.dart';
import 'package:localsend_app/flow/receive/flow_receive_logo.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:refena_flutter/refena_flutter.dart';

void main() {
  setUp(() {
    LocaleSettings.setLocaleSync(AppLocale.en);
  });

  test('logo starts a stopped server and restarts a running one', () {
    expect(flowReceiveLogoAction(serverRunning: false), FlowReceiveLogoAction.start);
    expect(flowReceiveLogoAction(serverRunning: true), FlowReceiveLogoAction.restart);
  });

  testWidgets('exit button uses the power icon and quits', (tester) async {
    var quit = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FlowReceiveExitButton(
            onExit: () async {
              quit++;
            },
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.power_settings_new), findsOneWidget);
    expect(find.byIcon(Icons.info), findsNothing);

    await tester.tap(find.byKey(const ValueKey('flow-exit-btn')));
    await tester.pump();

    expect(quit, 1);
  });

  testWidgets('tapping the receive logo runs the start or restart action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      RefenaScope(
        child: MaterialApp(
          home: Scaffold(
            body: FlowReceiveLogo(
              onActivate: () async {
                taps++;
              },
              child: const SizedBox(width: 80, height: 80),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('flow-receive-logo')));
    await tester.pump();

    expect(taps, 1);
  });
}
