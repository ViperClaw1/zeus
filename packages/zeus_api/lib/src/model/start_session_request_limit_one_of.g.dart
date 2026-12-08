// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_session_request_limit_one_of.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StartSessionRequestLimitOneOfCWProxy {
  StartSessionRequestLimitOneOf amount(int amount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StartSessionRequestLimitOneOf(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StartSessionRequestLimitOneOf(...).copyWith(id: 12, name: "My name")
  /// ````
  StartSessionRequestLimitOneOf call({int amount});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStartSessionRequestLimitOneOf.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStartSessionRequestLimitOneOf.copyWith.fieldName(...)`
class _$StartSessionRequestLimitOneOfCWProxyImpl
    implements _$StartSessionRequestLimitOneOfCWProxy {
  const _$StartSessionRequestLimitOneOfCWProxyImpl(this._value);

  final StartSessionRequestLimitOneOf _value;

  @override
  StartSessionRequestLimitOneOf amount(int amount) => this(amount: amount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StartSessionRequestLimitOneOf(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StartSessionRequestLimitOneOf(...).copyWith(id: 12, name: "My name")
  /// ````
  StartSessionRequestLimitOneOf call({
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return StartSessionRequestLimitOneOf(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
    );
  }
}

extension $StartSessionRequestLimitOneOfCopyWith
    on StartSessionRequestLimitOneOf {
  /// Returns a callable class that can be used as follows: `instanceOfStartSessionRequestLimitOneOf.copyWith(...)` or like so:`instanceOfStartSessionRequestLimitOneOf.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StartSessionRequestLimitOneOfCWProxy get copyWith =>
      _$StartSessionRequestLimitOneOfCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartSessionRequestLimitOneOf _$StartSessionRequestLimitOneOfFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StartSessionRequestLimitOneOf', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['amount']);
  final val = StartSessionRequestLimitOneOf(
    amount: $checkedConvert('amount', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$StartSessionRequestLimitOneOfToJson(
  StartSessionRequestLimitOneOf instance,
) => <String, dynamic>{'amount': instance.amount};
