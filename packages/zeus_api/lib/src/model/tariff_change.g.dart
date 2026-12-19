// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tariff_change.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TariffChangeCWProxy {
  TariffChange stationIds(Set<String> stationIds);

  TariffChange pricePerKwh(int pricePerKwh);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TariffChange(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TariffChange(...).copyWith(id: 12, name: "My name")
  /// ````
  TariffChange call({Set<String> stationIds, int pricePerKwh});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTariffChange.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTariffChange.copyWith.fieldName(...)`
class _$TariffChangeCWProxyImpl implements _$TariffChangeCWProxy {
  const _$TariffChangeCWProxyImpl(this._value);

  final TariffChange _value;

  @override
  TariffChange stationIds(Set<String> stationIds) =>
      this(stationIds: stationIds);

  @override
  TariffChange pricePerKwh(int pricePerKwh) => this(pricePerKwh: pricePerKwh);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TariffChange(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TariffChange(...).copyWith(id: 12, name: "My name")
  /// ````
  TariffChange call({
    Object? stationIds = const $CopyWithPlaceholder(),
    Object? pricePerKwh = const $CopyWithPlaceholder(),
  }) {
    return TariffChange(
      stationIds: stationIds == const $CopyWithPlaceholder()
          ? _value.stationIds
          // ignore: cast_nullable_to_non_nullable
          : stationIds as Set<String>,
      pricePerKwh: pricePerKwh == const $CopyWithPlaceholder()
          ? _value.pricePerKwh
          // ignore: cast_nullable_to_non_nullable
          : pricePerKwh as int,
    );
  }
}

extension $TariffChangeCopyWith on TariffChange {
  /// Returns a callable class that can be used as follows: `instanceOfTariffChange.copyWith(...)` or like so:`instanceOfTariffChange.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TariffChangeCWProxy get copyWith => _$TariffChangeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TariffChange _$TariffChangeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TariffChange', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['stationIds', 'pricePerKwh']);
      final val = TariffChange(
        stationIds: $checkedConvert(
          'stationIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
        ),
        pricePerKwh: $checkedConvert('pricePerKwh', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$TariffChangeToJson(TariffChange instance) =>
    <String, dynamic>{
      'stationIds': instance.stationIds.toList(),
      'pricePerKwh': instance.pricePerKwh,
    };
