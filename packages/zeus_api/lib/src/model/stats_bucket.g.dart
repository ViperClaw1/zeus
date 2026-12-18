// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_bucket.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StatsBucketCWProxy {
  StatsBucket from(DateTime from);

  StatsBucket revenue(int revenue);

  StatsBucket energyWh(int energyWh);

  StatsBucket sessions(int sessions);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StatsBucket(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StatsBucket(...).copyWith(id: 12, name: "My name")
  /// ````
  StatsBucket call({DateTime from, int revenue, int energyWh, int sessions});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStatsBucket.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStatsBucket.copyWith.fieldName(...)`
class _$StatsBucketCWProxyImpl implements _$StatsBucketCWProxy {
  const _$StatsBucketCWProxyImpl(this._value);

  final StatsBucket _value;

  @override
  StatsBucket from(DateTime from) => this(from: from);

  @override
  StatsBucket revenue(int revenue) => this(revenue: revenue);

  @override
  StatsBucket energyWh(int energyWh) => this(energyWh: energyWh);

  @override
  StatsBucket sessions(int sessions) => this(sessions: sessions);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StatsBucket(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StatsBucket(...).copyWith(id: 12, name: "My name")
  /// ````
  StatsBucket call({
    Object? from = const $CopyWithPlaceholder(),
    Object? revenue = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
    Object? sessions = const $CopyWithPlaceholder(),
  }) {
    return StatsBucket(
      from: from == const $CopyWithPlaceholder()
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime,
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

extension $StatsBucketCopyWith on StatsBucket {
  /// Returns a callable class that can be used as follows: `instanceOfStatsBucket.copyWith(...)` or like so:`instanceOfStatsBucket.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StatsBucketCWProxy get copyWith => _$StatsBucketCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatsBucket _$StatsBucketFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StatsBucket', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['from', 'revenue', 'energyWh', 'sessions'],
      );
      final val = StatsBucket(
        from: $checkedConvert('from', (v) => DateTime.parse(v as String)),
        revenue: $checkedConvert('revenue', (v) => (v as num).toInt()),
        energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
        sessions: $checkedConvert('sessions', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$StatsBucketToJson(StatsBucket instance) =>
    <String, dynamic>{
      'from': instance.from.toIso8601String(),
      'revenue': instance.revenue,
      'energyWh': instance.energyWh,
      'sessions': instance.sessions,
    };
