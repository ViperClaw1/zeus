// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_session_request_limit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StartSessionRequestLimitCWProxy {
  StartSessionRequestLimit amount(int amount);

  StartSessionRequestLimit energyWh(int energyWh);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StartSessionRequestLimit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StartSessionRequestLimit(...).copyWith(id: 12, name: "My name")
  /// ````
  StartSessionRequestLimit call({int amount, int energyWh});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStartSessionRequestLimit.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStartSessionRequestLimit.copyWith.fieldName(...)`
class _$StartSessionRequestLimitCWProxyImpl
    implements _$StartSessionRequestLimitCWProxy {
  const _$StartSessionRequestLimitCWProxyImpl(this._value);

  final StartSessionRequestLimit _value;

  @override
  StartSessionRequestLimit amount(int amount) => this(amount: amount);

  @override
  StartSessionRequestLimit energyWh(int energyWh) => this(energyWh: energyWh);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StartSessionRequestLimit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StartSessionRequestLimit(...).copyWith(id: 12, name: "My name")
  /// ````
  StartSessionRequestLimit call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
  }) {
    return StartSessionRequestLimit(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      energyWh: energyWh == const $CopyWithPlaceholder()
          ? _value.energyWh
          // ignore: cast_nullable_to_non_nullable
          : energyWh as int,
    );
  }
}

extension $StartSessionRequestLimitCopyWith on StartSessionRequestLimit {
  /// Returns a callable class that can be used as follows: `instanceOfStartSessionRequestLimit.copyWith(...)` or like so:`instanceOfStartSessionRequestLimit.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StartSessionRequestLimitCWProxy get copyWith =>
      _$StartSessionRequestLimitCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartSessionRequestLimit _$StartSessionRequestLimitFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StartSessionRequestLimit', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['amount', 'energyWh']);
  final val = StartSessionRequestLimit(
    amount: $checkedConvert('amount', (v) => (v as num).toInt()),
    energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$StartSessionRequestLimitToJson(
  StartSessionRequestLimit instance,
) => <String, dynamic>{
  'amount': instance.amount,
  'energyWh': instance.energyWh,
};
