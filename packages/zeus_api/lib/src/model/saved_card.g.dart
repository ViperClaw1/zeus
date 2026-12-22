// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_card.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SavedCardCWProxy {
  SavedCard id(String id);

  SavedCard brand(SavedCardBrandEnum brand);

  SavedCard last4(String last4);

  SavedCard bankName(String? bankName);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedCard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedCard(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedCard call({
    String id,
    SavedCardBrandEnum brand,
    String last4,
    String? bankName,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSavedCard.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSavedCard.copyWith.fieldName(...)`
class _$SavedCardCWProxyImpl implements _$SavedCardCWProxy {
  const _$SavedCardCWProxyImpl(this._value);

  final SavedCard _value;

  @override
  SavedCard id(String id) => this(id: id);

  @override
  SavedCard brand(SavedCardBrandEnum brand) => this(brand: brand);

  @override
  SavedCard last4(String last4) => this(last4: last4);

  @override
  SavedCard bankName(String? bankName) => this(bankName: bankName);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedCard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedCard(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedCard call({
    Object? id = const $CopyWithPlaceholder(),
    Object? brand = const $CopyWithPlaceholder(),
    Object? last4 = const $CopyWithPlaceholder(),
    Object? bankName = const $CopyWithPlaceholder(),
  }) {
    return SavedCard(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      brand: brand == const $CopyWithPlaceholder()
          ? _value.brand
          // ignore: cast_nullable_to_non_nullable
          : brand as SavedCardBrandEnum,
      last4: last4 == const $CopyWithPlaceholder()
          ? _value.last4
          // ignore: cast_nullable_to_non_nullable
          : last4 as String,
      bankName: bankName == const $CopyWithPlaceholder()
          ? _value.bankName
          // ignore: cast_nullable_to_non_nullable
          : bankName as String?,
    );
  }
}

extension $SavedCardCopyWith on SavedCard {
  /// Returns a callable class that can be used as follows: `instanceOfSavedCard.copyWith(...)` or like so:`instanceOfSavedCard.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SavedCardCWProxy get copyWith => _$SavedCardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedCard _$SavedCardFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SavedCard', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'brand', 'last4']);
      final val = SavedCard(
        id: $checkedConvert('id', (v) => v as String),
        brand: $checkedConvert(
          'brand',
          (v) => $enumDecode(_$SavedCardBrandEnumEnumMap, v),
        ),
        last4: $checkedConvert('last4', (v) => v as String),
        bankName: $checkedConvert('bankName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SavedCardToJson(SavedCard instance) => <String, dynamic>{
  'id': instance.id,
  'brand': _$SavedCardBrandEnumEnumMap[instance.brand]!,
  'last4': instance.last4,
  'bankName': ?instance.bankName,
};

const _$SavedCardBrandEnumEnumMap = {
  SavedCardBrandEnum.visa: 'visa',
  SavedCardBrandEnum.mastercard: 'mastercard',
  SavedCardBrandEnum.unionpay: 'unionpay',
  SavedCardBrandEnum.other: 'other',
};
