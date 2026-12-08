// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_session_request_limit_one_of1.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StartSessionRequestLimitOneOf1CWProxy {
  StartSessionRequestLimitOneOf1 energyWh(int energyWh);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StartSessionRequestLimitOneOf1(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StartSessionRequestLimitOneOf1(...).copyWith(id: 12, name: "My name")
  /// ````
  StartSessionRequestLimitOneOf1 call({int energyWh});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStartSessionRequestLimitOneOf1.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStartSessionRequestLimitOneOf1.copyWith.fieldName(...)`
class _$StartSessionRequestLimitOneOf1CWProxyImpl
    implements _$StartSessionRequestLimitOneOf1CWProxy {
  const _$StartSessionRequestLimitOneOf1CWProxyImpl(this._value);

  final StartSessionRequestLimitOneOf1 _value;

  @override
  StartSessionRequestLimitOneOf1 energyWh(int energyWh) =>
      this(energyWh: energyWh);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StartSessionRequestLimitOneOf1(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StartSessionRequestLimitOneOf1(...).copyWith(id: 12, name: "My name")
  /// ````
  StartSessionRequestLimitOneOf1 call({
    Object? energyWh = const $CopyWithPlaceholder(),
  }) {
    return StartSessionRequestLimitOneOf1(
      energyWh: energyWh == const $CopyWithPlaceholder()
          ? _value.energyWh
          // ignore: cast_nullable_to_non_nullable
          : energyWh as int,
    );
  }
}

extension $StartSessionRequestLimitOneOf1CopyWith
    on StartSessionRequestLimitOneOf1 {
  /// Returns a callable class that can be used as follows: `instanceOfStartSessionRequestLimitOneOf1.copyWith(...)` or like so:`instanceOfStartSessionRequestLimitOneOf1.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StartSessionRequestLimitOneOf1CWProxy get copyWith =>
      _$StartSessionRequestLimitOneOf1CWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartSessionRequestLimitOneOf1 _$StartSessionRequestLimitOneOf1FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StartSessionRequestLimitOneOf1', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['energyWh']);
  final val = StartSessionRequestLimitOneOf1(
    energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$StartSessionRequestLimitOneOf1ToJson(
  StartSessionRequestLimitOneOf1 instance,
) => <String, dynamic>{'energyWh': instance.energyWh};
