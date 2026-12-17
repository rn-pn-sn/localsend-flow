// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'favorite_flow.dart';

class FavoriteFlowMapper extends ClassMapperBase<FavoriteFlow> {
  FavoriteFlowMapper._();

  static FavoriteFlowMapper? _instance;
  static FavoriteFlowMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = FavoriteFlowMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'FavoriteFlow';

  static String _$name(FavoriteFlow v) => v.name;
  static const Field<FavoriteFlow, String> _f$name = Field('name', _$name);
  static String? _$directory(FavoriteFlow v) => v.directory;
  static const Field<FavoriteFlow, String> _f$directory = Field(
    'directory',
    _$directory,
    opt: true,
  );
  static int? _$icon(FavoriteFlow v) => v.icon;
  static const Field<FavoriteFlow, int> _f$icon = Field(
    'icon',
    _$icon,
    opt: true,
  );
  static String? _$filter(FavoriteFlow v) => v.filter;
  static const Field<FavoriteFlow, String> _f$filter = Field(
    'filter',
    _$filter,
    opt: true,
  );
  static String? _$action(FavoriteFlow v) => v.action;
  static const Field<FavoriteFlow, String> _f$action = Field(
    'action',
    _$action,
    opt: true,
  );
  static bool _$passReceivedFile(FavoriteFlow v) => v.passReceivedFile;
  static const Field<FavoriteFlow, bool> _f$passReceivedFile = Field(
    'passReceivedFile',
    _$passReceivedFile,
    opt: true,
    def: false,
  );
  static bool _$rejectDuplicates(FavoriteFlow v) => v.rejectDuplicates;
  static const Field<FavoriteFlow, bool> _f$rejectDuplicates = Field(
    'rejectDuplicates',
    _$rejectDuplicates,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<FavoriteFlow> fields = const {
    #name: _f$name,
    #directory: _f$directory,
    #icon: _f$icon,
    #filter: _f$filter,
    #action: _f$action,
    #passReceivedFile: _f$passReceivedFile,
    #rejectDuplicates: _f$rejectDuplicates,
  };

  static FavoriteFlow _instantiate(DecodingData data) {
    return FavoriteFlow(
      name: data.dec(_f$name),
      directory: data.dec(_f$directory),
      icon: data.dec(_f$icon),
      filter: data.dec(_f$filter),
      action: data.dec(_f$action),
      passReceivedFile: data.dec(_f$passReceivedFile),
      rejectDuplicates: data.dec(_f$rejectDuplicates),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static FavoriteFlow fromJson(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<FavoriteFlow>(map);
  }

  static FavoriteFlow deserialize(String json) {
    return ensureInitialized().decodeJson<FavoriteFlow>(json);
  }
}

mixin FavoriteFlowMappable {
  String serialize() {
    return FavoriteFlowMapper.ensureInitialized().encodeJson<FavoriteFlow>(
      this as FavoriteFlow,
    );
  }

  Map<String, dynamic> toJson() {
    return FavoriteFlowMapper.ensureInitialized().encodeMap<FavoriteFlow>(
      this as FavoriteFlow,
    );
  }

  FavoriteFlowCopyWith<FavoriteFlow, FavoriteFlow, FavoriteFlow> get copyWith =>
      _FavoriteFlowCopyWithImpl<FavoriteFlow, FavoriteFlow>(
        this as FavoriteFlow,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return FavoriteFlowMapper.ensureInitialized().stringifyValue(
      this as FavoriteFlow,
    );
  }

  @override
  bool operator ==(Object other) {
    return FavoriteFlowMapper.ensureInitialized().equalsValue(
      this as FavoriteFlow,
      other,
    );
  }

  @override
  int get hashCode {
    return FavoriteFlowMapper.ensureInitialized().hashValue(
      this as FavoriteFlow,
    );
  }
}

extension FavoriteFlowValueCopy<$R, $Out>
    on ObjectCopyWith<$R, FavoriteFlow, $Out> {
  FavoriteFlowCopyWith<$R, FavoriteFlow, $Out> get $asFavoriteFlow =>
      $base.as((v, t, t2) => _FavoriteFlowCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class FavoriteFlowCopyWith<$R, $In extends FavoriteFlow, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? name,
    String? directory,
    int? icon,
    String? filter,
    String? action,
    bool? passReceivedFile,
    bool? rejectDuplicates,
  });
  FavoriteFlowCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _FavoriteFlowCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, FavoriteFlow, $Out>
    implements FavoriteFlowCopyWith<$R, FavoriteFlow, $Out> {
  _FavoriteFlowCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<FavoriteFlow> $mapper =
      FavoriteFlowMapper.ensureInitialized();
  @override
  $R call({
    String? name,
    Object? directory = $none,
    Object? icon = $none,
    Object? filter = $none,
    Object? action = $none,
    bool? passReceivedFile,
    bool? rejectDuplicates,
  }) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (directory != $none) #directory: directory,
      if (icon != $none) #icon: icon,
      if (filter != $none) #filter: filter,
      if (action != $none) #action: action,
      if (passReceivedFile != null) #passReceivedFile: passReceivedFile,
      if (rejectDuplicates != null) #rejectDuplicates: rejectDuplicates,
    }),
  );
  @override
  FavoriteFlow $make(CopyWithData data) => FavoriteFlow(
    name: data.get(#name, or: $value.name),
    directory: data.get(#directory, or: $value.directory),
    icon: data.get(#icon, or: $value.icon),
    filter: data.get(#filter, or: $value.filter),
    action: data.get(#action, or: $value.action),
    passReceivedFile: data.get(#passReceivedFile, or: $value.passReceivedFile),
    rejectDuplicates: data.get(#rejectDuplicates, or: $value.rejectDuplicates),
  );

  @override
  FavoriteFlowCopyWith<$R2, FavoriteFlow, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _FavoriteFlowCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

