// [FLOW] Receive-tab exit and logo actions.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/flow_receive_exit_button.dart';
import 'package:localsend_app/flow/receive/flow_receive_logo.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/widget/rotating_widget.dart';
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

  testWidgets('restart spins faster until the success notice closes', (tester) async {
    await tester.pumpWidget(
      RefenaScope(
        child: MaterialApp(
          home: Scaffold(
            body: FlowReceiveLogo(
              spinning: true,
              restartOverride: () async => true,
              child: const SizedBox(width: 80, height: 80),
            ),
          ),
        ),
      ),
    );

    expect(tester.widget<RotatingWidget>(find.byType(RotatingWidget)).duration, flowReceiveLogoSpinDuration);

    await tester.tap(find.byKey(const ValueKey('flow-receive-logo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(flowLabelsEn.serverRestarted), findsOneWidget);
    expect(tester.widget<RotatingWidget>(find.byType(RotatingWidget)).duration, flowReceiveLogoRestartSpinDuration);
    expect(tester.widget<RotatingWidget>(find.byType(RotatingWidget)).spinning, isTrue);

    tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)).hideCurrentSnackBar();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(flowLabelsEn.serverRestarted), findsNothing);
    expect(tester.widget<RotatingWidget>(find.byType(RotatingWidget)).duration, flowReceiveLogoSpinDuration);

    await _disposeLogo(tester);
  });

  testWidgets('a failed restart shows the failure notice', (tester) async {
    await tester.pumpWidget(
      RefenaScope(
        child: MaterialApp(
          home: Scaffold(
            body: FlowReceiveLogo(
              spinning: true,
              restartOverride: () async => false,
              child: const SizedBox(width: 80, height: 80),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('flow-receive-logo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(flowLabelsEn.serverRestartFailed), findsOneWidget);
    expect(tester.widget<RotatingWidget>(find.byType(RotatingWidget)).duration, flowReceiveLogoRestartSpinDuration);

    await _disposeLogo(tester);
  });
}

Future<void> _disposeLogo(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 50));
}
