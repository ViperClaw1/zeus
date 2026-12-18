// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_stats_connectors_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StationStatsConnectorsInnerCWProxy {
  StationStatsConnectorsInner connectorId(String connectorId);

  StationStatsConnectorsInner ocppConnectorId(int ocppConnectorId);

  StationStatsConnectorsInner sessions(int sessions);

  StationStatsConnectorsInner energyWh(int energyWh);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationStatsConnectorsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationStatsConnectorsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  StationStatsConnectorsInner call({
    String connectorId,
    int ocppConnectorId,
    int sessions,
    int energyWh,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStationStatsConnectorsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStationStatsConnectorsInner.copyWith.fieldName(...)`
class _$StationStatsConnectorsInnerCWProxyImpl
    implements _$StationStatsConnectorsInnerCWProxy {
  const _$StationStatsConnectorsInnerCWProxyImpl(this._value);

  final StationStatsConnectorsInner _value;

  @override
  StationStatsConnectorsInner connectorId(String connectorId) =>
      this(connectorId: connectorId);

  @override
  StationStatsConnectorsInner ocppConnectorId(int ocppConnectorId) =>
      this(ocppConnectorId: ocppConnectorId);

  @override
  StationStatsConnectorsInner sessions(int sessions) =>
      this(sessions: sessions);

  @override
  StationStatsConnectorsInner energyWh(int energyWh) =>
      this(energyWh: energyWh);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationStatsConnectorsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationStatsConnectorsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  StationStatsConnectorsInner call({
    Object? connectorId = const $CopyWithPlaceholder(),
    Object? ocppConnectorId = const $CopyWithPlaceholder(),
    Object? sessions = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
  }) {
    return StationStatsConnectorsInner(
      connectorId: connectorId == const $CopyWithPlaceholder()
          ? _value.connectorId
          // ignore: cast_nullable_to_non_nullable
          : connectorId as String,
      ocppConnectorId: ocppConnectorId == const $CopyWithPlaceholder()
          ? _value.ocppConnectorId
          // ignore: cast_nullable_to_non_nullable
          : ocppConnectorId as int,
      sessions: sessions == const $CopyWithPlaceholder()
          ? _value.sessions
          // ignore: cast_nullable_to_non_nullable
          : sessions as int,
      energyWh: energyWh == const $CopyWithPlaceholder()
          ? _value.energyWh
          // ignore: cast_nullable_to_non_nullable
          : energyWh as int,
    );
  }
}

extension $StationStatsConnectorsInnerCopyWith on StationStatsConnectorsInner {
  /// Returns a callable class that can be used as follows: `instanceOfStationStatsConnectorsInner.copyWith(...)` or like so:`instanceOfStationStatsConnectorsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StationStatsConnectorsInnerCWProxy get copyWith =>
      _$StationStatsConnectorsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StationStatsConnectorsInner _$StationStatsConnectorsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StationStatsConnectorsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'connectorId',
      'ocppConnectorId',
      'sessions',
      'energyWh',
    ],
  );
  final val = StationStatsConnectorsInner(
    connectorId: $checkedConvert('connectorId', (v) => v as String),
    ocppConnectorId: $checkedConvert(
      'ocppConnectorId',
      (v) => (v as num).toInt(),
    ),
    sessions: $checkedConvert('sessions', (v) => (v as num).toInt()),
    energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$StationStatsConnectorsInnerToJson(
  StationStatsConnectorsInner instance,
) => <String, dynamic>{
  'connectorId': instance.connectorId,
  'ocppConnectorId': instance.ocppConnectorId,
  'sessions': instance.sessions,
  'energyWh': instance.energyWh,
};
