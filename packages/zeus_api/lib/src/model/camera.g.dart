// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camera.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CameraCWProxy {
  Camera id(String id);

  Camera stationId(String stationId);

  Camera name(String name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Camera(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Camera(...).copyWith(id: 12, name: "My name")
  /// ````
  Camera call({String id, String stationId, String name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCamera.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCamera.copyWith.fieldName(...)`
class _$CameraCWProxyImpl implements _$CameraCWProxy {
  const _$CameraCWProxyImpl(this._value);

  final Camera _value;

  @override
  Camera id(String id) => this(id: id);

  @override
  Camera stationId(String stationId) => this(stationId: stationId);

  @override
  Camera name(String name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Camera(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Camera(...).copyWith(id: 12, name: "My name")
  /// ````
  Camera call({
    Object? id = const $CopyWithPlaceholder(),
    Object? stationId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return Camera(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      stationId: stationId == const $CopyWithPlaceholder()
          ? _value.stationId
          // ignore: cast_nullable_to_non_nullable
          : stationId as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $CameraCopyWith on Camera {
  /// Returns a callable class that can be used as follows: `instanceOfCamera.copyWith(...)` or like so:`instanceOfCamera.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CameraCWProxy get copyWith => _$CameraCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Camera _$CameraFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Camera', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'stationId', 'name']);
      final val = Camera(
        id: $checkedConvert('id', (v) => v as String),
        stationId: $checkedConvert('stationId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CameraToJson(Camera instance) => <String, dynamic>{
  'id': instance.id,
  'stationId': instance.stationId,
  'name': instance.name,
};
