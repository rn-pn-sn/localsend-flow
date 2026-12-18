import 'package:dart_mappable/dart_mappable.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_isolates/model/device.dart';
import 'package:uuid/uuid.dart';

part 'favorite_device.mapper.dart';

const _uuid = Uuid();

@MappableClass()
class FavoriteDevice with FavoriteDeviceMappable {
  final String id;
  final String fingerprint;
  final String ip;
  final int port;
  final String alias;

  /// If true, the alias was set by the user.
  /// If false, the alias is derived from the original device alias and
  /// should be updated when the original device alias changes.
  final bool customAlias;

  // [FLOW] Tile icon. Null for favorites saved before this field existed.
  final DeviceType? deviceType;

  // [FLOW] Highlight color (ARGB). Null leaves nearby tiles and the receive screen uncolored.
  final int? color;

  // [FLOW] Named save targets. Empty for favorites saved before this field existed.
  final List<FavoriteFlow> flows;

  // [FLOW] Copy a short message from this device without a receive screen. Off when the key is absent. A link still asks.
  final bool autoAcceptMessages;

  const FavoriteDevice({
    required this.id,
    required this.fingerprint,
    required this.ip,
    required this.port,
    required this.alias,
    this.customAlias = false,
    this.deviceType,
    this.color,
    this.flows = const [],
    this.autoAcceptMessages = false,
  });

  factory FavoriteDevice.fromValues({
    required String fingerprint,
    required String ip,
    required int port,
    required String alias,
    DeviceType? deviceType,
    int? color,
    List<FavoriteFlow> flows = const [],
    bool autoAcceptMessages = false,
  }) {
    return FavoriteDevice(
      id: _uuid.v1(),
      fingerprint: fingerprint,
      ip: ip,
      port: port,
      alias: alias,
      customAlias: false,
      deviceType: deviceType,
      color: color,
      flows: flows,
      autoAcceptMessages: autoAcceptMessages,
    );
  }

  static const fromJson = FavoriteDeviceMapper.fromJson;
}
