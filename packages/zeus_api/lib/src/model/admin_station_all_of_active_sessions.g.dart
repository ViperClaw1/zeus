// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_station_all_of_active_sessions.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminStationAllOfActiveSessionsCWProxy {
  AdminStationAllOfActiveSessions id(String id);

  AdminStationAllOfActiveSessions connectorId(String connectorId);

  AdminStationAllOfActiveSessions startedAt(DateTime startedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminStationAllOfActiveSessions(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminStationAllOfActiveSessions(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminStationAllOfActiveSessions call({
    String id,
    String connectorId,
    DateTime startedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminStationAllOfActiveSessions.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminStationAllOfActiveSessions.copyWith.fieldName(...)`
class _$AdminStationAllOfActiveSessionsCWProxyImpl
    implements _$AdminStationAllOfActiveSessionsCWProxy {
  const _$AdminStationAllOfActiveSessionsCWProxyImpl(this._value);

  final AdminStationAllOfActiveSessions _value;

  @override
  AdminStationAllOfActiveSessions id(String id) => this(id: id);

  @override
  AdminStationAllOfActiveSessions connectorId(String connectorId) =>
      this(connectorId: connectorId);

  @override
  AdminStationAllOfActiveSessions startedAt(DateTime startedAt) =>
      this(startedAt: startedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminStationAllOfActiveSessions(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminStationAllOfActiveSessions(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminStationAllOfActiveSessions call({
    Object? id = const $CopyWithPlaceholder(),
    Object? connectorId = const $CopyWithPlaceholder(),
    Object? startedAt = const $CopyWithPlaceholder(),
  }) {
    return AdminStationAllOfActiveSessions(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      connectorId: connectorId == const $CopyWithPlaceholder()
          ? _value.connectorId
          // ignore: cast_nullable_to_non_nullable
          : connectorId as String,
      startedAt: startedAt == const $CopyWithPlaceholder()
          ? _value.startedAt
          // ignore: cast_nullable_to_non_nullable
          : startedAt as DateTime,
    );
  }
}

extension $AdminStationAllOfActiveSessionsCopyWith
    on AdminStationAllOfActiveSessions {
  /// Returns a callable class that can be used as follows: `instanceOfAdminStationAllOfActiveSessions.copyWith(...)` or like so:`instanceOfAdminStationAllOfActiveSessions.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminStationAllOfActiveSessionsCWProxy get copyWith =>
      _$AdminStationAllOfActiveSessionsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminStationAllOfActiveSessions _$AdminStationAllOfActiveSessionsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminStationAllOfActiveSessions', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'connectorId', 'startedAt']);
  final val = AdminStationAllOfActiveSessions(
    id: $checkedConvert('id', (v) => v as String),
    connectorId: $checkedConvert('connectorId', (v) => v as String),
    startedAt: $checkedConvert('startedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$AdminStationAllOfActiveSessionsToJson(
  AdminStationAllOfActiveSessions instance,
) => <String, dynamic>{
  'id': instance.id,
  'connectorId': instance.connectorId,
  'startedAt': instance.startedAt.toIso8601String(),
};
