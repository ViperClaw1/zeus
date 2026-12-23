// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_client.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SessionClientCWProxy {
  SessionClient id(String id);

  SessionClient phone(String phone);

  SessionClient name(String? name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SessionClient(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SessionClient(...).copyWith(id: 12, name: "My name")
  /// ````
  SessionClient call({String id, String phone, String? name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSessionClient.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSessionClient.copyWith.fieldName(...)`
class _$SessionClientCWProxyImpl implements _$SessionClientCWProxy {
  const _$SessionClientCWProxyImpl(this._value);

  final SessionClient _value;

  @override
  SessionClient id(String id) => this(id: id);

  @override
  SessionClient phone(String phone) => this(phone: phone);

  @override
  SessionClient name(String? name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SessionClient(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SessionClient(...).copyWith(id: 12, name: "My name")
  /// ````
  SessionClient call({
    Object? id = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return SessionClient(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
    );
  }
}

extension $SessionClientCopyWith on SessionClient {
  /// Returns a callable class that can be used as follows: `instanceOfSessionClient.copyWith(...)` or like so:`instanceOfSessionClient.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SessionClientCWProxy get copyWith => _$SessionClientCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionClient _$SessionClientFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SessionClient', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'phone', 'name']);
      final val = SessionClient(
        id: $checkedConvert('id', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SessionClientToJson(SessionClient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'phone': instance.phone,
      'name': instance.name,
    };
