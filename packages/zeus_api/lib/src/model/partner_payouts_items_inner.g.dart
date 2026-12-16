// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_payouts_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PartnerPayoutsItemsInnerCWProxy {
  PartnerPayoutsItemsInner id(String id);

  PartnerPayoutsItemsInner amount(int amount);

  PartnerPayoutsItemsInner reference(String reference);

  PartnerPayoutsItemsInner paidOn(DateTime paidOn);

  PartnerPayoutsItemsInner createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerPayoutsItemsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerPayoutsItemsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerPayoutsItemsInner call({
    String id,
    int amount,
    String reference,
    DateTime paidOn,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPartnerPayoutsItemsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPartnerPayoutsItemsInner.copyWith.fieldName(...)`
class _$PartnerPayoutsItemsInnerCWProxyImpl
    implements _$PartnerPayoutsItemsInnerCWProxy {
  const _$PartnerPayoutsItemsInnerCWProxyImpl(this._value);

  final PartnerPayoutsItemsInner _value;

  @override
  PartnerPayoutsItemsInner id(String id) => this(id: id);

  @override
  PartnerPayoutsItemsInner amount(int amount) => this(amount: amount);

  @override
  PartnerPayoutsItemsInner reference(String reference) =>
      this(reference: reference);

  @override
  PartnerPayoutsItemsInner paidOn(DateTime paidOn) => this(paidOn: paidOn);

  @override
  PartnerPayoutsItemsInner createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerPayoutsItemsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerPayoutsItemsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerPayoutsItemsInner call({
    Object? id = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? paidOn = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return PartnerPayoutsItemsInner(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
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
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $PartnerPayoutsItemsInnerCopyWith on PartnerPayoutsItemsInner {
  /// Returns a callable class that can be used as follows: `instanceOfPartnerPayoutsItemsInner.copyWith(...)` or like so:`instanceOfPartnerPayoutsItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PartnerPayoutsItemsInnerCWProxy get copyWith =>
      _$PartnerPayoutsItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PartnerPayoutsItemsInner _$PartnerPayoutsItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PartnerPayoutsItemsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'amount', 'reference', 'paidOn', 'createdAt'],
  );
  final val = PartnerPayoutsItemsInner(
    id: $checkedConvert('id', (v) => v as String),
    amount: $checkedConvert('amount', (v) => (v as num).toInt()),
    reference: $checkedConvert('reference', (v) => v as String),
    paidOn: $checkedConvert('paidOn', (v) => DateTime.parse(v as String)),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$PartnerPayoutsItemsInnerToJson(
  PartnerPayoutsItemsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'amount': instance.amount,
  'reference': instance.reference,
  'paidOn': instance.paidOn.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};
