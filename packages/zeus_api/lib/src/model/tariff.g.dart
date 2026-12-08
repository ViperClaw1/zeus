// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tariff.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TariffCWProxy {
  Tariff pricePerKwh(int pricePerKwh);

  Tariff idleFeePerMinute(int? idleFeePerMinute);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Tariff(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Tariff(...).copyWith(id: 12, name: "My name")
  /// ````
  Tariff call({int pricePerKwh, int? idleFeePerMinute});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTariff.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTariff.copyWith.fieldName(...)`
class _$TariffCWProxyImpl implements _$TariffCWProxy {
  const _$TariffCWProxyImpl(this._value);

  final Tariff _value;

  @override
  Tariff pricePerKwh(int pricePerKwh) => this(pricePerKwh: pricePerKwh);

  @override
  Tariff idleFeePerMinute(int? idleFeePerMinute) =>
      this(idleFeePerMinute: idleFeePerMinute);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Tariff(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Tariff(...).copyWith(id: 12, name: "My name")
  /// ````
  Tariff call({
    Object? pricePerKwh = const $CopyWithPlaceholder(),
    Object? idleFeePerMinute = const $CopyWithPlaceholder(),
  }) {
    return Tariff(
      pricePerKwh: pricePerKwh == const $CopyWithPlaceholder()
          ? _value.pricePerKwh
          // ignore: cast_nullable_to_non_nullable
          : pricePerKwh as int,
      idleFeePerMinute: idleFeePerMinute == const $CopyWithPlaceholder()
          ? _value.idleFeePerMinute
          // ignore: cast_nullable_to_non_nullable
          : idleFeePerMinute as int?,
    );
  }
}

extension $TariffCopyWith on Tariff {
  /// Returns a callable class that can be used as follows: `instanceOfTariff.copyWith(...)` or like so:`instanceOfTariff.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TariffCWProxy get copyWith => _$TariffCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Tariff _$TariffFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Tariff', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['pricePerKwh']);
      final val = Tariff(
        pricePerKwh: $checkedConvert('pricePerKwh', (v) => (v as num).toInt()),
        idleFeePerMinute: $checkedConvert(
          'idleFeePerMinute',
          (v) => (v as num?)?.toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TariffToJson(Tariff instance) => <String, dynamic>{
  'pricePerKwh': instance.pricePerKwh,
  'idleFeePerMinute': ?instance.idleFeePerMinute,
};
