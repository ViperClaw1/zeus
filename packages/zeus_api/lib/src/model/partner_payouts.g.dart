// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_payouts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PartnerPayoutsCWProxy {
  PartnerPayouts owed(int owed);

  PartnerPayouts items(List<PartnerPayoutsItemsInner> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerPayouts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerPayouts(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerPayouts call({int owed, List<PartnerPayoutsItemsInner> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPartnerPayouts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPartnerPayouts.copyWith.fieldName(...)`
class _$PartnerPayoutsCWProxyImpl implements _$PartnerPayoutsCWProxy {
  const _$PartnerPayoutsCWProxyImpl(this._value);

  final PartnerPayouts _value;

  @override
  PartnerPayouts owed(int owed) => this(owed: owed);

  @override
  PartnerPayouts items(List<PartnerPayoutsItemsInner> items) =>
      this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerPayouts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerPayouts(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerPayouts call({
    Object? owed = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return PartnerPayouts(
      owed: owed == const $CopyWithPlaceholder()
          ? _value.owed
          // ignore: cast_nullable_to_non_nullable
          : owed as int,
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<PartnerPayoutsItemsInner>,
    );
  }
}

extension $PartnerPayoutsCopyWith on PartnerPayouts {
  /// Returns a callable class that can be used as follows: `instanceOfPartnerPayouts.copyWith(...)` or like so:`instanceOfPartnerPayouts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PartnerPayoutsCWProxy get copyWith => _$PartnerPayoutsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PartnerPayouts _$PartnerPayoutsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PartnerPayouts', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['owed', 'items']);
      final val = PartnerPayouts(
        owed: $checkedConvert('owed', (v) => (v as num).toInt()),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) => PartnerPayoutsItemsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PartnerPayoutsToJson(PartnerPayouts instance) =>
    <String, dynamic>{
      'owed': instance.owed,
      'items': instance.items.map((e) => e.toJson()).toList(),
    };
