// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opex_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OpexInputCWProxy {
  OpexInput item(String item);

  OpexInput amount(int amount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OpexInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OpexInput(...).copyWith(id: 12, name: "My name")
  /// ````
  OpexInput call({String item, int amount});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOpexInput.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOpexInput.copyWith.fieldName(...)`
class _$OpexInputCWProxyImpl implements _$OpexInputCWProxy {
  const _$OpexInputCWProxyImpl(this._value);

  final OpexInput _value;

  @override
  OpexInput item(String item) => this(item: item);

  @override
  OpexInput amount(int amount) => this(amount: amount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OpexInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OpexInput(...).copyWith(id: 12, name: "My name")
  /// ````
  OpexInput call({
    Object? item = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return OpexInput(
      item: item == const $CopyWithPlaceholder()
          ? _value.item
          // ignore: cast_nullable_to_non_nullable
          : item as String,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
    );
  }
}

extension $OpexInputCopyWith on OpexInput {
  /// Returns a callable class that can be used as follows: `instanceOfOpexInput.copyWith(...)` or like so:`instanceOfOpexInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OpexInputCWProxy get copyWith => _$OpexInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpexInput _$OpexInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OpexInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['item', 'amount']);
      final val = OpexInput(
        item: $checkedConvert('item', (v) => v as String),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$OpexInputToJson(OpexInput instance) => <String, dynamic>{
  'item': instance.item,
  'amount': instance.amount,
};
