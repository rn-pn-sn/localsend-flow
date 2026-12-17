import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/flow/favorites/favorite_color.dart';
import 'package:localsend_app/flow/favorites/favorite_devices_grid.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';

void main() {
  testWidgets('a short favorite name still fills the color highlight', (tester) async {
    const favorite = FavoriteDevice(
      id: '1',
      fingerprint: 'fp',
      ip: '10.0.0.2',
      port: 53317,
      alias: 'A',
      color: 0xFF1976D2,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: FavoriteDevicesGrid(
              favorites: const [favorite],
              onTap: (_) {},
            ),
          ),
        ),
      ),
    );

    final highlight = find.byType(FavoriteColorHighlight);
    final tile = find.descendant(of: highlight, matching: find.byType(Material));
    expect(tester.getSize(highlight).width, 110);
    expect(tester.getSize(tile).width, tester.getSize(highlight).width);
    expect(tester.getTopRight(tile).dx, tester.getTopRight(highlight).dx);
  });
}
