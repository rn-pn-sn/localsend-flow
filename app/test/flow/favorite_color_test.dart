import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/favorite_color.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';
import 'package:test/test.dart';

void main() {
  test('a favorite saved before color still loads with no color', () {
    final device = FavoriteDevice.fromJson(<String, dynamic>{
      'id': '1',
      'fingerprint': 'fp',
      'ip': '1.2.3.4',
      'port': 1,
      'alias': 'A',
    });

    expect(device.color, isNull);
    expect(FavoriteDevice.fromJson(device.toJson()).color, isNull);
  });

  test('a favorite color survives toJson and fromJson and can be cleared', () {
    const color = 0xFF1976D2;
    final device = FavoriteDevice(
      id: '1',
      fingerprint: 'fp',
      ip: '1.2.3.4',
      port: 1,
      alias: 'A',
      color: color,
    );

    expect(FavoriteDevice.fromJson(device.toJson()).color, color);
    expect(device.copyWith(color: null).color, isNull);
  });

  test('highlight uses the favorite color, otherwise the announced color, otherwise none', () {
    const announced = 0xFF1976D2;
    const favorite = 0xFFD32F2F;

    expect(deviceHighlightColor(announced: null, favorite: null), isNull);
    expect(deviceHighlightColor(announced: announced, favorite: null), announced);
    expect(deviceHighlightColor(announced: announced, favorite: favorite), favorite);
    expect(deviceHighlightColor(announced: null, favorite: favorite), favorite);
  });

  test('text on a device color stays readable', () {
    expect(deviceHighlightOnColor(0xFF1976D2), Colors.white);
    expect(deviceHighlightOnColor(0xFFFBC02D), Colors.black);
  });
}
