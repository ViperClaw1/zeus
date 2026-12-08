// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_topup_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateTopupRequestCWProxy {
  CreateTopupRequest amount(int amount);

  CreateTopupRequest savedCardId(String? savedCardId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateTopupRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateTopupRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateTopupRequest call({int amount, String? savedCardId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateTopupRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateTopupRequest.copyWith.fieldName(...)`
class _$CreateTopupRequestCWProxyImpl implements _$CreateTopupRequestCWProxy {
  const _$CreateTopupRequestCWProxyImpl(this._value);

  final CreateTopupRequest _value;

  @override
  CreateTopupRequest amount(int amount) => this(amount: amount);

  @override
  CreateTopupRequest savedCardId(String? savedCardId) =>
      this(savedCardId: savedCardId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateTopupRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateTopupRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateTopupRequest call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? savedCardId = const $CopyWithPlaceholder(),
  }) {
    return CreateTopupRequest(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      savedCardId: savedCardId == const $CopyWithPlaceholder()
          ? _value.savedCardId
          // ignore: cast_nullable_to_non_nullable
          : savedCardId as String?,
    );
  }
}

extension $CreateTopupRequestCopyWith on CreateTopupRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateTopupRequest.copyWith(...)` or like so:`instanceOfCreateTopupRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateTopupRequestCWProxy get copyWith =>
      _$CreateTopupRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTopupRequest _$CreateTopupRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateTopupRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount']);
      final val = CreateTopupRequest(
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        savedCardId: $checkedConvert('savedCardId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CreateTopupRequestToJson(CreateTopupRequest instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'savedCardId': ?instance.savedCardId,
    };
