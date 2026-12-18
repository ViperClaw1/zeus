// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_stats_stations_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NetworkStatsStationsInnerCWProxy {
  NetworkStatsStationsInner stationId(String stationId);

  NetworkStatsStationsInner number(int number);

  NetworkStatsStationsInner name(String name);

  NetworkStatsStationsInner address(String? address);

  NetworkStatsStationsInner revenue(int revenue);

  NetworkStatsStationsInner energyWh(int energyWh);

  NetworkStatsStationsInner sessions(int sessions);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NetworkStatsStationsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NetworkStatsStationsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  NetworkStatsStationsInner call({
    String stationId,
    int number,
    String name,
    String? address,
    int revenue,
    int energyWh,
    int sessions,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNetworkStatsStationsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNetworkStatsStationsInner.copyWith.fieldName(...)`
class _$NetworkStatsStationsInnerCWProxyImpl
    implements _$NetworkStatsStationsInnerCWProxy {
  const _$NetworkStatsStationsInnerCWProxyImpl(this._value);

  final NetworkStatsStationsInner _value;

  @override
  NetworkStatsStationsInner stationId(String stationId) =>
      this(stationId: stationId);

  @override
  NetworkStatsStationsInner number(int number) => this(number: number);

  @override
  NetworkStatsStationsInner name(String name) => this(name: name);

  @override
  NetworkStatsStationsInner address(String? address) => this(address: address);

  @override
  NetworkStatsStationsInner revenue(int revenue) => this(revenue: revenue);

  @override
  NetworkStatsStationsInner energyWh(int energyWh) => this(energyWh: energyWh);

  @override
  NetworkStatsStationsInner sessions(int sessions) => this(sessions: sessions);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NetworkStatsStationsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NetworkStatsStationsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  NetworkStatsStationsInner call({
    Object? stationId = const $CopyWithPlaceholder(),
    Object? number = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? revenue = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
    Object? sessions = const $CopyWithPlaceholder(),
  }) {
    return NetworkStatsStationsInner(
      stationId: stationId == const $CopyWithPlaceholder()
          ? _value.stationId
          // ignore: cast_nullable_to_non_nullable
          : stationId as String,
      number: number == const $CopyWithPlaceholder()
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as int,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      address: address == const $CopyWithPlaceholder()
          ? _value.address
          // ignore: cast_nullable_to_non_nullable
          : address as String?,
      revenue: revenue == const $CopyWithPlaceholder()
          ? _value.revenue
          // ignore: cast_nullable_to_non_nullable
          : revenue as int,
      energyWh: energyWh == const $CopyWithPlaceholder()
          ? _value.energyWh
          // ignore: cast_nullable_to_non_nullable
          : energyWh as int,
      sessions: sessions == const $CopyWithPlaceholder()
          ? _value.sessions
          // ignore: cast_nullable_to_non_nullable
          : sessions as int,
    );
  }
}

extension $NetworkStatsStationsInnerCopyWith on NetworkStatsStationsInner {
  /// Returns a callable class that can be used as follows: `instanceOfNetworkStatsStationsInner.copyWith(...)` or like so:`instanceOfNetworkStatsStationsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NetworkStatsStationsInnerCWProxy get copyWith =>
      _$NetworkStatsStationsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NetworkStatsStationsInner _$NetworkStatsStationsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NetworkStatsStationsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'stationId',
      'number',
      'name',
      'address',
      'revenue',
      'energyWh',
      'sessions',
    ],
  );
  final val = NetworkStatsStationsInner(
    stationId: $checkedConvert('stationId', (v) => v as String),
    number: $checkedConvert('number', (v) => (v as num).toInt()),
    name: $checkedConvert('name', (v) => v as String),
    address: $checkedConvert('address', (v) => v as String?),
    revenue: $checkedConvert('revenue', (v) => (v as num).toInt()),
    energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
    sessions: $checkedConvert('sessions', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$NetworkStatsStationsInnerToJson(
  NetworkStatsStationsInner instance,
) => <String, dynamic>{
  'stationId': instance.stationId,
  'number': instance.number,
  'name': instance.name,
  'address': instance.address,
  'revenue': instance.revenue,
  'energyWh': instance.energyWh,
  'sessions': instance.sessions,
};
