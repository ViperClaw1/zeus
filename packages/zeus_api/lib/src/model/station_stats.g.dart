// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_stats.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StationStatsCWProxy {
  StationStats from(DateTime from);

  StationStats to(DateTime to);

  StationStats totals(StatsTotals totals);

  StationStats previous(StatsTotals previous);

  StationStats series(List<StatsBucket> series);

  StationStats connectors(List<StationStatsConnectorsInner> connectors);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationStats(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationStats(...).copyWith(id: 12, name: "My name")
  /// ````
  StationStats call({
    DateTime from,
    DateTime to,
    StatsTotals totals,
    StatsTotals previous,
    List<StatsBucket> series,
    List<StationStatsConnectorsInner> connectors,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStationStats.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStationStats.copyWith.fieldName(...)`
class _$StationStatsCWProxyImpl implements _$StationStatsCWProxy {
  const _$StationStatsCWProxyImpl(this._value);

  final StationStats _value;

  @override
  StationStats from(DateTime from) => this(from: from);

  @override
  StationStats to(DateTime to) => this(to: to);

  @override
  StationStats totals(StatsTotals totals) => this(totals: totals);

  @override
  StationStats previous(StatsTotals previous) => this(previous: previous);

  @override
  StationStats series(List<StatsBucket> series) => this(series: series);

  @override
  StationStats connectors(List<StationStatsConnectorsInner> connectors) =>
      this(connectors: connectors);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationStats(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationStats(...).copyWith(id: 12, name: "My name")
  /// ````
  StationStats call({
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? totals = const $CopyWithPlaceholder(),
    Object? previous = const $CopyWithPlaceholder(),
    Object? series = const $CopyWithPlaceholder(),
    Object? connectors = const $CopyWithPlaceholder(),
  }) {
    return StationStats(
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
      connectors: connectors == const $CopyWithPlaceholder()
          ? _value.connectors
          // ignore: cast_nullable_to_non_nullable
          : connectors as List<StationStatsConnectorsInner>,
    );
  }
}

extension $StationStatsCopyWith on StationStats {
  /// Returns a callable class that can be used as follows: `instanceOfStationStats.copyWith(...)` or like so:`instanceOfStationStats.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StationStatsCWProxy get copyWith => _$StationStatsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StationStats _$StationStatsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StationStats', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'from',
          'to',
          'totals',
          'previous',
          'series',
          'connectors',
        ],
      );
      final val = StationStats(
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
        connectors: $checkedConvert(
          'connectors',
          (v) => (v as List<dynamic>)
              .map(
                (e) => StationStatsConnectorsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StationStatsToJson(StationStats instance) =>
    <String, dynamic>{
      'from': instance.from.toIso8601String(),
      'to': instance.to.toIso8601String(),
      'totals': instance.totals.toJson(),
      'previous': instance.previous.toJson(),
      'series': instance.series.map((e) => e.toJson()).toList(),
      'connectors': instance.connectors.map((e) => e.toJson()).toList(),
    };
