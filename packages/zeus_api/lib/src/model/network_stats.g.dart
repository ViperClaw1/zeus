// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_stats.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NetworkStatsCWProxy {
  NetworkStats from(DateTime from);

  NetworkStats to(DateTime to);

  NetworkStats totals(StatsTotals totals);

  NetworkStats previous(StatsTotals previous);

  NetworkStats series(List<StatsBucket> series);

  NetworkStats stations(List<NetworkStatsStationsInner> stations);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NetworkStats(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NetworkStats(...).copyWith(id: 12, name: "My name")
  /// ````
  NetworkStats call({
    DateTime from,
    DateTime to,
    StatsTotals totals,
    StatsTotals previous,
    List<StatsBucket> series,
    List<NetworkStatsStationsInner> stations,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNetworkStats.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNetworkStats.copyWith.fieldName(...)`
class _$NetworkStatsCWProxyImpl implements _$NetworkStatsCWProxy {
  const _$NetworkStatsCWProxyImpl(this._value);

  final NetworkStats _value;

  @override
  NetworkStats from(DateTime from) => this(from: from);

  @override
  NetworkStats to(DateTime to) => this(to: to);

  @override
  NetworkStats totals(StatsTotals totals) => this(totals: totals);

  @override
  NetworkStats previous(StatsTotals previous) => this(previous: previous);

  @override
  NetworkStats series(List<StatsBucket> series) => this(series: series);

  @override
  NetworkStats stations(List<NetworkStatsStationsInner> stations) =>
      this(stations: stations);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NetworkStats(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NetworkStats(...).copyWith(id: 12, name: "My name")
  /// ````
  NetworkStats call({
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? totals = const $CopyWithPlaceholder(),
    Object? previous = const $CopyWithPlaceholder(),
    Object? series = const $CopyWithPlaceholder(),
    Object? stations = const $CopyWithPlaceholder(),
  }) {
    return NetworkStats(
      from: from == const $CopyWithPlaceholder()
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime,
      to: to == const $CopyWithPlaceholder()
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as DateTime,
      totals: totals == const $CopyWithPlaceholder()
          ? _value.totals
          // ignore: cast_nullable_to_non_nullable
          : totals as StatsTotals,
      previous: previous == const $CopyWithPlaceholder()
          ? _value.previous
          // ignore: cast_nullable_to_non_nullable
          : previous as StatsTotals,
      series: series == const $CopyWithPlaceholder()
          ? _value.series
          // ignore: cast_nullable_to_non_nullable
          : series as List<StatsBucket>,
      stations: stations == const $CopyWithPlaceholder()
          ? _value.stations
          // ignore: cast_nullable_to_non_nullable
          : stations as List<NetworkStatsStationsInner>,
    );
  }
}

extension $NetworkStatsCopyWith on NetworkStats {
  /// Returns a callable class that can be used as follows: `instanceOfNetworkStats.copyWith(...)` or like so:`instanceOfNetworkStats.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NetworkStatsCWProxy get copyWith => _$NetworkStatsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NetworkStats _$NetworkStatsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NetworkStats', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'from',
          'to',
          'totals',
          'previous',
          'series',
          'stations',
        ],
      );
      final val = NetworkStats(
        from: $checkedConvert('from', (v) => DateTime.parse(v as String)),
        to: $checkedConvert('to', (v) => DateTime.parse(v as String)),
        totals: $checkedConvert(
          'totals',
          (v) => StatsTotals.fromJson(v as Map<String, dynamic>),
        ),
        previous: $checkedConvert(
          'previous',
          (v) => StatsTotals.fromJson(v as Map<String, dynamic>),
        ),
        series: $checkedConvert(
          'series',
          (v) => (v as List<dynamic>)
              .map((e) => StatsBucket.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        stations: $checkedConvert(
          'stations',
          (v) => (v as List<dynamic>)
              .map(
                (e) => NetworkStatsStationsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$NetworkStatsToJson(NetworkStats instance) =>
    <String, dynamic>{
      'from': instance.from.toIso8601String(),
      'to': instance.to.toIso8601String(),
      'totals': instance.totals.toJson(),
      'previous': instance.previous.toJson(),
      'series': instance.series.map((e) => e.toJson()).toList(),
      'stations': instance.stations.map((e) => e.toJson()).toList(),
    };
