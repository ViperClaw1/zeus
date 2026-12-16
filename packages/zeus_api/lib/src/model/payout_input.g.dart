// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PayoutInputCWProxy {
  PayoutInput amount(int amount);

  PayoutInput reference(String reference);

  PayoutInput paidOn(DateTime paidOn);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PayoutInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PayoutInput(...).copyWith(id: 12, name: "My name")
  /// ````
  PayoutInput call({int amount, String reference, DateTime paidOn});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPayoutInput.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPayoutInput.copyWith.fieldName(...)`
class _$PayoutInputCWProxyImpl implements _$PayoutInputCWProxy {
  const _$PayoutInputCWProxyImpl(this._value);

  final PayoutInput _value;

  @override
  PayoutInput amount(int amount) => this(amount: amount);

  @override
  PayoutInput reference(String reference) => this(reference: reference);

  @override
  PayoutInput paidOn(DateTime paidOn) => this(paidOn: paidOn);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PayoutInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PayoutInput(...).copyWith(id: 12, name: "My name")
  /// ````
  PayoutInput call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? paidOn = const $CopyWithPlaceholder(),
  }) {
    return PayoutInput(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
      paidOn: paidOn == const $CopyWithPlaceholder()
          ? _value.paidOn
          // ignore: cast_nullable_to_non_nullable
          : paidOn as DateTime,
    );
  }
}

extension $PayoutInputCopyWith on PayoutInput {
  /// Returns a callable class that can be used as follows: `instanceOfPayoutInput.copyWith(...)` or like so:`instanceOfPayoutInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PayoutInputCWProxy get copyWith => _$PayoutInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayoutInput _$PayoutInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PayoutInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount', 'reference', 'paidOn']);
      final val = PayoutInput(
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        reference: $checkedConvert('reference', (v) => v as String),
        paidOn: $checkedConvert('paidOn', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$PayoutInputToJson(PayoutInput instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'reference': instance.reference,
      'paidOn': instance.paidOn.toIso8601String(),
    };
