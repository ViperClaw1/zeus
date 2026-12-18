// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_totals.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StatsTotalsCWProxy {
  StatsTotals revenue(int revenue);

  StatsTotals energyWh(int energyWh);

  StatsTotals sessions(int sessions);

  StatsTotals failedSessions(int failedSessions);

  StatsTotals chargeSeconds(int chargeSeconds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StatsTotals(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StatsTotals(...).copyWith(id: 12, name: "My name")
  /// ````
  StatsTotals call({
    int revenue,
    int energyWh,
    int sessions,
    int failedSessions,
    int chargeSeconds,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStatsTotals.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStatsTotals.copyWith.fieldName(...)`
class _$StatsTotalsCWProxyImpl implements _$StatsTotalsCWProxy {
  const _$StatsTotalsCWProxyImpl(this._value);

  final StatsTotals _value;

  @override
  StatsTotals revenue(int revenue) => this(revenue: revenue);

  @override
  StatsTotals energyWh(int energyWh) => this(energyWh: energyWh);

  @override
  StatsTotals sessions(int sessions) => this(sessions: sessions);

  @override
  StatsTotals failedSessions(int failedSessions) =>
      this(failedSessions: failedSessions);

  @override
  StatsTotals chargeSeconds(int chargeSeconds) =>
      this(chargeSeconds: chargeSeconds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StatsTotals(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StatsTotals(...).copyWith(id: 12, name: "My name")
  /// ````
  StatsTotals call({
    Object? revenue = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
    Object? sessions = const $CopyWithPlaceholder(),
    Object? failedSessions = const $CopyWithPlaceholder(),
    Object? chargeSeconds = const $CopyWithPlaceholder(),
  }) {
    return StatsTotals(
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
      failedSessions: failedSessions == const $CopyWithPlaceholder()
          ? _value.failedSessions
          // ignore: cast_nullable_to_non_nullable
          : failedSessions as int,
      chargeSeconds: chargeSeconds == const $CopyWithPlaceholder()
          ? _value.chargeSeconds
          // ignore: cast_nullable_to_non_nullable
          : chargeSeconds as int,
    );
  }
}

extension $StatsTotalsCopyWith on StatsTotals {
  /// Returns a callable class that can be used as follows: `instanceOfStatsTotals.copyWith(...)` or like so:`instanceOfStatsTotals.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StatsTotalsCWProxy get copyWith => _$StatsTotalsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatsTotals _$StatsTotalsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StatsTotals', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'revenue',
          'energyWh',
          'sessions',
          'failedSessions',
          'chargeSeconds',
        ],
      );
      final val = StatsTotals(
        revenue: $checkedConvert('revenue', (v) => (v as num).toInt()),
        energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
        sessions: $checkedConvert('sessions', (v) => (v as num).toInt()),
        failedSessions: $checkedConvert(
          'failedSessions',
          (v) => (v as num).toInt(),
        ),
        chargeSeconds: $checkedConvert(
          'chargeSeconds',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StatsTotalsToJson(StatsTotals instance) =>
    <String, dynamic>{
      'revenue': instance.revenue,
      'energyWh': instance.energyWh,
      'sessions': instance.sessions,
      'failedSessions': instance.failedSessions,
      'chargeSeconds': instance.chargeSeconds,
    };
