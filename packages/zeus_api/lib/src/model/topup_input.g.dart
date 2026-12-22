// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'topup_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TopupInputCWProxy {
  TopupInput amount(int amount);

  TopupInput savedCardId(String? savedCardId);

  TopupInput saveCard(bool? saveCard);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TopupInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TopupInput(...).copyWith(id: 12, name: "My name")
  /// ````
  TopupInput call({int amount, String? savedCardId, bool? saveCard});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTopupInput.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTopupInput.copyWith.fieldName(...)`
class _$TopupInputCWProxyImpl implements _$TopupInputCWProxy {
  const _$TopupInputCWProxyImpl(this._value);

  final TopupInput _value;

  @override
  TopupInput amount(int amount) => this(amount: amount);

  @override
  TopupInput savedCardId(String? savedCardId) => this(savedCardId: savedCardId);

  @override
  TopupInput saveCard(bool? saveCard) => this(saveCard: saveCard);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TopupInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TopupInput(...).copyWith(id: 12, name: "My name")
  /// ````
  TopupInput call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? savedCardId = const $CopyWithPlaceholder(),
    Object? saveCard = const $CopyWithPlaceholder(),
  }) {
    return TopupInput(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      savedCardId: savedCardId == const $CopyWithPlaceholder()
          ? _value.savedCardId
          // ignore: cast_nullable_to_non_nullable
          : savedCardId as String?,
      saveCard: saveCard == const $CopyWithPlaceholder()
          ? _value.saveCard
          // ignore: cast_nullable_to_non_nullable
          : saveCard as bool?,
    );
  }
}

extension $TopupInputCopyWith on TopupInput {
  /// Returns a callable class that can be used as follows: `instanceOfTopupInput.copyWith(...)` or like so:`instanceOfTopupInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TopupInputCWProxy get copyWith => _$TopupInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TopupInput _$TopupInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TopupInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount']);
      final val = TopupInput(
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        savedCardId: $checkedConvert('savedCardId', (v) => v as String?),
        saveCard: $checkedConvert('saveCard', (v) => v as bool? ?? false),
      );
      return val;
    });

Map<String, dynamic> _$TopupInputToJson(TopupInput instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'savedCardId': ?instance.savedCardId,
      'saveCard': ?instance.saveCard,
    };
