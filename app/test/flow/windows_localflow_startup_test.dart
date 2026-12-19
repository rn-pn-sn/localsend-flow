// [FLOW] LocalFlow on Windows waits for an opaque frame before the window is sized and shown.
import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/flow/theme/windows_localflow_startup.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';

void main() {
  tearDown(resetWindowsLocalFlowStartup);

  test('defers placement only for LocalFlow on Windows', () {
    expect(shouldDeferWindowsLocalFlowPlacement(isWindows: true, colorMode: ColorMode.localflow), isTrue);
    expect(shouldDeferWindowsLocalFlowPlacement(isWindows: true, colorMode: ColorMode.localsend), isFalse);
    expect(shouldDeferWindowsLocalFlowPlacement(isWindows: true, colorMode: ColorMode.oled), isFalse);
    expect(shouldDeferWindowsLocalFlowPlacement(isWindows: false, colorMode: ColorMode.localflow), isFalse);
  });
}
